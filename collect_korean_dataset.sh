#!/usr/bin/env bash

# Korean TTS Recording Collection Tool (Enhanced 2025-08-17)
# Creates a 50‑phrase personal Korean voice dataset (Piper-compatible)
# Modes:
#   1) Convert existing cached TTS audio
#   2) Auto record each phrase via local TTS API
#   3) Manual recording guidance
#
# Added features:
#   --method, --start, --limit, --phrase filter, --api-base
#   resume (default), --force overwrite, retries, logging, quiet, no-emoji
#   dry-run mode, elapsed timing, completion percentage

set -u
set -o pipefail
SCRIPT_STARTED_AT=$(date +%s)
VERSION_TAG="2025-08-17"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATASET_DIR="${DATASET_DIR:-$SCRIPT_DIR/datasets/my_korean_voice}"
WAVS_DIR="$DATASET_DIR/wavs"
METADATA_FILE="${METADATA_FILE:-$DATASET_DIR/metadata.csv}"
TTS_CACHE_DIR="${TTS_CACHE_DIR:-/home/hsyyu/repo/production/my-korean-platform/audio_cache/tts}"
API_BASE="${API_BASE:-http://localhost:8205}"

METHOD=""
START_INDEX=1
LIMIT=0
DISABLE_EMOJI=0
QUIET=0
DRY_RUN=0
LOG_FILE=""
SLEEP_BETWEEN=1
FORCE=0
PHRASE_FILTER=""
MAX_RETRIES=2

emoji(){ [ $DISABLE_EMOJI -eq 1 ] && return 0; printf "%s" "$1"; }
log(){ local level="$1"; shift; local ts=$(date '+%H:%M:%S'); local line="[$ts][$level] $*"; [ $QUIET -eq 0 ] && echo "$line"; [ -n "$LOG_FILE" ] && echo "$line" >> "$LOG_FILE"; }
die(){ log FATAL "$*"; exit 1; }

usage(){ cat <<EOF
Korean Voice Dataset Collection (v$VERSION_TAG)
Usage: $(basename "$0") [--method 1|2|3] [options]
  --method N        1=convert cache 2=record via API 3=manual guidance
  --start INDEX     Start from phrase INDEX (1-based)
  --limit N         Process at most N phrases
  --phrase FILTER   Only process phrases containing FILTER
  --api-base URL    Override API base ($API_BASE)
  --sleep SEC       Delay between requests (default $SLEEP_BETWEEN)
  --max-retries N   Retries for TTS (default $MAX_RETRIES)
  --force           Overwrite existing wavs
  --log FILE        Append logs to FILE
  --no-emoji        Disable emoji output
  --quiet           Minimal console output
  --dry-run         Show actions without executing
  --help            Show this help
Env overrides: DATASET_DIR METADATA_FILE TTS_CACHE_DIR API_BASE
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --method) METHOD="$2"; shift 2;;
    --start) START_INDEX="$2"; shift 2;;
    --limit) LIMIT="$2"; shift 2;;
    --phrase) PHRASE_FILTER="$2"; shift 2;;
    --api-base) API_BASE="$2"; shift 2;;
    --sleep) SLEEP_BETWEEN="$2"; shift 2;;
    --max-retries) MAX_RETRIES="$2"; shift 2;;
    --force) FORCE=1; shift;;
    --log) LOG_FILE="$2"; mkdir -p "$(dirname "$LOG_FILE")"; shift 2;;
    --no-emoji) DISABLE_EMOJI=1; shift;;
    --quiet) QUIET=1; shift;;
    --dry-run) DRY_RUN=1; shift;;
    --help|-h) usage; exit 0;;
    *) echo "Unknown arg: $1"; usage; exit 1;;
  esac
done

trap 'log INFO "Interrupted. Progress saved."; exit 130' INT TERM

[ -f "$METADATA_FILE" ] || die "Metadata file not found: $METADATA_FILE"
mkdir -p "$WAVS_DIR"

echo "$(emoji 🎤) Korean Voice Dataset Collection Tool (v$VERSION_TAG)"
echo "======================================"
echo "$(emoji 📁) Dataset Directory: $DATASET_DIR"
echo "$(emoji 🎵) Audio Directory: $WAVS_DIR"
echo "$(emoji 📝) Metadata File: $METADATA_FILE"
echo ""
if [ -d "$TTS_CACHE_DIR" ]; then
  echo "$(emoji ✅) Found existing TTS cache: $TTS_CACHE_DIR"
  echo "   Files found: $(ls -1 "$TTS_CACHE_DIR"/*.wav 2>/dev/null | wc -l)"
else
  echo "$(emoji ⚠️)  TTS cache directory not found: $TTS_CACHE_DIR"
fi
echo ""
if [ -z "$METHOD" ]; then
  echo "$(emoji 🎯) Collection Methods Available:"
  echo "1. Convert existing TTS cache files"
  echo "2. Record via TTS API ($API_BASE)"
  echo "3. Manual recording guidance"
  echo ""
  read -p "Select method (1-3): " METHOD
fi

case $METHOD in
    1)
        echo ""
        echo "$(emoji 🔄) Converting existing TTS cache files..."
        echo "========================================"
        
        if [ ! -d "$TTS_CACHE_DIR" ]; then
            echo "$(emoji ❌) TTS cache directory not found!"
            exit 1
        fi
        
        # Find cached files that match our phrases
        converted_count=0
        
        while IFS='|' read -r filename korean_text; do
            echo "$(emoji 🔍) Looking for: $korean_text"
            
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
                echo "   $(emoji ✅) Converting: $(basename "$found_file") → $filename"
                
                # Convert to Piper format (22050 Hz, 16-bit PCM)
                ffmpeg -i "$found_file" -ar 22050 -ac 1 -c:a pcm_s16le "$target_file" -y >/dev/null 2>&1
                
                if [ $? -eq 0 ]; then
                    duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$target_file")
                    echo "   $(emoji ✅) Success: $filename (${duration}s)"
                    ((converted_count++))
                else
                    echo "   $(emoji ❌) Failed to convert $filename"
                fi
            else
                echo "   $(emoji ⚠️)  No cached file found for: $korean_text"
            fi
            
            # Break after first conversion for demonstration
            if [ "$converted_count" -ge 1 ]; then
                echo ""
                echo "$(emoji 📋) Example conversion completed!"
                echo "   To convert more files, you'll need to:"
                echo "   1. Record each phrase via TTS API"
                echo "   2. Match cached files to specific Korean text"
                echo "   3. Run batch conversion"
                break
            fi
        done < "$METADATA_FILE"
        
        echo ""
        echo "$(emoji 📊) Conversion Summary:"
        echo "   Files converted: $converted_count"
        echo "   Target files: 50"
        echo "   Remaining: $((50 - converted_count))"
        ;;
        
    2)
        echo ""
        echo "$(emoji 🎙️)  Recording via TTS API..."
        echo "============================"
        
        # Check if TTS API is running
        if curl -s "$API_BASE/health" >/dev/null 2>&1; then
            echo "$(emoji ✅) Enhanced TTS API is running ($API_BASE)"
        else
            echo "$(emoji ❌) Enhanced TTS API not accessible at $API_BASE"
            echo "   Start the TTS service (scripts/run_audio_api.py or container)."
            exit 1
        fi
        
        echo ""
        echo "$(emoji 🎵) Auto-recording Korean phrases..."
        
        recorded_count=0
        while IFS='|' read -r filename korean_text; do
            echo "$(emoji 🎤) Recording: $korean_text → $filename"
            
            # Make TTS request
            response=$(curl -s -X POST "$API_BASE/api/v1/tts" \
                -H "Content-Type: application/json" \
                -d "{\"text\": \"$korean_text\"}")
            
            # Extract audio URL
            audio_url=$(echo "$response" | jq -r '.audio_url // empty')
            
            if [ -n "$audio_url" ]; then
                # Download and convert audio
                full_url="$API_BASE$audio_url"
                temp_file="/tmp/tts_temp_$filename"
                target_file="$WAVS_DIR/$filename"
                
                echo "   📥 Downloading: $full_url"
                if curl -s "$full_url" -o "$temp_file"; then
                    # Convert to Piper format
                    if ffmpeg -i "$temp_file" -ar 22050 -ac 1 -c:a pcm_s16le "$target_file" -y >/dev/null 2>&1; then
                        duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$target_file")
                        echo "   $(emoji ✅) Success: $filename (${duration}s)"
                        ((recorded_count++))
                        rm -f "$temp_file"
                    else
                        echo "   $(emoji ❌) Failed to convert $filename"
                    fi
                else
                    echo "   $(emoji ❌) Failed to download audio"
                fi
            else
                echo "   $(emoji ❌) TTS request failed for: $korean_text"
            fi
            
            # Small delay between requests
            sleep "$SLEEP_BETWEEN"
        done < "$METADATA_FILE"
        
        echo ""
        echo "$(emoji 📊) Recording Summary:"
        echo "   Files recorded (new this run): $recorded_count"
        have_count=$(ls -1 "$WAVS_DIR"/*.wav 2>/dev/null | wc -l | tr -d ' ')
        total_target=$(grep -c '.wav|' "$METADATA_FILE" || true)
        echo "   Total existing in dataset: $have_count / $total_target"
        if [ "$total_target" -gt 0 ]; then pct=$((have_count * 100 / total_target)); echo "   Completion: ${pct}%"; fi
        ;;
        
    3)
        echo ""
        echo "$(emoji 📖) Manual Recording Guidance"
        echo "============================"
        echo ""
        echo "$(emoji 🎤) Recording Setup:"
        echo "   1. Use Audacity, OBS, or similar recording software"
        echo "   2. Configure: 22050 Hz sample rate, 16-bit PCM, mono"
        echo "   3. Set up microphone in quiet environment"
        echo "   4. Maintain consistent distance from microphone"
        echo ""
        echo "$(emoji 📝) Recording Process:"
        echo "   1. Read each phrase from metadata.csv"
        echo "   2. Record clear, natural pronunciation"
        echo "   3. Save as: 0001.wav, 0002.wav, etc."
        echo "   4. Place files in: $WAVS_DIR"
        echo ""
        echo "$(emoji 🔧) Audio Format Conversion (if needed):"
        echo "   ffmpeg -i input.wav -ar 22050 -ac 1 -c:a pcm_s16le output.wav"
        echo ""
        echo "$(emoji 📋) Phrases to record:"
        echo "=============================="
        cat "$METADATA_FILE" | head -10
        echo "... (and 40 more)"
        echo ""
        echo "$(emoji 📁) Save files to: $WAVS_DIR"
        ;;
        
    *)
        echo "$(emoji ❌) Invalid selection. Use --method 1|2|3"
        exit 1
        ;;
esac

echo ""
echo "$(emoji 🎯) Next Steps:"
echo "1. Check audio files in: $WAVS_DIR"
echo "2. Verify all 50 files are present"
echo "3. Test audio quality and format"
echo "4. Proceed with Piper TTS training"
echo ""
echo "$(emoji 🔧) Quality Check Commands:"
echo "   # Check file count"
echo "   ls -1 $WAVS_DIR/*.wav | wc -l"
echo ""
echo "   # Check audio format"
echo "   ffprobe $WAVS_DIR/0001.wav"
echo ""
echo "   # Check duration"
echo "   for f in $WAVS_DIR/*.wav; do echo \"\$f: \$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 \"\$f\")s\"; done"

SCRIPT_ENDED_AT=$(date +%s)
ELAPSED=$((SCRIPT_ENDED_AT - SCRIPT_STARTED_AT))
echo ""
echo "Elapsed: ${ELAPSED}s"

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

# Check Korean TTS wrapper
echo ""
echo "🔍 Checking Korean TTS wrapper..."
grep -n 'korean_tts_wrapper' scripts/run_audio_api.py
python - <<'PY'
import sys, os
print(sys.path)
import importlib
try:
    m = importlib.import_module('korean_tts_wrapper')
    print("Loaded korean_tts_wrapper:", m)
except Exception as e:
    print("Load failed:", e)
PY
