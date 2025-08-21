#!/bin/bash

# Simple validation script for colleagues
# Checks basic audio format and file presence

echo "🔍 Validating Your Korean Voice Recordings"
echo "=========================================="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WAVS_DIR="$SCRIPT_DIR/../wavs"
METADATA_FILE="$SCRIPT_DIR/../metadata.csv"

# Check if directories exist
if [ ! -d "$WAVS_DIR" ]; then
    echo "❌ wavs/ directory not found"
    echo "Please create a 'wavs' folder and place your recordings there"
    exit 1
fi

if [ ! -f "$METADATA_FILE" ]; then
    echo "❌ metadata.csv not found"
    exit 1
fi

# Count files
wav_count=$(ls -1 "$WAVS_DIR"/*.wav 2>/dev/null | wc -l)
echo "📊 Audio files found: $wav_count/50"

if [ "$wav_count" -eq 0 ]; then
    echo "❌ No WAV files found in wavs/ directory"
    echo "Please record the Korean phrases and save them as WAV files"
    exit 1
fi

echo ""
echo "🎵 Checking audio format..."

valid_files=0
invalid_files=0
total_duration=0

for wav_file in "$WAVS_DIR"/*.wav; do
    if [ -f "$wav_file" ]; then
        filename=$(basename "$wav_file")
        
        # Check if ffprobe is available
        if command -v ffprobe >/dev/null 2>&1; then
            # Get audio properties
            format_info=$(ffprobe -v quiet -show_entries stream=sample_rate,channels,bits_per_sample -of csv=p=0 "$wav_file" 2>/dev/null)
            
            if [ -n "$format_info" ]; then
                IFS=',' read -r sample_rate channels bit_depth <<< "$format_info"
                
                # Get duration
                duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$wav_file" 2>/dev/null)
                
                # Check format
                format_ok="✅"
                if [ "$sample_rate" != "22050" ] || [ "$channels" != "1" ] || [ "$bit_depth" != "16" ]; then
                    format_ok="⚠️"
                    ((invalid_files++))
                else
                    ((valid_files++))
                fi
                
                # Display results
                duration_display=$(printf "%.1f" "$duration")
                total_duration=$(echo "$total_duration + $duration" | bc)
                
                printf "%-15s %s %6ss %8s %2sch %2dbit\n" "$filename" "$format_ok" "$duration_display" "${sample_rate}Hz" "$channels" "$bit_depth"
            else
                echo "$filename ❌ Cannot read audio info"
                ((invalid_files++))
            fi
        else
            echo "$filename ✅ (Cannot verify format - ffprobe not available)"
            ((valid_files++))
        fi
    fi
done

echo ""
echo "📊 Summary"
echo "=========="
echo "Total files: $wav_count"
echo "Valid format: $valid_files"
echo "Issues: $invalid_files"

if [ "$valid_files" -gt 0 ] && command -v bc >/dev/null 2>&1; then
    total_minutes=$(echo "scale=1; $total_duration / 60" | bc)
    echo "Total duration: ${total_minutes} minutes"
fi

echo ""
if [ "$wav_count" -eq 50 ] && [ "$invalid_files" -eq 0 ]; then
    echo "🎉 Perfect! All recordings are ready for submission."
    echo ""
    echo "📦 Next steps:"
    echo "1. Update speaker_info.json with your details"
    echo "2. Zip the entire folder"
    echo "3. Send to the project coordinator"
elif [ "$wav_count" -ge 30 ] && [ "$invalid_files" -eq 0 ]; then
    echo "👍 Good progress! You have enough for a basic model."
    echo "Consider recording the remaining $((50 - wav_count)) phrases for best results."
elif [ "$invalid_files" -gt 0 ]; then
    echo "⚠️  Some files have format issues."
    echo "Please check the recording guide and re-export problematic files."
else
    echo "📝 Keep going! Record more phrases for a complete dataset."
fi

echo ""
echo "🔧 Quick fixes:"
echo "- Wrong format? Open in Audacity and export as 22050Hz, 16-bit WAV"
echo "- Files too quiet/loud? Use Audacity's Amplify effect"
echo "- Background noise? Try recording in a quieter environment"
