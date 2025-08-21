#!/bin/bash

# Dataset Management Script
# Comprehensive tool for managing multi-speaker Korean voice dataset

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATASETS_DIR="$SCRIPT_DIR/datasets"

show_help() {
    cat << 'EOF'
🎯 Korean Voice Dataset Manager
===============================

USAGE:
    ./manage_dataset.sh <command> [options]

COMMANDS:

📊 Dataset Overview:
    list                        - List all speakers and their status
    stats                       - Show detailed dataset statistics
    summary                     - Quick overview of all datasets

👤 Speaker Management:
    create <speaker_id> [name]  - Create new speaker recording package
    info <speaker_id>           - Show speaker information
    validate <speaker_id>       - Validate speaker's recordings
    update <speaker_id>         - Update speaker metadata

📦 Package Management:
    package <speaker_id>        - Create recording package for colleague
    process <speaker_id> <path> - Process received remote recordings
    merge <speaker_1> <speaker_2> - Merge two speaker datasets

🎵 Audio Operations:
    normalize <speaker_id>      - Normalize audio levels
    resample <speaker_id>       - Ensure correct sample rate
    trim <speaker_id>           - Remove silence from recordings
    analyze <speaker_id>        - Audio quality analysis

🚀 Training Preparation:
    prepare                     - Prepare all datasets for training
    export <format>             - Export dataset (piper|espeak|custom)
    split <ratio>              - Split into train/test sets
    manifest                   - Generate training manifest

🔧 Utilities:
    backup                     - Backup all datasets
    restore <backup_path>      - Restore from backup
    clean                      - Clean temporary files
    check                      - Check environment dependencies

EXAMPLES:

    # List all speakers
    ./manage_dataset.sh list

    # Create recording package for colleague
    ./manage_dataset.sh package speaker_002_alice "Alice Kim"

    # Process received recordings
    ./manage_dataset.sh process speaker_002_alice ~/Downloads/alice_recordings.zip

    # Validate recordings
    ./manage_dataset.sh validate speaker_001_yourname

    # Prepare for training
    ./manage_dataset.sh prepare

    # Export for Piper TTS
    ./manage_dataset.sh export piper

📞 For help with specific commands: ./manage_dataset.sh help <command>
EOF
}

show_command_help() {
    case "$1" in
        "package")
            echo "📦 Package Command Help"
            echo "======================="
            echo ""
            echo "Creates a complete recording kit for remote colleagues."
            echo ""
            echo "Usage:"
            echo "  ./manage_dataset.sh package <speaker_id> [speaker_name]"
            echo ""
            echo "What it creates:"
            echo "  - Recording guide and instructions"
            echo "  - 50 Korean phrases to record"
            echo "  - Audio format specifications"
            echo "  - Validation tools"
            echo "  - Technical documentation"
            echo ""
            echo "Output:"
            echo "  - Complete package in recording_packages/<speaker_id>/"
            echo "  - Ready to zip and share with colleague"
            ;;
        "process")
            echo "🎯 Process Command Help"
            echo "======================="
            echo ""
            echo "Integrates recordings received from remote colleagues."
            echo ""
            echo "Usage:"
            echo "  ./manage_dataset.sh process <speaker_id> <source_path> [validation_level]"
            echo ""
            echo "Source formats:"
            echo "  - Folder with wavs/ subdirectory"
            echo "  - ZIP file with recording package"
            echo ""
            echo "Validation levels:"
            echo "  - strict: Perfect format required, 50 files minimum"
            echo "  - moderate: Auto-correction allowed, 30 files minimum"
            echo "  - lenient: Accept imperfect files, 20 files minimum"
            ;;
        *)
            echo "❓ No specific help available for: $1"
            echo "Use './manage_dataset.sh help' for general usage"
            ;;
    esac
}

list_speakers() {
    echo "👥 Speaker List"
    echo "==============="
    echo ""
    
    if [ ! -d "$DATASETS_DIR" ]; then
        echo "No datasets directory found."
        return
    fi
    
    printf "%-20s %-15s %-10s %-15s %s\n" "SPEAKER ID" "NAME" "FILES" "DURATION" "STATUS"
    printf "%-20s %-15s %-10s %-15s %s\n" "----------" "----" "-----" "--------" "------"
    
    for speaker_dir in "$DATASETS_DIR"/speaker_*; do
        if [ -d "$speaker_dir" ]; then
            speaker_id=$(basename "$speaker_dir")
            
            # Get speaker name
            speaker_name="Unknown"
            if [ -f "$speaker_dir/speaker_info.json" ]; then
                speaker_name=$(grep -o '"speaker_name"[[:space:]]*:[[:space:]]*"[^"]*"' "$speaker_dir/speaker_info.json" | cut -d'"' -f4 2>/dev/null || echo "Unknown")
            fi
            
            # Count files
            file_count=0
            if [ -d "$speaker_dir/wavs" ]; then
                file_count=$(ls -1 "$speaker_dir/wavs"/*.wav 2>/dev/null | wc -l)
            fi
            
            # Calculate duration
            total_duration="0:00"
            if [ "$file_count" -gt 0 ] && command -v ffprobe >/dev/null 2>&1; then
                total_seconds=0
                for wav_file in "$speaker_dir/wavs"/*.wav; do
                    if [ -f "$wav_file" ]; then
                        duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$wav_file" 2>/dev/null)
                        if [ -n "$duration" ]; then
                            total_seconds=$(echo "$total_seconds + $duration" | bc 2>/dev/null || echo "$total_seconds")
                        fi
                    fi
                done
                if command -v bc >/dev/null 2>&1 && [ "$total_seconds" != "0" ]; then
                    minutes=$(echo "$total_seconds / 60" | bc)
                    seconds=$(echo "$total_seconds % 60" | bc)
                    total_duration=$(printf "%d:%02d" "$minutes" "$seconds")
                fi
            fi
            
            # Determine status
            if [ "$file_count" -eq 0 ]; then
                status="📝 Empty"
            elif [ "$file_count" -lt 20 ]; then
                status="🟡 Partial"
            elif [ "$file_count" -lt 40 ]; then
                status="🟠 Good"
            else
                status="✅ Complete"
            fi
            
            printf "%-20s %-15s %-10s %-15s %s\n" "$speaker_id" "$speaker_name" "$file_count" "$total_duration" "$status"
        fi
    done
}

show_stats() {
    echo "📊 Dataset Statistics"
    echo "===================="
    echo ""
    
    if [ ! -d "$DATASETS_DIR" ]; then
        echo "No datasets directory found."
        return
    fi
    
    total_speakers=0
    total_files=0
    total_duration=0
    complete_speakers=0
    partial_speakers=0
    empty_speakers=0
    
    for speaker_dir in "$DATASETS_DIR"/speaker_*; do
        if [ -d "$speaker_dir" ]; then
            ((total_speakers++))
            
            file_count=0
            if [ -d "$speaker_dir/wavs" ]; then
                file_count=$(ls -1 "$speaker_dir/wavs"/*.wav 2>/dev/null | wc -l)
            fi
            total_files=$((total_files + file_count))
            
            # Duration calculation
            if [ "$file_count" -gt 0 ] && command -v ffprobe >/dev/null 2>&1; then
                for wav_file in "$speaker_dir/wavs"/*.wav; do
                    if [ -f "$wav_file" ]; then
                        duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$wav_file" 2>/dev/null)
                        if [ -n "$duration" ]; then
                            total_duration=$(echo "$total_duration + $duration" | bc 2>/dev/null || echo "$total_duration")
                        fi
                    fi
                done
            fi
            
            # Categorize speakers
            if [ "$file_count" -eq 0 ]; then
                ((empty_speakers++))
            elif [ "$file_count" -ge 40 ]; then
                ((complete_speakers++))
            else
                ((partial_speakers++))
            fi
        fi
    done
    
    echo "Overall Statistics:"
    echo "  Total Speakers: $total_speakers"
    echo "  Total Audio Files: $total_files"
    
    if command -v bc >/dev/null 2>&1 && [ "$total_duration" != "0" ]; then
        total_hours=$(echo "scale=1; $total_duration / 3600" | bc)
        total_minutes=$(echo "scale=0; $total_duration / 60" | bc)
        echo "  Total Duration: ${total_hours} hours (${total_minutes} minutes)"
        
        if [ "$total_files" -gt 0 ]; then
            avg_duration=$(echo "scale=1; $total_duration / $total_files" | bc)
            echo "  Average per File: ${avg_duration} seconds"
        fi
    fi
    
    echo ""
    echo "Speaker Status:"
    echo "  ✅ Complete (40+ files): $complete_speakers"
    echo "  🟡 Partial (1-39 files): $partial_speakers"
    echo "  📝 Empty (0 files): $empty_speakers"
    
    echo ""
    echo "Quality Metrics:"
    if [ "$total_files" -gt 0 ]; then
        coverage=$(echo "scale=1; $total_files * 100 / ($total_speakers * 50)" | bc 2>/dev/null || echo "0")
        echo "  Dataset Coverage: ${coverage}% (target: 50 files per speaker)"
        
        if [ "$complete_speakers" -gt 0 ]; then
            completion_rate=$(echo "scale=1; $complete_speakers * 100 / $total_speakers" | bc)
            echo "  Speaker Completion Rate: ${completion_rate}%"
        fi
    else
        echo "  Dataset Coverage: 0%"
        echo "  Speaker Completion Rate: 0%"
    fi
}

validate_speaker() {
    local speaker_id="$1"
    local speaker_dir="$DATASETS_DIR/$speaker_id"
    
    if [ ! -d "$speaker_dir" ]; then
        echo "❌ Speaker not found: $speaker_id"
        return 1
    fi
    
    echo "🔍 Validating Speaker: $speaker_id"
    echo "=================================="
    echo ""
    
    # Use existing validation script
    if [ -f "$SCRIPT_DIR/validate_recordings.sh" ]; then
        "$SCRIPT_DIR/validate_recordings.sh" "$speaker_dir"
    else
        echo "⚠️  Validation script not found"
        echo "Basic validation:"
        
        if [ -d "$speaker_dir/wavs" ]; then
            file_count=$(ls -1 "$speaker_dir/wavs"/*.wav 2>/dev/null | wc -l)
            echo "  Audio files: $file_count"
        else
            echo "  Audio files: 0"
        fi
        
        if [ -f "$speaker_dir/metadata.csv" ]; then
            echo "  ✅ Metadata file present"
        else
            echo "  ❌ Metadata file missing"
        fi
        
        if [ -f "$speaker_dir/speaker_info.json" ]; then
            echo "  ✅ Speaker info present"
        else
            echo "  ❌ Speaker info missing"
        fi
    fi
}

prepare_training() {
    echo "🚀 Preparing Dataset for Training"
    echo "================================="
    echo ""
    
    if [ ! -d "$DATASETS_DIR" ]; then
        echo "❌ No datasets directory found"
        return 1
    fi
    
    # Check speakers
    speaker_count=$(find "$DATASETS_DIR" -type d -name "speaker_*" | wc -l)
    if [ "$speaker_count" -eq 0 ]; then
        echo "❌ No speakers found in dataset"
        return 1
    fi
    
    echo "📊 Found $speaker_count speaker(s)"
    echo ""
    
    # Validate each speaker
    valid_speakers=0
    for speaker_dir in "$DATASETS_DIR"/speaker_*; do
        if [ -d "$speaker_dir" ]; then
            speaker_id=$(basename "$speaker_dir")
            file_count=$(ls -1 "$speaker_dir/wavs"/*.wav 2>/dev/null | wc -l)
            
            if [ "$file_count" -ge 20 ]; then
                echo "✅ $speaker_id: $file_count files (ready)"
                ((valid_speakers++))
            else
                echo "⚠️  $speaker_id: $file_count files (insufficient)"
            fi
        fi
    done
    
    echo ""
    if [ "$valid_speakers" -eq 0 ]; then
        echo "❌ No speakers have sufficient recordings for training"
        echo "Minimum 20 files per speaker required"
        return 1
    fi
    
    echo "🎯 $valid_speakers speaker(s) ready for training"
    echo ""
    
    # Create training structure
    training_dir="$SCRIPT_DIR/training_data"
    mkdir -p "$training_dir"/{audio,metadata}
    
    echo "📁 Creating training structure in: $training_dir"
    
    # Combine all audio files
    combined_count=0
    combined_metadata="$training_dir/metadata/combined_metadata.csv"
    speaker_list="$training_dir/metadata/speakers.txt"
    
    > "$combined_metadata"
    > "$speaker_list"
    
    for speaker_dir in "$DATASETS_DIR"/speaker_*; do
        if [ -d "$speaker_dir" ]; then
            speaker_id=$(basename "$speaker_dir")
            file_count=$(ls -1 "$speaker_dir/wavs"/*.wav 2>/dev/null | wc -l)
            
            if [ "$file_count" -ge 20 ]; then
                echo "Processing $speaker_id..."
                echo "$speaker_id" >> "$speaker_list"
                
                # Copy audio files with speaker prefix
                for wav_file in "$speaker_dir/wavs"/*.wav; do
                    if [ -f "$wav_file" ]; then
                        filename=$(basename "$wav_file")
                        new_filename="${speaker_id}_${filename}"
                        cp "$wav_file" "$training_dir/audio/$new_filename"
                        
                        # Add to combined metadata
                        if [ -f "$speaker_dir/metadata.csv" ]; then
                            text=$(grep "^${filename}|" "$speaker_dir/metadata.csv" | cut -d'|' -f2)
                            if [ -n "$text" ]; then
                                echo "${new_filename}|${text}|${speaker_id}" >> "$combined_metadata"
                                ((combined_count++))
                            fi
                        fi
                    fi
                done
            fi
        fi
    done
    
    # Create training manifest
    manifest_file="$training_dir/metadata/manifest.json"
    cat > "$manifest_file" << EOF
{
    "dataset_name": "Korean Multi-Speaker TTS Dataset",
    "created_date": "$(date)",
    "total_speakers": $valid_speakers,
    "total_files": $combined_count,
    "language": "Korean",
    "format": {
        "sample_rate": 22050,
        "channels": 1,
        "bit_depth": 16,
        "format": "PCM WAV"
    },
    "speakers": [
$(for speaker_dir in "$DATASETS_DIR"/speaker_*; do
    if [ -d "$speaker_dir" ]; then
        speaker_id=$(basename "$speaker_dir")
        file_count=$(ls -1 "$speaker_dir/wavs"/*.wav 2>/dev/null | wc -l)
        if [ "$file_count" -ge 20 ]; then
            echo "        \"$speaker_id\","
        fi
    fi
done | sed '$ s/,$//')
    ],
    "training_ready": true
}
EOF
    
    echo ""
    echo "✅ Training preparation complete!"
    echo ""
    echo "📊 Training Data Summary:"
    echo "  Speakers: $valid_speakers"
    echo "  Audio Files: $combined_count"
    echo "  Location: $training_dir"
    echo ""
    echo "📋 Generated Files:"
    echo "  - Combined audio: $training_dir/audio/"
    echo "  - Metadata: $combined_metadata"
    echo "  - Speaker list: $speaker_list"
    echo "  - Manifest: $manifest_file"
    echo ""
    echo "🚀 Next steps:"
    echo "  1. Review the training manifest"
    echo "  2. Split into train/test sets: ./manage_dataset.sh split 0.8"
    echo "  3. Start training with your TTS framework"
}

check_dependencies() {
    echo "🔧 Checking Dependencies"
    echo "========================"
    echo ""
    
    dependencies=("ffmpeg" "ffprobe" "bc" "unzip" "zip")
    optional=("sox" "python3" "pip")
    
    echo "Required dependencies:"
    all_present=true
    for dep in "${dependencies[@]}"; do
        if command -v "$dep" >/dev/null 2>&1; then
            echo "  ✅ $dep"
        else
            echo "  ❌ $dep (missing)"
            all_present=false
        fi
    done
    
    echo ""
    echo "Optional dependencies:"
    for dep in "${optional[@]}"; do
        if command -v "$dep" >/dev/null 2>&1; then
            echo "  ✅ $dep"
        else
            echo "  ⚠️  $dep (recommended)"
        fi
    done
    
    echo ""
    if $all_present; then
        echo "🎉 All required dependencies present!"
    else
        echo "❌ Missing required dependencies"
        echo ""
        echo "To install missing dependencies:"
        echo "  Ubuntu/Debian: sudo apt install ffmpeg bc unzip zip"
        echo "  CentOS/RHEL: sudo yum install ffmpeg bc unzip zip"
        echo "  macOS: brew install ffmpeg bc"
    fi
}

# Main command handling
case "$1" in
    "help")
        if [ -n "$2" ]; then
            show_command_help "$2"
        else
            show_help
        fi
        ;;
    "list")
        list_speakers
        ;;
    "stats")
        show_stats
        ;;
    "summary")
        echo "📋 Quick Dataset Summary"
        echo "======================="
        echo ""
        list_speakers
        echo ""
        show_stats
        ;;
    "package")
        if [ -z "$2" ]; then
            echo "❌ Speaker ID required"
            echo "Usage: $0 package <speaker_id> [speaker_name]"
            exit 1
        fi
        "$SCRIPT_DIR/create_recording_package.sh" "$2" "$3"
        ;;
    "process")
        if [ -z "$2" ] || [ -z "$3" ]; then
            echo "❌ Speaker ID and source path required"
            echo "Usage: $0 process <speaker_id> <source_path> [validation_level]"
            exit 1
        fi
        "$SCRIPT_DIR/process_remote_recordings.sh" "$2" "$3" "$4"
        ;;
    "validate")
        if [ -z "$2" ]; then
            echo "❌ Speaker ID required"
            echo "Usage: $0 validate <speaker_id>"
            exit 1
        fi
        validate_speaker "$2"
        ;;
    "info")
        if [ -z "$2" ]; then
            echo "❌ Speaker ID required"
            echo "Usage: $0 info <speaker_id>"
            exit 1
        fi
        speaker_dir="$DATASETS_DIR/$2"
        if [ -f "$speaker_dir/speaker_info.json" ]; then
            echo "👤 Speaker Information: $2"
            echo "=========================="
            cat "$speaker_dir/speaker_info.json" | python3 -m json.tool 2>/dev/null || cat "$speaker_dir/speaker_info.json"
        else
            echo "❌ No speaker info found for: $2"
        fi
        ;;
    "prepare")
        prepare_training
        ;;
    "check")
        check_dependencies
        ;;
    "clean")
        echo "🧹 Cleaning temporary files..."
        find "$SCRIPT_DIR" -name "*.tmp" -delete 2>/dev/null || true
        find "$SCRIPT_DIR" -name ".DS_Store" -delete 2>/dev/null || true
        rm -rf /tmp/process_recordings_* 2>/dev/null || true
        echo "✅ Cleanup complete"
        ;;
    *)
        echo "❌ Unknown command: $1"
        echo ""
        show_help
        exit 1
        ;;
esac
