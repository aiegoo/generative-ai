#!/bin/bash

# Korean TTS Recording Collection Tool
# Converts existing TTS files or records new ones for Piper dataset

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATASET_DIR="$SCRIPT_DIR/datasets/my_korean_voice"
WAVS_DIR="$DATASET_DIR/wavs"
METADATA_FILE="$DATASET_DIR/metadata.csv"
TTS_CACHE_DIR="/home/hsyyu/repo/production/my-korean-platform/audio_cache/tts"

echo "🎤 Korean Voice Dataset Collection Tool"
echo "======================================"

# Create directories if they don't exist
mkdir -p "$WAVS_DIR"

echo "📁 Dataset Directory: $DATASET_DIR"
echo "🎵 Audio Directory: $WAVS_DIR"
echo "📝 Metadata File: $METADATA_FILE"
echo ""

# Check if TTS cache exists
if [ -d "$TTS_CACHE_DIR" ]; then
    echo "✅ Found existing TTS cache: $TTS_CACHE_DIR"
    echo "   Files found: $(ls -1 "$TTS_CACHE_DIR"/*.wav 2>/dev/null | wc -l)"
else
    echo "⚠️  TTS cache directory not found: $TTS_CACHE_DIR"
fi

echo ""
echo "🎯 Collection Methods Available:"
echo "1. Convert existing TTS cache files"
echo "2. Record via TTS API (localhost:8205)"
echo "3. Manual recording guidance"
echo ""

read -p "Select method (1-3): " method

case $method in
    1)
        echo ""
        echo "🔄 Converting existing TTS cache files..."
        echo "========================================"
        
        if [ ! -d "$TTS_CACHE_DIR" ]; then
            echo "❌ TTS cache directory not found!"
            exit 1
        fi
        
        # Find cached files that match our phrases
        converted_count=0
        
        while IFS='|' read -r filename korean_text; do
            echo "🔍 Looking for: $korean_text"
            
            # Search for cached files containing this text
            # Look for files with Korean text in the filename or content
            found_file=""
            for cached_file in "$TTS_CACHE_DIR"/*.wav; do
                if [ -f "$cached_file" ]; then
                    # Check if this might be our file (basic matching)
                    base_cached=$(basename "$cached_file")
                    echo "   Checking: $base_cached"
                    
                    # For now, just copy the first available file as example
                    if [ -z "$found_file" ] && [ "$converted_count" -eq 0 ]; then
                        found_file="$cached_file"
                        break
                    fi
                fi
            done
            
            if [ -n "$found_file" ]; then
                target_file="$WAVS_DIR/$filename"
                echo "   ✅ Converting: $(basename "$found_file") → $filename"
                
                # Convert to Piper format (22050 Hz, 16-bit PCM)
                ffmpeg -i "$found_file" -ar 22050 -ac 1 -c:a pcm_s16le "$target_file" -y >/dev/null 2>&1
                
                if [ $? -eq 0 ]; then
                    duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$target_file")
                    echo "   ✅ Success: $filename (${duration}s)"
                    ((converted_count++))
                else
                    echo "   ❌ Failed to convert $filename"
                fi
            else
                echo "   ⚠️  No cached file found for: $korean_text"
            fi
            
            # Break after first conversion for demonstration
            if [ "$converted_count" -ge 1 ]; then
                echo ""
                echo "📋 Example conversion completed!"
                echo "   To convert more files, you'll need to:"
                echo "   1. Record each phrase via TTS API"
                echo "   2. Match cached files to specific Korean text"
                echo "   3. Run batch conversion"
                break
            fi
        done < "$METADATA_FILE"
        
        echo ""
        echo "📊 Conversion Summary:"
        echo "   Files converted: $converted_count"
        echo "   Target files: 50"
        echo "   Remaining: $((50 - converted_count))"
        ;;
        
    2)
        echo ""
        echo "🎙️  Recording via TTS API..."
        echo "============================"
        
        # Check if TTS API is running
        if curl -s http://localhost:8205/health >/dev/null 2>&1; then
            echo "✅ Enhanced TTS API is running"
        else
            echo "❌ Enhanced TTS API not accessible at localhost:8205"
            echo "   Please start the TTS service first:"
            echo "   cd /home/hsyyu/repo/production/my-korean-platform"
            echo "   python scripts/run_audio_api_enhanced_simple.py"
            exit 1
        fi
        
        echo ""
        echo "🎵 Auto-recording Korean phrases..."
        
        recorded_count=0
        while IFS='|' read -r filename korean_text; do
            echo "🎤 Recording: $korean_text → $filename"
            
            # Make TTS request
            response=$(curl -s -X POST http://localhost:8205/api/v1/tts \
                -H "Content-Type: application/json" \
                -d "{\"text\": \"$korean_text\"}")
            
            # Extract audio URL
            audio_url=$(echo "$response" | jq -r '.audio_url // empty')
            
            if [ -n "$audio_url" ]; then
                # Download and convert audio
                full_url="http://localhost:8205$audio_url"
                temp_file="/tmp/tts_temp_$filename"
                target_file="$WAVS_DIR/$filename"
                
                echo "   📥 Downloading: $full_url"
                if curl -s "$full_url" -o "$temp_file"; then
                    # Convert to Piper format
                    if ffmpeg -i "$temp_file" -ar 22050 -ac 1 -c:a pcm_s16le "$target_file" -y >/dev/null 2>&1; then
                        duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$target_file")
                        echo "   ✅ Success: $filename (${duration}s)"
                        ((recorded_count++))
                        rm -f "$temp_file"
                    else
                        echo "   ❌ Failed to convert $filename"
                    fi
                else
                    echo "   ❌ Failed to download audio"
                fi
            else
                echo "   ❌ TTS request failed for: $korean_text"
            fi
            
            # Small delay between requests
            sleep 1
        done < "$METADATA_FILE"
        
        echo ""
        echo "📊 Recording Summary:"
        echo "   Files recorded: $recorded_count"
        echo "   Target files: 50"
        echo "   Success rate: $((recorded_count * 100 / 50))%"
        ;;
        
    3)
        echo ""
        echo "📖 Manual Recording Guidance"
        echo "============================"
        echo ""
        echo "🎤 Recording Setup:"
        echo "   1. Use Audacity, OBS, or similar recording software"
        echo "   2. Configure: 22050 Hz sample rate, 16-bit PCM, mono"
        echo "   3. Set up microphone in quiet environment"
        echo "   4. Maintain consistent distance from microphone"
        echo ""
        echo "📝 Recording Process:"
        echo "   1. Read each phrase from metadata.csv"
        echo "   2. Record clear, natural pronunciation"
        echo "   3. Save as: 0001.wav, 0002.wav, etc."
        echo "   4. Place files in: $WAVS_DIR"
        echo ""
        echo "🔧 Audio Format Conversion (if needed):"
        echo "   ffmpeg -i input.wav -ar 22050 -ac 1 -c:a pcm_s16le output.wav"
        echo ""
        echo "📋 Phrases to record:"
        echo "=============================="
        cat "$METADATA_FILE" | head -10
        echo "... (and 40 more)"
        echo ""
        echo "📁 Save files to: $WAVS_DIR"
        ;;
        
    *)
        echo "❌ Invalid selection. Please run the script again."
        exit 1
        ;;
esac

echo ""
echo "🎯 Next Steps:"
echo "1. Check audio files in: $WAVS_DIR"
echo "2. Verify all 50 files are present"
echo "3. Test audio quality and format"
echo "4. Proceed with Piper TTS training"
echo ""
echo "🔧 Quality Check Commands:"
echo "   # Check file count"
echo "   ls -1 $WAVS_DIR/*.wav | wc -l"
echo ""
echo "   # Check audio format"
echo "   ffprobe $WAVS_DIR/0001.wav"
echo ""
echo "   # Check duration"
echo "   for f in $WAVS_DIR/*.wav; do echo \"\$f: \$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 \"\$f\")s\"; done"
