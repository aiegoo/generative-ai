#!/bin/bash

# Automated Korean Voice Dataset Generation
# Records all 50 phrases using the enhanced TTS API

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATASET_DIR="$SCRIPT_DIR/datasets/my_korean_voice"
WAVS_DIR="$DATASET_DIR/wavs"
METADATA_FILE="$DATASET_DIR/metadata.csv"

echo "🎙️  Automated Korean Voice Dataset Generation"
echo "============================================="

# Verify TTS service is running
echo "🔍 Checking Enhanced TTS API..."
if ! curl -s http://localhost:8205/health >/dev/null 2>&1; then
    echo "❌ Enhanced TTS API not accessible at localhost:8205"
    echo ""
    echo "Please start the TTS service:"
    echo "cd /home/hsyyu/repo/production/my-korean-platform"
    echo "python scripts/run_audio_api_enhanced_simple.py"
    exit 1
fi

echo "✅ Enhanced TTS API is running"

# Get TTS service info
tts_info=$(curl -s http://localhost:8205/health | jq -r '.service + " " + .version')
echo "📡 Service: $tts_info"

# Create directories
mkdir -p "$WAVS_DIR"

echo ""
echo "🎵 Generating Korean voice dataset..."
echo "📁 Output directory: $WAVS_DIR"
echo "📝 Metadata file: $METADATA_FILE"
echo ""

# Initialize counters
total_phrases=0
successful_recordings=0
failed_recordings=0
total_duration=0

# Read metadata and generate audio for each phrase
while IFS='|' read -r filename korean_text; do
    ((total_phrases++))
    
    printf "🎤 [%02d/50] Recording: %-30s → %s" "$total_phrases" "$korean_text" "$filename"
    
    # Make TTS request
    response=$(curl -s -X POST http://localhost:8205/api/v1/tts \
        -H "Content-Type: application/json" \
        -d "{\"text\": \"$korean_text\"}" 2>/dev/null)
    
    if [ $? -eq 0 ] && [ -n "$response" ]; then
        # Extract audio URL and check if request was successful
        audio_url=$(echo "$response" | jq -r '.audio_url // empty' 2>/dev/null)
        cached=$(echo "$response" | jq -r '.cached // false' 2>/dev/null)
        latency=$(echo "$response" | jq -r '.latency_ms // 0' 2>/dev/null)
        
        if [ -n "$audio_url" ] && [ "$audio_url" != "null" ]; then
            # Download audio file
            full_url="http://localhost:8205$audio_url"
            temp_file="/tmp/tts_korean_$filename"
            target_file="$WAVS_DIR/$filename"
            
            if curl -s "$full_url" -o "$temp_file" 2>/dev/null; then
                # Convert to Piper format (22050 Hz, 16-bit PCM, mono)
                if ffmpeg -i "$temp_file" -ar 22050 -ac 1 -c:a pcm_s16le "$target_file" -y >/dev/null 2>&1; then
                    # Get audio duration
                    duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$target_file" 2>/dev/null)
                    if [ -n "$duration" ]; then
                        duration_rounded=$(printf "%.1f" "$duration")
                        total_duration=$(echo "$total_duration + $duration" | bc)
                        
                        # Show success with details
                        cache_indicator=""
                        if [ "$cached" = "true" ]; then
                            cache_indicator=" 📦"
                        fi
                        printf " ✅ %ss (%sms)%s\n" "$duration_rounded" "$latency" "$cache_indicator"
                        ((successful_recordings++))
                    else
                        printf " ❌ Invalid audio\n"
                        ((failed_recordings++))
                    fi
                else
                    printf " ❌ Conversion failed\n"
                    ((failed_recordings++))
                fi
                
                # Clean up temp file
                rm -f "$temp_file"
            else
                printf " ❌ Download failed\n"
                ((failed_recordings++))
            fi
        else
            printf " ❌ No audio URL\n"
            ((failed_recordings++))
        fi
    else
        printf " ❌ TTS request failed\n"
        ((failed_recordings++))
    fi
    
    # Small delay between requests to avoid overwhelming the server
    sleep 0.5
    
done < "$METADATA_FILE"

echo ""
echo "📊 Dataset Generation Summary"
echo "============================"
echo "Total phrases: $total_phrases"
echo "Successful: $successful_recordings"
echo "Failed: $failed_recordings"
echo "Success rate: $(( successful_recordings * 100 / total_phrases ))%"

if [ "$successful_recordings" -gt 0 ]; then
    total_duration_rounded=$(printf "%.1f" "$total_duration")
    avg_duration=$(echo "scale=1; $total_duration / $successful_recordings" | bc)
    echo "Total duration: ${total_duration_rounded}s ($(echo "scale=1; $total_duration / 60" | bc) minutes)"
    echo "Average duration: ${avg_duration}s per clip"
fi

echo ""
echo "🔍 Dataset Quality Check"
echo "======================="

# Check file count
wav_count=$(ls -1 "$WAVS_DIR"/*.wav 2>/dev/null | wc -l)
echo "Audio files generated: $wav_count/50"

if [ "$wav_count" -gt 0 ]; then
    # Check first file format
    first_file=$(ls "$WAVS_DIR"/*.wav | head -1)
    if [ -f "$first_file" ]; then
        echo ""
        echo "🎵 Audio Format Check (sample file):"
        echo "File: $(basename "$first_file")"
        
        # Get audio properties
        sample_rate=$(ffprobe -v quiet -show_entries stream=sample_rate -of csv=p=0 "$first_file" 2>/dev/null)
        channels=$(ffprobe -v quiet -show_entries stream=channels -of csv=p=0 "$first_file" 2>/dev/null)
        bit_depth=$(ffprobe -v quiet -show_entries stream=bits_per_sample -of csv=p=0 "$first_file" 2>/dev/null)
        
        echo "Sample rate: ${sample_rate}Hz $([ "$sample_rate" = "22050" ] && echo "✅" || echo "⚠️")"
        echo "Channels: $channels $([ "$channels" = "1" ] && echo "✅" || echo "⚠️")"
        echo "Bit depth: ${bit_depth}-bit $([ "$bit_depth" = "16" ] && echo "✅" || echo "⚠️")"
    fi
    
    # Check duration range
    echo ""
    echo "🕐 Duration Analysis:"
    durations=""
    for wav_file in "$WAVS_DIR"/*.wav; do
        if [ -f "$wav_file" ]; then
            dur=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$wav_file" 2>/dev/null)
            if [ -n "$dur" ]; then
                durations="$durations $dur"
            fi
        fi
    done
    
    if [ -n "$durations" ]; then
        min_duration=$(echo "$durations" | tr ' ' '\n' | sort -n | head -1)
        max_duration=$(echo "$durations" | tr ' ' '\n' | sort -n | tail -1)
        echo "Duration range: $(printf "%.1f" "$min_duration")s - $(printf "%.1f" "$max_duration")s"
        
        # Check if durations are in acceptable range (5-10 seconds ideal)
        acceptable_count=0
        for dur in $durations; do
            if (( $(echo "$dur >= 3.0 && $dur <= 15.0" | bc -l) )); then
                ((acceptable_count++))
            fi
        done
        echo "Acceptable duration (3-15s): $acceptable_count/$wav_count files"
    fi
fi

echo ""
echo "🎯 Next Steps"
echo "============"

if [ "$wav_count" -eq 50 ]; then
    echo "✅ Complete dataset ready for Piper training!"
    echo ""
    echo "📋 Training preparation:"
    echo "1. Validate dataset: python -m piper_train.preprocess --dataset-dir $DATASET_DIR"
    echo "2. Start training: python -m piper_train.train --dataset-dir preprocessed/my_korean_voice"
    echo ""
    echo "🔧 Quick validation commands:"
    echo "# Check all files present"
    echo "ls -la $WAVS_DIR/*.wav | wc -l"
    echo ""
    echo "# Check metadata format"
    echo "head -5 $METADATA_FILE"
    echo ""
    echo "# Test audio playback"
    echo "aplay $WAVS_DIR/0001.wav  # or use your preferred audio player"
    
elif [ "$wav_count" -gt 0 ]; then
    echo "⚠️  Partial dataset: $wav_count/50 files"
    echo "Re-run this script to attempt failed recordings"
    echo ""
    echo "Failed phrases can be manually recorded or re-attempted"
    
else
    echo "❌ No files generated successfully"
    echo "Check TTS service status and try again"
fi

echo ""
echo "📁 Dataset location: $DATASET_DIR"
echo "🎵 Audio files: $WAVS_DIR"
echo "📝 Metadata: $METADATA_FILE"

# Get cache stats from TTS service
echo ""
echo "📊 TTS Cache Performance"
echo "======================="
cache_stats=$(curl -s http://localhost:8205/api/v1/tts/stats 2>/dev/null | jq -r '.cache_performance' 2>/dev/null)
if [ -n "$cache_stats" ] && [ "$cache_stats" != "null" ]; then
    echo "$cache_stats" | jq '.'
else
    echo "Cache stats not available"
fi
