#!/bin/bash

# Recording Quality Validation Script
# Validates audio quality for Korean voice dataset

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ $# -eq 0 ]; then
    echo "Usage: $0 <speaker_id>"
    echo "Example: $0 speaker_001_yourname"
    exit 1
fi

SPEAKER_ID="$1"
SPEAKER_DIR="$SCRIPT_DIR/datasets/$SPEAKER_ID"
WAVS_DIR="$SPEAKER_DIR/wavs"
METADATA_FILE="$SPEAKER_DIR/metadata.csv"

echo "🔍 Recording Quality Validation"
echo "==============================="
echo "Speaker: $SPEAKER_ID"
echo "Dataset: $SPEAKER_DIR"
echo ""

# Check if speaker directory exists
if [ ! -d "$SPEAKER_DIR" ]; then
    echo "❌ Speaker directory not found: $SPEAKER_DIR"
    exit 1
fi

# Check if audio files exist
wav_count=$(ls -1 "$WAVS_DIR"/*.wav 2>/dev/null | wc -l)
if [ "$wav_count" -eq 0 ]; then
    echo "❌ No audio files found in: $WAVS_DIR"
    exit 1
fi

echo "📊 Dataset Overview"
echo "=================="
echo "Audio files found: $wav_count"
echo "Expected files: 50"
echo "Completion: $(( wav_count * 100 / 50 ))%"
echo ""

# Audio Quality Analysis
echo "🎵 Audio Quality Analysis"
echo "========================"

# Initialize counters
valid_files=0
invalid_files=0
total_duration=0
min_duration=999
max_duration=0
volume_issues=0
format_issues=0

# Detailed analysis
echo "Analyzing each audio file..."
echo ""

for wav_file in "$WAVS_DIR"/*.wav; do
    if [ -f "$wav_file" ]; then
        filename=$(basename "$wav_file")
        
        # Check file format
        format_info=$(ffprobe -v quiet -show_entries stream=sample_rate,channels,bits_per_sample -of csv=p=0 "$wav_file" 2>/dev/null)
        
        if [ -n "$format_info" ]; then
            IFS=',' read -r sample_rate channels bit_depth <<< "$format_info"
            
            # Check duration
            duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$wav_file" 2>/dev/null)
            
            if [ -n "$duration" ]; then
                # Check audio levels
                volume_analysis=$(ffmpeg -i "$wav_file" -af "volumedetect" -f null - 2>&1 | grep "max_volume")
                max_volume=$(echo "$volume_analysis" | grep -o '\-[0-9.]*' | head -1)
                
                # Validation checks
                format_ok=true
                duration_ok=true
                volume_ok=true
                
                # Format validation
                if [ "$sample_rate" != "22050" ] || [ "$channels" != "1" ] || [ "$bit_depth" != "16" ]; then
                    format_ok=false
                    ((format_issues++))
                fi
                
                # Duration validation (3-15 seconds acceptable)
                if (( $(echo "$duration < 3.0 || $duration > 15.0" | bc -l) )); then
                    duration_ok=false
                fi
                
                # Volume validation (should not clip, -6dB to -1dB peak is good)
                if [ -n "$max_volume" ]; then
                    max_vol_num=$(echo "$max_volume" | tr -d '-')
                    if (( $(echo "$max_vol_num < 1.0" | bc -l) )); then
                        volume_ok=false
                        ((volume_issues++))
                    fi
                fi
                
                # Overall file validation
                if [ "$format_ok" = true ] && [ "$duration_ok" = true ] && [ "$volume_ok" = true ]; then
                    ((valid_files++))
                    status="✅"
                else
                    ((invalid_files++))
                    status="⚠️"
                fi
                
                # Update duration stats
                total_duration=$(echo "$total_duration + $duration" | bc)
                if (( $(echo "$duration < $min_duration" | bc -l) )); then
                    min_duration=$duration
                fi
                if (( $(echo "$duration > $max_duration" | bc -l) )); then
                    max_duration=$duration
                fi
                
                # Format duration for display
                duration_display=$(printf "%.1f" "$duration")
                
                # Display results
                printf "%-15s %s %6ss %8s %2sch %2dbit" "$filename" "$status" "$duration_display" "${sample_rate}Hz" "$channels" "$bit_depth"
                
                if [ "$format_ok" != true ]; then
                    printf " [FORMAT]"
                fi
                if [ "$duration_ok" != true ]; then
                    printf " [DURATION]"
                fi
                if [ "$volume_ok" != true ]; then
                    printf " [VOLUME]"
                fi
                printf "\n"
                
            else
                echo "$filename ❌ Cannot read duration"
                ((invalid_files++))
            fi
        else
            echo "$filename ❌ Invalid audio format"
            ((invalid_files++))
        fi
    fi
done

echo ""
echo "📊 Quality Summary"
echo "=================="
echo "Total files: $wav_count"
echo "Valid files: $valid_files"
echo "Issues found: $invalid_files"
echo "Success rate: $(( valid_files * 100 / wav_count ))%"

if [ "$valid_files" -gt 0 ]; then
    avg_duration=$(echo "scale=1; $total_duration / $valid_files" | bc)
    total_minutes=$(echo "scale=1; $total_duration / 60" | bc)
    min_duration_display=$(printf "%.1f" "$min_duration")
    max_duration_display=$(printf "%.1f" "$max_duration")
    
    echo ""
    echo "🕐 Duration Analysis"
    echo "==================="
    echo "Total duration: ${total_minutes} minutes"
    echo "Average duration: ${avg_duration}s per clip"
    echo "Duration range: ${min_duration_display}s - ${max_duration_display}s"
    
    # Check if total duration meets requirements
    if (( $(echo "$total_duration >= 1800" | bc -l) )); then  # 30 minutes
        echo "✅ Duration requirement met (30+ minutes)"
    else
        needed_minutes=$(echo "scale=1; (1800 - $total_duration) / 60" | bc)
        echo "⚠️  Need ${needed_minutes} more minutes for complete dataset"
    fi
fi

echo ""
echo "🔧 Issue Details"
echo "================"
if [ "$format_issues" -gt 0 ]; then
    echo "⚠️  Format issues: $format_issues files"
    echo "   Fix: Re-record with correct settings (22050Hz, 16-bit, mono)"
fi

if [ "$volume_issues" -gt 0 ]; then
    echo "⚠️  Volume issues: $volume_issues files"
    echo "   Fix: Adjust microphone gain or re-record"
fi

# Check metadata consistency
echo ""
echo "📝 Metadata Validation"
echo "======================"

if [ -f "$METADATA_FILE" ]; then
    metadata_lines=$(wc -l < "$METADATA_FILE")
    echo "Metadata entries: $metadata_lines"
    
    # Check for missing audio files
    missing_files=0
    while IFS='|' read -r filename korean_text; do
        if [ ! -f "$WAVS_DIR/$filename" ]; then
            if [ "$missing_files" -eq 0 ]; then
                echo ""
                echo "Missing audio files:"
            fi
            echo "  ❌ $filename - $korean_text"
            ((missing_files++))
        fi
    done < "$METADATA_FILE"
    
    if [ "$missing_files" -eq 0 ]; then
        echo "✅ All metadata entries have corresponding audio files"
    else
        echo "⚠️  Missing audio files: $missing_files"
    fi
    
    # Check for extra audio files
    extra_files=0
    for wav_file in "$WAVS_DIR"/*.wav; do
        if [ -f "$wav_file" ]; then
            filename=$(basename "$wav_file")
            if ! grep -q "^$filename|" "$METADATA_FILE"; then
                if [ "$extra_files" -eq 0 ]; then
                    echo ""
                    echo "Extra audio files (not in metadata):"
                fi
                echo "  ⚠️  $filename"
                ((extra_files++))
            fi
        fi
    done
    
    if [ "$extra_files" -eq 0 ]; then
        echo "✅ No extra audio files found"
    else
        echo "⚠️  Extra audio files: $extra_files"
    fi
else
    echo "❌ Metadata file not found: $METADATA_FILE"
fi

echo ""
echo "🎯 Recommendations"
echo "=================="

if [ "$valid_files" -eq 50 ]; then
    echo "🎉 Excellent! Complete high-quality dataset ready for training."
    echo ""
    echo "Next steps:"
    echo "1. Process dataset: ./process_speaker_dataset.sh $SPEAKER_ID"
    echo "2. Start model training"
    
elif [ "$valid_files" -ge 30 ]; then
    echo "👍 Good dataset! Can proceed with training or add more recordings."
    echo ""
    echo "Options:"
    echo "1. Start training with current dataset"
    echo "2. Record remaining $(( 50 - valid_files )) phrases for complete set"
    echo "3. Fix issues with $invalid_files problematic files"
    
elif [ "$valid_files" -ge 10 ]; then
    echo "⚠️  Partial dataset. Consider recording more phrases for better quality."
    echo ""
    echo "Recommendations:"
    echo "1. Record at least 20 more phrases for minimum viable dataset"
    echo "2. Fix format/quality issues with existing files"
    
else
    echo "❌ Insufficient data for training. Need at least 10 high-quality recordings."
    echo ""
    echo "Action required:"
    echo "1. Record more phrases using: ./record_personal_voice.sh"
    echo "2. Fix format and quality issues"
fi

echo ""
echo "🔧 Quality Improvement Tips"
echo "=========================="
echo "• Maintain consistent microphone distance (6-12 inches)"
echo "• Record in a quiet environment"
echo "• Speak clearly and at normal pace"
echo "• Avoid clipping - adjust input levels if needed"
echo "• Take breaks to maintain voice consistency"

# Generate validation report
REPORT_FILE="$SPEAKER_DIR/validation_report_$(date +%Y%m%d_%H%M%S).txt"
{
    echo "Recording Quality Validation Report"
    echo "=================================="
    echo "Speaker: $SPEAKER_ID"
    echo "Date: $(date)"
    echo ""
    echo "Summary:"
    echo "- Total files: $wav_count"
    echo "- Valid files: $valid_files"
    echo "- Invalid files: $invalid_files"
    echo "- Success rate: $(( valid_files * 100 / wav_count ))%"
    if [ "$valid_files" -gt 0 ]; then
        echo "- Total duration: ${total_minutes} minutes"
        echo "- Average duration: ${avg_duration}s"
    fi
    echo ""
    echo "Issues:"
    echo "- Format issues: $format_issues"
    echo "- Volume issues: $volume_issues"
    echo "- Missing files: $missing_files"
    echo "- Extra files: $extra_files"
} > "$REPORT_FILE"

echo ""
echo "📄 Validation report saved: $REPORT_FILE"
