#!/bin/bash

# Enhanced Terminal Korean Voice Recording with F-Key Controls
# Direct recording interface with function key shortcuts

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPEAKER_DIR="$SCRIPT_DIR/datasets/speaker_001_yourname"
WAVS_DIR="$SPEAKER_DIR/wavs"
METADATA_FILE="$SPEAKER_DIR/metadata.csv"
SESSIONS_DIR="$SPEAKER_DIR/recording_sessions"

# Create session timestamp
SESSION_ID=$(date +"%Y%m%d_%H%M%S")
SESSION_LOG="$SESSIONS_DIR/session_$SESSION_ID.log"

# Korean phrases array
PHRASES=(
    "안녕하세요."
    "오늘 날씨가 참 좋습니다."
    "저는 한국어를 배우고 있습니다."
    "커피 한 잔 주세요."
    "학교에 갑니다."
    "내일은 쉬는 날입니다."
    "시간이 있으면 영화 보러 갈까요?"
    "서울은 아주 큰 도시입니다."
    "저는 학생입니다."
    "이 책은 재미있습니다."
    "감사합니다."
    "죄송합니다."
    "괜찮아요."
    "제 이름은 민수입니다."
    "만나서 반갑습니다."
    "버스를 타고 회사에 갑니다."
    "지하철이 편리합니다."
    "물 한 병 주세요."
    "오늘은 화요일입니다."
    "내 생일은 5월 3일입니다."
    "지금 몇 시입니까?"
    "오전 열 시입니다."
    "저는 음악을 좋아합니다."
    "운동을 자주 합니다."
    "오늘 저녁에 친구를 만납니다."
    "저는 집에서 쉬고 싶습니다."
    "한국 음식은 맛있습니다."
    "김치찌개를 좋아합니다."
    "불고기도 맛있습니다."
    "라면은 간단합니다."
    "사과 세 개 주세요."
    "책상 위에 컴퓨터가 있습니다."
    "휴대폰이 어디에 있습니까?"
    "문을 닫아 주세요."
    "창문을 열어 주세요."
    "왼쪽으로 가세요."
    "오른쪽으로 가세요."
    "곧장 가면 됩니다."
    "여기는 도서관입니다."
    "조용히 해 주세요."
    "사진을 찍어도 됩니까?"
    "지금 비가 옵니다."
    "눈이 내리고 있습니다."
    "바람이 많이 붑니다."
    "오늘은 덥습니다."
    "겨울에는 춥습니다."
    "여름 방학이 기다려집니다."
    "학교에서 친구들과 놀았습니다."
    "시험이 어렵습니다."
    "저는 매일 한국어를 연습합니다."
)

# Global variables
current_phrase=0
recording_pid=""
is_recording=false
last_recording=""

# Setup directories
mkdir -p "$WAVS_DIR" "$SESSIONS_DIR"

# Function to clear screen and show interface
show_interface() {
    clear
    echo "╔════════════════════════════════════════════════════════════════════╗"
    echo "║                    🎤 Korean Voice Recording Terminal               ║"
    echo "╠════════════════════════════════════════════════════════════════════╣"
    echo "║ Session: $SESSION_ID                           ║"
    echo "║ Progress: $(printf "%2d" $((current_phrase + 1)))/50 phrases                                        ║"
    echo "╠════════════════════════════════════════════════════════════════════╣"
    echo "║                                                                    ║"
    echo "║  Current Phrase (#$(printf "%02d" $((current_phrase + 1)))):                                    ║"
    echo "║                                                                    ║"
    echo "║  📝 ${PHRASES[$current_phrase]}"
    printf "║%$((68 - ${#PHRASES[$current_phrase]}))s║\n" ""
    echo "║                                                                    ║"
    echo "╠════════════════════════════════════════════════════════════════════╣"
    if [ "$is_recording" = true ]; then
        echo "║ 🔴 RECORDING... Press F2 to STOP                                  ║"
    else
        echo "║ ⏸️  Ready to record. Press F1 to START                            ║"
    fi
    echo "╠════════════════════════════════════════════════════════════════════╣"
    echo "║ Controls:                                                          ║"
    echo "║  F1  - 🎤 Start/Resume Recording                                   ║"
    echo "║  F2  - ⏹️  Stop Recording                                          ║"
    echo "║  F3  - ▶️  Play Last Recording                                     ║"
    echo "║  F4  - ➡️  Next Phrase                                            ║"
    echo "║  F5  - ⬅️  Previous Phrase                                        ║"
    echo "║  F6  - 🔄 Re-record Current Phrase                               ║"
    echo "║  F9  - 📊 Show Statistics                                         ║"
    echo "║  F10 - ❌ Exit Program                                            ║"
    echo "╠════════════════════════════════════════════════════════════════════╣"
    
    # Show file status
    filename=$(printf "%04d.wav" $((current_phrase + 1)))
    if [ -f "$WAVS_DIR/$filename" ]; then
        echo "║ Status: ✅ File $filename exists                                 ║"
    else
        echo "║ Status: 📝 File $filename not recorded yet                       ║"
    fi
    echo "╚════════════════════════════════════════════════════════════════════╝"
    echo ""
    echo "💡 Tip: Speak clearly and naturally. Maintain 6-12 inches from microphone."
    echo ""
}

# Function to handle microphone conflicts
resolve_audio_conflicts() {
    echo "🔧 Resolving audio conflicts..."
    
    # Try to kill common conflicting processes
    pkill -f "arecord" 2>/dev/null || true
    pkill -f "voice.*api" 2>/dev/null || true
    
    # Wait a moment for processes to clean up
    sleep 1
    
    echo "✅ Audio conflict resolution attempted"
}

# Function to start recording
start_recording() {
    if [ "$is_recording" = true ]; then
        return
    fi
    
    filename=$(printf "%04d.wav" $((current_phrase + 1)))
    filepath="$WAVS_DIR/$filename"
    
    # Remove existing file if re-recording
    rm -f "$filepath"
    
    # Try to start recording with different audio devices
    for device in default pulse hw:0,0 plughw:0,0; do
        if arecord -D "$device" -f S16_LE -r 22050 -c 1 "$filepath" >/dev/null 2>&1 & then
            recording_pid=$!
            is_recording=true
            last_recording="$filepath"
            echo "🎤 Recording started with device: $device" >> "$SESSION_LOG"
            break
        fi
    done
    
    if [ "$is_recording" != true ]; then
        resolve_audio_conflicts
        # Try once more after conflict resolution
        if arecord -D default -f S16_LE -r 22050 -c 1 "$filepath" >/dev/null 2>&1 & then
            recording_pid=$!
            is_recording=true
            last_recording="$filepath"
        fi
    fi
}

# Function to stop recording
stop_recording() {
    if [ "$is_recording" = false ]; then
        return
    fi
    
    if [ -n "$recording_pid" ]; then
        kill $recording_pid 2>/dev/null || true
        wait $recording_pid 2>/dev/null || true
    fi
    
    is_recording=false
    recording_pid=""
    
    # Validate the recording
    if [ -f "$last_recording" ]; then
        # Check if file has content (size > 1000 bytes for a meaningful recording)
        file_size=$(stat -c%s "$last_recording" 2>/dev/null || echo "0")
        if [ "$file_size" -gt 1000 ]; then
            echo "✅ Recording saved: $(basename "$last_recording")" >> "$SESSION_LOG"
        else
            echo "⚠️  Recording too short, may need to re-record" >> "$SESSION_LOG"
        fi
    fi
}

# Function to play last recording
play_recording() {
    if [ -n "$last_recording" ] && [ -f "$last_recording" ]; then
        echo "▶️  Playing: $(basename "$last_recording")" >> "$SESSION_LOG"
        aplay "$last_recording" 2>/dev/null &
    else
        filename=$(printf "%04d.wav" $((current_phrase + 1)))
        filepath="$WAVS_DIR/$filename"
        if [ -f "$filepath" ]; then
            echo "▶️  Playing: $filename" >> "$SESSION_LOG"
            aplay "$filepath" 2>/dev/null &
        fi
    fi
}

# Function to go to next phrase
next_phrase() {
    if [ $current_phrase -lt $((${#PHRASES[@]} - 1)) ]; then
        current_phrase=$((current_phrase + 1))
        last_recording=""
    fi
}

# Function to go to previous phrase
prev_phrase() {
    if [ $current_phrase -gt 0 ]; then
        current_phrase=$((current_phrase - 1))
        last_recording=""
    fi
}

# Function to show statistics
show_stats() {
    clear
    echo "📊 Recording Session Statistics"
    echo "================================"
    echo ""
    echo "Session ID: $SESSION_ID"
    echo "Current phrase: $((current_phrase + 1))/50"
    echo ""
    
    recorded_count=0
    total_duration=0
    
    echo "📁 Recorded files:"
    for i in $(seq 1 50); do
        filename=$(printf "%04d.wav" $i)
        if [ -f "$WAVS_DIR/$filename" ]; then
            recorded_count=$((recorded_count + 1))
            if command -v ffprobe >/dev/null 2>&1; then
                duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$WAVS_DIR/$filename" 2>/dev/null || echo "0")
                printf "  ✅ %s (%.1fs)\n" "$filename" "$duration"
                total_duration=$(echo "$total_duration + $duration" | bc 2>/dev/null || echo "$total_duration")
            else
                echo "  ✅ $filename"
            fi
        else
            echo "  ❌ $filename"
        fi
    done
    
    echo ""
    echo "Summary:"
    echo "  Recorded: $recorded_count/50 files"
    echo "  Completion: $((recorded_count * 100 / 50))%"
    
    if command -v bc >/dev/null 2>&1 && [ "$total_duration" != "0" ]; then
        minutes=$(echo "$total_duration / 60" | bc)
        seconds=$(echo "$total_duration % 60" | bc)
        echo "  Total duration: ${minutes}m ${seconds}s"
    fi
    
    echo ""
    echo "Press any key to return to recording..."
    read -n 1
}

# Function to handle function key input
handle_input() {
    while true; do
        # Read function key input
        read -rsn1 input
        
        # Handle escape sequences (function keys)
        if [[ $input == $'\x1b' ]]; then
            read -rsn2 input
            case $input in
                'OP') # F1
                    start_recording
                    ;;
                'OQ') # F2
                    stop_recording
                    ;;
                'OR') # F3
                    play_recording
                    ;;
                'OS') # F4
                    next_phrase
                    ;;
                '[15~') # F5
                    prev_phrase
                    ;;
                '[17~') # F6
                    stop_recording
                    sleep 0.5
                    start_recording
                    ;;
                '[20~') # F9
                    show_stats
                    ;;
                '[21~') # F10
                    stop_recording
                    echo ""
                    echo "👋 Recording session ended."
                    echo "📁 Recordings saved in: $WAVS_DIR"
                    exit 0
                    ;;
            esac
        else
            # Handle regular key input
            case $input in
                '1') start_recording ;;
                '2') stop_recording ;;
                '3') play_recording ;;
                '4') next_phrase ;;
                '5') prev_phrase ;;
                '6') 
                    stop_recording
                    sleep 0.5
                    start_recording
                    ;;
                '9') show_stats ;;
                '0'|'q') 
                    stop_recording
                    echo ""
                    echo "👋 Recording session ended."
                    exit 0
                    ;;
            esac
        fi
        
        # Update display after each action
        show_interface
    done
}

# Main execution
echo "🎤 Initializing Korean Voice Recording Terminal..."
echo "=================================================="

# Check dependencies
if ! command -v arecord >/dev/null 2>&1; then
    echo "❌ arecord not found. Installing ALSA utilities..."
    sudo apt update && sudo apt install -y alsa-utils
fi

# Resolve any initial audio conflicts
resolve_audio_conflicts

# Start session log
echo "Recording session started: $(date)" > "$SESSION_LOG"
echo "Session ID: $SESSION_ID" >> "$SESSION_LOG"

# Set up terminal for function key detection
echo "🔧 Setting up terminal for F-key detection..."

# Enable function key mode
tput smkx 2>/dev/null || true

# Trap to restore terminal on exit
trap 'tput rmkx 2>/dev/null || true; stop_recording; echo "Terminal restored."' EXIT

echo "✅ Setup complete!"
echo ""
echo "📋 Instructions:"
echo "  - Use F1-F10 function keys for control"
echo "  - Or use number keys 1-9,0 as shortcuts"
echo "  - F1/1: Start recording"
echo "  - F2/2: Stop recording"
echo "  - F3/3: Play recording"
echo "  - F4/4: Next phrase"
echo "  - F5/5: Previous phrase"
echo "  - F6/6: Re-record"
echo "  - F9/9: Statistics"
echo "  - F10/0: Exit"
echo ""
read -p "Press Enter to start recording interface..."

# Start the interface
show_interface
handle_input
