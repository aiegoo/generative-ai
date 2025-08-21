#!/bin/bash

# Process Remote Recordings Script
# Integrates colleague recordings into the main dataset

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ $# -lt 2 ]; then
    echo "Usage: $0 <speaker_id> <source_path> [validation_level]"
    echo ""
    echo "Arguments:"
    echo "  speaker_id       - ID of the remote speaker (e.g., speaker_002_alice)"
    echo "  source_path      - Path to received recording folder or zip file"
    echo "  validation_level - strict|moderate|lenient (default: moderate)"
    echo ""
    echo "Examples:"
    echo "  $0 speaker_002_alice ~/Downloads/alice_recordings/"
    echo "  $0 speaker_003_bob ~/Downloads/bob_recordings.zip"
    exit 1
fi

SPEAKER_ID="$1"
SOURCE_PATH="$2"
VALIDATION_LEVEL="${3:-moderate}"
TARGET_DIR="$SCRIPT_DIR/datasets/$SPEAKER_ID"
TEMP_DIR="/tmp/process_recordings_$$"

echo "🎯 Processing Remote Recordings"
echo "==============================="
echo "Speaker ID: $SPEAKER_ID"
echo "Source: $SOURCE_PATH"
echo "Validation Level: $VALIDATION_LEVEL"
echo "Target: $TARGET_DIR"
echo ""

# Check if source exists
if [ ! -e "$SOURCE_PATH" ]; then
    echo "❌ Source path does not exist: $SOURCE_PATH"
    exit 1
fi

# Create temporary directory
mkdir -p "$TEMP_DIR"

# Handle zip files
if [[ "$SOURCE_PATH" == *.zip ]]; then
    echo "📦 Extracting zip file..."
    if command -v unzip >/dev/null 2>&1; then
        unzip -q "$SOURCE_PATH" -d "$TEMP_DIR"
        # Find the extracted folder
        SOURCE_DIR=$(find "$TEMP_DIR" -type d -name "*$SPEAKER_ID*" | head -1)
        if [ -z "$SOURCE_DIR" ]; then
            SOURCE_DIR=$(find "$TEMP_DIR" -type d -maxdepth 2 | grep -v "^$TEMP_DIR$" | head -1)
        fi
    else
        echo "❌ unzip command not found. Please extract manually and re-run."
        exit 1
    fi
else
    SOURCE_DIR="$SOURCE_PATH"
fi

if [ ! -d "$SOURCE_DIR" ]; then
    echo "❌ Could not find source directory"
    exit 1
fi

echo "📂 Source directory: $SOURCE_DIR"

# Check for required files
WAVS_DIR="$SOURCE_DIR/wavs"
METADATA_FILE="$SOURCE_DIR/metadata.csv"
SPEAKER_INFO_FILE="$SOURCE_DIR/speaker_info.json"

echo ""
echo "🔍 Checking package contents..."

# Check wavs directory
if [ ! -d "$WAVS_DIR" ]; then
    echo "❌ No wavs/ directory found"
    exit 1
fi

wav_count=$(ls -1 "$WAVS_DIR"/*.wav 2>/dev/null | wc -l)
echo "📊 Audio files found: $wav_count"

if [ "$wav_count" -eq 0 ]; then
    echo "❌ No WAV files found"
    exit 1
fi

# Check metadata
if [ ! -f "$METADATA_FILE" ]; then
    echo "⚠️  No metadata.csv found, using default"
    METADATA_FILE="$SCRIPT_DIR/datasets/speaker_001_yourname/metadata.csv"
fi

# Check speaker info
if [ ! -f "$SPEAKER_INFO_FILE" ]; then
    echo "⚠️  No speaker_info.json found, will create default"
fi

echo ""
echo "🎵 Validating audio files..."

# Validation settings based on level
case "$VALIDATION_LEVEL" in
    "strict")
        MIN_FILES=50
        REQUIRE_EXACT_FORMAT=true
        ALLOW_DURATION_VARIANCE=false
        ;;
    "moderate")
        MIN_FILES=30
        REQUIRE_EXACT_FORMAT=false
        ALLOW_DURATION_VARIANCE=true
        ;;
    "lenient")
        MIN_FILES=20
        REQUIRE_EXACT_FORMAT=false
        ALLOW_DURATION_VARIANCE=true
        ;;
    *)
        echo "❌ Invalid validation level: $VALIDATION_LEVEL"
        exit 1
        ;;
esac

# Detailed validation
valid_files=0
corrected_files=0
failed_files=0
total_duration=0

declare -A validation_results

for wav_file in "$WAVS_DIR"/*.wav; do
    if [ -f "$wav_file" ]; then
        filename=$(basename "$wav_file")
        
        # Check if file exists and get info
        if command -v ffprobe >/dev/null 2>&1; then
            # Get detailed audio properties
            format_info=$(ffprobe -v quiet -show_entries stream=sample_rate,channels,bits_per_sample,codec_name -of csv=p=0 "$wav_file" 2>/dev/null)
            duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$wav_file" 2>/dev/null)
            
            if [ -n "$format_info" ] && [ -n "$duration" ]; then
                IFS=',' read -r sample_rate channels bit_depth codec <<< "$format_info"
                
                # Validation checks
                format_issues=""
                
                if [ "$sample_rate" != "22050" ]; then
                    format_issues="$format_issues sample_rate($sample_rate)"
                fi
                
                if [ "$channels" != "1" ]; then
                    format_issues="$format_issues channels($channels)"
                fi
                
                if [ "$bit_depth" != "16" ]; then
                    format_issues="$format_issues bit_depth($bit_depth)"
                fi
                
                # Duration check (5-15 seconds reasonable range)
                duration_ok=true
                if ! $ALLOW_DURATION_VARIANCE; then
                    if (( $(echo "$duration < 3" | bc -l) )) || (( $(echo "$duration > 15" | bc -l) )); then
                        duration_ok=false
                        format_issues="$format_issues duration(${duration}s)"
                    fi
                fi
                
                # Store results
                if [ -z "$format_issues" ]; then
                    validation_results["$filename"]="valid"
                    ((valid_files++))
                    printf "✅ %-15s %6.1fs %8s %2sch %2dbit\n" "$filename" "$duration" "${sample_rate}Hz" "$channels" "$bit_depth"
                elif ! $REQUIRE_EXACT_FORMAT; then
                    validation_results["$filename"]="correctable"
                    ((corrected_files++))
                    printf "⚠️  %-15s %6.1fs %8s %2sch %2dbit - Issues:%s\n" "$filename" "$duration" "${sample_rate}Hz" "$channels" "$bit_depth" "$format_issues"
                else
                    validation_results["$filename"]="failed"
                    ((failed_files++))
                    printf "❌ %-15s %6.1fs %8s %2sch %2dbit - Issues:%s\n" "$filename" "$duration" "${sample_rate}Hz" "$channels" "$bit_depth" "$format_issues"
                fi
                
                total_duration=$(echo "$total_duration + $duration" | bc)
            else
                validation_results["$filename"]="unreadable"
                ((failed_files++))
                echo "❌ $filename - Cannot read audio properties"
            fi
        else
            # No ffprobe available, assume valid
            validation_results["$filename"]="assumed_valid"
            ((valid_files++))
            echo "✅ $filename (Format validation skipped - ffprobe not available)"
        fi
    fi
done

# Summary
echo ""
echo "📊 Validation Summary"
echo "===================="
echo "Total files: $wav_count"
echo "Valid files: $valid_files"
echo "Correctable files: $corrected_files"
echo "Failed files: $failed_files"

if command -v bc >/dev/null 2>&1 && [ "$total_duration" != "0" ]; then
    total_minutes=$(echo "scale=1; $total_duration / 60" | bc)
    avg_duration=$(echo "scale=1; $total_duration / $wav_count" | bc)
    echo "Total duration: ${total_minutes} minutes"
    echo "Average duration: ${avg_duration} seconds per file"
fi

# Check if meets minimum requirements
usable_files=$((valid_files + corrected_files))
echo ""
echo "🎯 Quality Assessment"
echo "===================="

if [ "$usable_files" -ge "$MIN_FILES" ]; then
    echo "✅ PASSED - $usable_files usable files (minimum: $MIN_FILES)"
    proceed=true
else
    echo "❌ FAILED - Only $usable_files usable files (minimum: $MIN_FILES)"
    proceed=false
fi

if [ "$failed_files" -gt 0 ] && [ "$VALIDATION_LEVEL" = "strict" ]; then
    echo "❌ FAILED - $failed_files failed files not allowed in strict mode"
    proceed=false
fi

# Ask for confirmation
echo ""
if $proceed; then
    echo "🚀 Ready to integrate recordings into dataset"
else
    echo "⚠️  Quality issues detected"
fi

echo ""
read -p "Proceed with integration? (y/N): " -n 1 -r
echo ""

if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "❌ Integration cancelled"
    rm -rf "$TEMP_DIR"
    exit 1
fi

# Create target directory
echo ""
echo "📁 Creating dataset directory..."
mkdir -p "$TARGET_DIR"/{wavs,logs}

# Copy and process audio files
echo ""
echo "🎵 Processing audio files..."

processed_count=0
error_count=0

for wav_file in "$WAVS_DIR"/*.wav; do
    if [ -f "$wav_file" ]; then
        filename=$(basename "$wav_file")
        target_file="$TARGET_DIR/wavs/$filename"
        status="${validation_results[$filename]}"
        
        case "$status" in
            "valid"|"assumed_valid")
                # Copy directly
                cp "$wav_file" "$target_file"
                echo "✅ Copied: $filename"
                ((processed_count++))
                ;;
            "correctable")
                # Convert to correct format
                if command -v ffmpeg >/dev/null 2>&1; then
                    ffmpeg -i "$wav_file" -ar 22050 -ac 1 -c:a pcm_s16le "$target_file" -y >/dev/null 2>&1
                    if [ $? -eq 0 ]; then
                        echo "🔧 Converted: $filename"
                        ((processed_count++))
                    else
                        echo "❌ Conversion failed: $filename"
                        ((error_count++))
                    fi
                else
                    echo "⚠️  Cannot convert $filename (ffmpeg not available)"
                    cp "$wav_file" "$target_file"
                    ((processed_count++))
                fi
                ;;
            *)
                echo "❌ Skipped: $filename"
                ((error_count++))
                ;;
        esac
    fi
done

# Copy/create metadata
echo ""
echo "📝 Processing metadata..."

if [ -f "$METADATA_FILE" ]; then
    cp "$METADATA_FILE" "$TARGET_DIR/metadata.csv"
    echo "✅ Copied metadata.csv"
else
    echo "⚠️  Using default metadata.csv"
    cp "$SCRIPT_DIR/datasets/speaker_001_yourname/metadata.csv" "$TARGET_DIR/metadata.csv"
fi

# Process speaker info
if [ -f "$SPEAKER_INFO_FILE" ]; then
    cp "$SPEAKER_INFO_FILE" "$TARGET_DIR/speaker_info.json"
    echo "✅ Copied speaker_info.json"
else
    echo "⚠️  Creating default speaker_info.json"
    cat > "$TARGET_DIR/speaker_info.json" << EOF
{
    "speaker_id": "$SPEAKER_ID",
    "speaker_name": "Remote Colleague",
    "language": "Korean (한국어)",
    "gender": "unspecified",
    "age_range": "unspecified",
    "accent": "unspecified",
    "recording_environment": {
        "microphone": "unspecified",
        "room_type": "unspecified",
        "noise_level": "unspecified",
        "recording_software": "unspecified"
    },
    "recording_sessions": {
        "target_phrases": 50,
        "completed_phrases": $processed_count,
        "total_duration_minutes": $(echo "scale=1; $total_duration / 60" | bc 2>/dev/null || echo "0"),
        "session_dates": ["$(date +%Y-%m-%d)"],
        "notes": "Processed from remote recording package"
    },
    "voice_characteristics": {
        "speaking_pace": "unspecified",
        "vocal_energy": "unspecified",
        "formality_level": "unspecified",
        "pronunciation_style": "unspecified"
    },
    "technical_specs": {
        "sample_rate": "22050Hz",
        "bit_depth": "16-bit",
        "channels": "mono",
        "format": "PCM WAV",
        "target_duration_per_clip": "5-10 seconds"
    },
    "created_date": "$(date +%Y-%m-%d)",
    "last_updated": "$(date +%Y-%m-%d)",
    "processing_log": {
        "source_files": $wav_count,
        "processed_files": $processed_count,
        "error_files": $error_count,
        "validation_level": "$VALIDATION_LEVEL"
    },
    "version": "1.0"
}
EOF
fi

# Create processing log
echo ""
echo "📋 Creating processing log..."

cat > "$TARGET_DIR/logs/processing_$(date +%Y%m%d_%H%M%S).log" << EOF
Remote Recording Processing Log
==============================

Date: $(date)
Speaker ID: $SPEAKER_ID
Source: $SOURCE_PATH
Validation Level: $VALIDATION_LEVEL

Files Summary:
- Source files: $wav_count
- Valid files: $valid_files
- Correctable files: $corrected_files
- Failed files: $failed_files
- Processed files: $processed_count
- Error files: $error_count

$(if command -v bc >/dev/null 2>&1 && [ "$total_duration" != "0" ]; then
    echo "Duration Summary:"
    echo "- Total duration: $(echo "scale=1; $total_duration / 60" | bc) minutes"
    echo "- Average duration: $(echo "scale=1; $total_duration / $wav_count" | bc) seconds per file"
fi)

Validation Details:
$(for wav_file in "$WAVS_DIR"/*.wav; do
    if [ -f "$wav_file" ]; then
        filename=$(basename "$wav_file")
        status="${validation_results[$filename]}"
        echo "- $filename: $status"
    fi
done)

Processing completed successfully.
EOF

# Clean up
rm -rf "$TEMP_DIR"

echo ""
echo "🎉 Integration Complete!"
echo "======================="
echo "✅ Processed: $processed_count files"
echo "❌ Errors: $error_count files"
echo "📁 Dataset location: $TARGET_DIR"
echo ""
echo "📊 Dataset Status:"
echo "   - Audio files: $(ls -1 "$TARGET_DIR/wavs"/*.wav 2>/dev/null | wc -l)"
echo "   - Metadata: $([ -f "$TARGET_DIR/metadata.csv" ] && echo "✅" || echo "❌")"
echo "   - Speaker info: $([ -f "$TARGET_DIR/speaker_info.json" ] && echo "✅" || echo "❌")"
echo ""
echo "🔍 Quality check the results with:"
echo "   ./validate_recordings.sh $TARGET_DIR"
echo ""
echo "🚀 Next steps:"
echo "   1. Review the processing log: $TARGET_DIR/logs/"
echo "   2. Validate audio quality: ./validate_recordings.sh $TARGET_DIR"
echo "   3. Update speaker_info.json with accurate details"
echo "   4. Add to training pipeline when ready"
