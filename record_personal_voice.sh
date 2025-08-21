#!/bin/bash

# Personal Korean Voice Recording Script
# Interactive recording session for speaker_001_yourname

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPEAKER_DIR="$SCRIPT_DIR/datasets/speaker_001_yourname"
WAVS_DIR="$SPEAKER_DIR/wavs"
METADATA_FILE="$SPEAKER_DIR/metadata.csv"
SESSIONS_DIR="$SPEAKER_DIR/recording_sessions"
SPEAKER_INFO="$SPEAKER_DIR/speaker_info.json"

# Function to launch web-based recording interface
launch_web_recording() {
    echo "🌐 Creating Web-Based Recording Interface..."
    echo "=========================================="
    
    # Create web recording directory
    WEB_DIR="$SCRIPT_DIR/web_recording"
    mkdir -p "$WEB_DIR"
    
    # Create HTML recording interface
    cat > "$WEB_DIR/index.html" << 'EOF'
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Korean Voice Recording</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            min-height: 100vh;
        }
        .container {
            background: rgba(255, 255, 255, 0.1);
            border-radius: 15px;
            padding: 30px;
            backdrop-filter: blur(10px);
        }
        .title {
            text-align: center;
            margin-bottom: 30px;
            font-size: 2rem;
        }
        .phrase-container {
            background: rgba(255, 255, 255, 0.2);
            border-radius: 10px;
            padding: 20px;
            margin: 20px 0;
            text-align: center;
        }
        .korean-text {
            font-size: 1.8rem;
            font-weight: bold;
            margin: 10px 0;
        }
        .controls {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin: 20px 0;
        }
        button {
            padding: 12px 24px;
            font-size: 1rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s;
        }
        .record-btn {
            background: #ff4757;
            color: white;
        }
        .record-btn:hover {
            background: #ff3838;
        }
        .record-btn.recording {
            background: #ff6b7a;
            animation: pulse 1s infinite;
        }
        .stop-btn {
            background: #2f3542;
            color: white;
        }
        .play-btn {
            background: #5352ed;
            color: white;
        }
        .next-btn {
            background: #2ed573;
            color: white;
        }
        .progress {
            text-align: center;
            margin: 20px 0;
            font-size: 1.2rem;
        }
        .status {
            text-align: center;
            margin: 10px 0;
            font-weight: bold;
        }
        @keyframes pulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
        }
        .download-section {
            background: rgba(255, 255, 255, 0.2);
            border-radius: 10px;
            padding: 20px;
            margin: 20px 0;
            text-align: center;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1 class="title">🎤 Korean Voice Recording</h1>
        
        <div class="progress">
            Progress: <span id="progress">0</span> / 50 phrases
        </div>
        
        <div class="phrase-container">
            <div class="korean-text" id="koreanText">Ready to start recording</div>
            <div id="phraseNumber">Click "Start Recording" to begin</div>
        </div>
        
        <div class="controls">
            <button id="recordBtn" class="record-btn">🎤 Start Recording</button>
            <button id="stopBtn" class="stop-btn" disabled>⏹️ Stop</button>
            <button id="playBtn" class="play-btn" disabled>▶️ Play</button>
            <button id="nextBtn" class="next-btn" disabled>➡️ Next Phrase</button>
        </div>
        
        <div class="status" id="status">Ready to record</div>
        
        <div class="download-section">
            <h3>📁 Download Recordings</h3>
            <div id="downloadList"></div>
            <button onclick="downloadAll()">📦 Download All as ZIP</button>
        </div>
    </div>

    <script>
        const phrases = [
            "안녕하세요.",
            "오늘 날씨가 참 좋습니다.",
            "저는 한국어를 배우고 있습니다.",
            "커피 한 잔 주세요.",
            "학교에 갑니다.",
            "내일은 쉬는 날입니다.",
            "시간이 있으면 영화 보러 갈까요?",
            "서울은 아주 큰 도시입니다.",
            "저는 학생입니다.",
            "이 책은 재미있습니다.",
            "감사합니다.",
            "죄송합니다.",
            "괜찮아요.",
            "제 이름은 민수입니다.",
            "만나서 반갑습니다.",
            "버스를 타고 회사에 갑니다.",
            "지하철이 편리합니다.",
            "물 한 병 주세요.",
            "오늘은 화요일입니다.",
            "내 생일은 5월 3일입니다.",
            "지금 몇 시입니까?",
            "오전 열 시입니다.",
            "저는 음악을 좋아합니다.",
            "운동을 자주 합니다.",
            "오늘 저녁에 친구를 만납니다.",
            "저는 집에서 쉬고 싶습니다.",
            "한국 음식은 맛있습니다.",
            "김치찌개를 좋아합니다.",
            "불고기도 맛있습니다.",
            "라면은 간단합니다.",
            "사과 세 개 주세요.",
            "책상 위에 컴퓨터가 있습니다.",
            "휴대폰이 어디에 있습니까?",
            "문을 닫아 주세요.",
            "창문을 열어 주세요.",
            "왼쪽으로 가세요.",
            "오른쪽으로 가세요.",
            "곧장 가면 됩니다.",
            "여기는 도서관입니다.",
            "조용히 해 주세요.",
            "사진을 찍어도 됩니까?",
            "지금 비가 옵니다.",
            "눈이 내리고 있습니다.",
            "바람이 많이 붑니다.",
            "오늘은 덥습니다.",
            "겨울에는 춥습니다.",
            "여름 방학이 기다려집니다.",
            "학교에서 친구들과 놀았습니다.",
            "시험이 어렵습니다.",
            "저는 매일 한국어를 연습합니다."
        ];

        let currentPhrase = 0;
        let mediaRecorder;
        let audioChunks = [];
        let recordings = {};

        const recordBtn = document.getElementById('recordBtn');
        const stopBtn = document.getElementById('stopBtn');
        const playBtn = document.getElementById('playBtn');
        const nextBtn = document.getElementById('nextBtn');
        const status = document.getElementById('status');
        const koreanText = document.getElementById('koreanText');
        const phraseNumber = document.getElementById('phraseNumber');
        const progress = document.getElementById('progress');

        // Initialize
        updateDisplay();

        // Request microphone permission
        navigator.mediaDevices.getUserMedia({ audio: true })
            .then(stream => {
                mediaRecorder = new MediaRecorder(stream);
                
                mediaRecorder.ondataavailable = event => {
                    audioChunks.push(event.data);
                };
                
                mediaRecorder.onstop = () => {
                    const audioBlob = new Blob(audioChunks, { type: 'audio/wav' });
                    const filename = String(currentPhrase + 1).padStart(4, '0') + '.wav';
                    recordings[filename] = audioBlob;
                    
                    // Create download link
                    const url = URL.createObjectURL(audioBlob);
                    const downloadList = document.getElementById('downloadList');
                    const link = document.createElement('a');
                    link.href = url;
                    link.download = filename;
                    link.textContent = `📁 ${filename}`;
                    link.style.display = 'block';
                    link.style.margin = '5px 0';
                    downloadList.appendChild(link);
                    
                    // Enable play and next buttons
                    playBtn.disabled = false;
                    nextBtn.disabled = false;
                    
                    // Auto-play recording
                    const audio = new Audio(url);
                    audio.play();
                    
                    status.textContent = 'Recording complete! Listen and click Next to continue.';
                    audioChunks = [];
                };
                
                status.textContent = 'Microphone ready. Click "Start Recording" to begin.';
            })
            .catch(err => {
                status.textContent = 'Microphone access denied. Please allow microphone access.';
                console.error('Error accessing microphone:', err);
            });

        recordBtn.addEventListener('click', startRecording);
        stopBtn.addEventListener('click', stopRecording);
        playBtn.addEventListener('click', playRecording);
        nextBtn.addEventListener('click', nextPhrase);

        function updateDisplay() {
            if (currentPhrase < phrases.length) {
                koreanText.textContent = phrases[currentPhrase];
                phraseNumber.textContent = `Phrase ${currentPhrase + 1} of ${phrases.length}`;
                progress.textContent = currentPhrase;
            } else {
                koreanText.textContent = 'All phrases completed! 🎉';
                phraseNumber.textContent = 'Great job!';
                progress.textContent = phrases.length;
                recordBtn.disabled = true;
            }
        }

        function startRecording() {
            if (mediaRecorder && mediaRecorder.state === 'inactive') {
                audioChunks = [];
                mediaRecorder.start();
                
                recordBtn.disabled = true;
                recordBtn.classList.add('recording');
                stopBtn.disabled = false;
                playBtn.disabled = true;
                nextBtn.disabled = true;
                
                status.textContent = '🔴 Recording... Speak clearly!';
            }
        }

        function stopRecording() {
            if (mediaRecorder && mediaRecorder.state === 'recording') {
                mediaRecorder.stop();
                
                recordBtn.disabled = false;
                recordBtn.classList.remove('recording');
                stopBtn.disabled = true;
                
                status.textContent = 'Processing recording...';
            }
        }

        function playRecording() {
            const filename = String(currentPhrase + 1).padStart(4, '0') + '.wav';
            if (recordings[filename]) {
                const url = URL.createObjectURL(recordings[filename]);
                const audio = new Audio(url);
                audio.play();
                status.textContent = '▶️ Playing recording...';
            }
        }

        function nextPhrase() {
            currentPhrase++;
            updateDisplay();
            playBtn.disabled = true;
            nextBtn.disabled = true;
            status.textContent = 'Ready to record next phrase.';
        }

        function downloadAll() {
            // This is a simplified version - in a real implementation,
            // you'd want to create a proper ZIP file
            status.textContent = 'Individual downloads available above. Save each file to your wavs/ folder.';
        }
    </script>
</body>
</html>
EOF
    
    # Create a simple Python web server script
    cat > "$WEB_DIR/server.py" << 'EOF'
#!/usr/bin/env python3
import http.server
import socketserver
import webbrowser
import threading
import time
import os

PORT = 8207  # Use different port to avoid conflicts

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=os.path.dirname(os.path.abspath(__file__)), **kwargs)

def open_browser():
    time.sleep(1)
    webbrowser.open(f'http://localhost:{PORT}')

if __name__ == "__main__":
    # Open browser in a separate thread
    threading.Thread(target=open_browser).start()
    
    with socketserver.TCPServer(("", PORT), Handler) as httpd:
        print(f"🌐 Web recording interface running at http://localhost:{PORT}")
        print("📝 Recording instructions:")
        print("  1. Allow microphone access when prompted")
        print("  2. Click 'Start Recording' for each phrase")
        print("  3. Speak the Korean phrase clearly")
        print("  4. Click 'Stop' when finished")
        print("  5. Listen to your recording")
        print("  6. Click 'Next Phrase' to continue")
        print("  7. Download each WAV file and save to datasets/speaker_001_yourname/wavs/")
        print("")
        print("Press Ctrl+C to stop the server")
        
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\n🛑 Server stopped")
EOF
    
    chmod +x "$WEB_DIR/server.py"
    
    # Launch web server
    echo "🚀 Starting web recording server on port 8207..."
    cd "$WEB_DIR"
    python3 server.py
}

# Create session timestamp
SESSION_ID=$(date +"%Y%m%d_%H%M%S")
SESSION_LOG="$SESSIONS_DIR/session_$SESSION_ID.log"

echo "🎤 Personal Korean Voice Recording Session"
echo "=========================================="
echo "Speaker: Your Voice (speaker_001_yourname)"
echo "Session ID: $SESSION_ID"
echo "Date: $(date)"
echo ""

# Check recording setup
echo "🔧 Checking Recording Setup..."
echo "==============================="

# Check if arecord is available
if ! command -v arecord &> /dev/null; then
    echo "❌ arecord not found. Installing ALSA utilities..."
    sudo apt update && sudo apt install -y alsa-utils
fi

# Check if ffmpeg is available
if ! command -v ffmpeg &> /dev/null; then
    echo "❌ ffmpeg not found. Please install: sudo apt install ffmpeg"
    exit 1
fi

echo "✅ Recording tools available"

# Create directories
mkdir -p "$WAVS_DIR" "$SESSIONS_DIR"

# Check for microphone conflicts
echo ""
echo "🎵 Testing Recording Setup..."
echo "=============================="

# Check if microphone is in use
mic_users=$(fuser -v /dev/snd/* 2>/dev/null | grep -v "USER" || true)
audio_processes=$(ps aux | grep -E "(voice|audio|record|stream)" | grep -v grep || true)

if [ -n "$mic_users" ] || [ -n "$audio_processes" ]; then
    echo "⚠️  Microphone may be in use by other applications:"
    echo ""
    if [ -n "$audio_processes" ]; then
        echo "🔍 Audio-related processes found:"
        echo "$audio_processes" | while read line; do
            echo "   $line"
        done
        echo ""
    fi
    
    echo "📋 Options to resolve microphone conflict:"
    echo "1. Kill conflicting processes automatically"
    echo "2. Try recording anyway (may work with shared access)"
    echo "3. Launch enhanced terminal recording interface (F-keys)"
    echo "4. Launch web-based recording interface"
    echo "5. Exit and manually resolve conflicts"
    echo ""
    
    while true; do
        read -p "Choose option (1-5): " choice
        case $choice in
            1)
                echo "🛑 Stopping conflicting audio processes..."
                # Kill common audio processes that might conflict
                pkill -f "voice" 2>/dev/null || true
                pkill -f "audio_api" 2>/dev/null || true
                pkill -f "arecord" 2>/dev/null || true
                pkill -f "ffmpeg.*microphone" 2>/dev/null || true
                echo "✅ Attempted to stop conflicting processes"
                sleep 2
                break
                ;;
            2)
                echo "⚡ Proceeding with recording attempt..."
                break
                ;;
            3)
                echo "⌨️  Launching enhanced terminal recording interface..."
                exec "$SCRIPT_DIR/terminal_recording.sh"
                ;;
            4)
                echo "🌐 Launching web-based recording interface..."
                launch_web_recording
                exit 0
                ;;
            5)
                echo "❌ Exiting. Please manually stop other audio applications."
                exit 1
                ;;
            *)
                echo "Invalid choice. Please enter 1, 2, 3, 4, or 5."
                ;;
        esac
    done
fi

echo "We'll record a 3-second test to check your microphone."
echo "Please say: '테스트 레코딩입니다' (test recording)"
echo ""
read -p "Press Enter when ready to test..."

TEST_FILE="/tmp/voice_test_$SESSION_ID.wav"
echo "🔴 Recording test (3 seconds)..."

# Try recording with error handling
test_success=false
if arecord -D default -f S16_LE -r 22050 -c 1 -d 3 "$TEST_FILE" 2>/dev/null; then
    test_success=true
else
    echo "⚠️  Default recording failed. Trying alternative methods..."
    # Try different audio devices
    for device in hw:0,0 plughw:0,0 pulse; do
        echo "Trying device: $device"
        if arecord -D "$device" -f S16_LE -r 22050 -c 1 -d 3 "$TEST_FILE" 2>/dev/null; then
            test_success=true
            break
        fi
    done
fi

if [ "$test_success" = true ] && [ -f "$TEST_FILE" ]; then
    echo "✅ Test recording complete!"
    echo ""
    echo "🔊 Playing back your test recording..."
    aplay "$TEST_FILE" 2>/dev/null
    echo ""
    
    # Check audio levels
    echo "📊 Audio Analysis:"
    volume_info=$(ffmpeg -i "$TEST_FILE" -af "volumedetect" -f null - 2>&1 | grep "max_volume\|mean_volume")
    echo "$volume_info"
    
    echo ""
    read -p "Does the test recording sound clear? (y/n): " test_ok
    
    if [ "$test_ok" != "y" ]; then
        echo ""
        echo "🔧 Recording Setup Tips:"
        echo "- Check microphone connection"
        echo "- Adjust microphone distance (6-12 inches)"
        echo "- Ensure quiet environment"
        echo "- Speak clearly and at normal volume"
        echo ""
        read -p "Press Enter to try test recording again, or Ctrl+C to exit..."
        rm -f "$TEST_FILE"
        exec "$0"
    fi
    
    rm -f "$TEST_FILE"
else
    echo "❌ Test recording failed with all audio devices."
    echo ""
    echo "📋 Alternative Recording Options:"
    echo "1. Try enhanced terminal recording interface (F-keys)"
    echo "2. Try web-based recording interface"
    echo "3. Check audio settings and retry"
    echo "4. Exit and resolve audio conflicts manually"
    echo ""
    
    while true; do
        read -p "Choose option (1-4): " choice
        case $choice in
            1)
                echo "⌨️  Launching enhanced terminal recording interface..."
                exec "$SCRIPT_DIR/terminal_recording.sh"
                ;;
            2)
                echo "🌐 Launching web-based recording interface..."
                launch_web_recording
                exit 0
                ;;
            3)
                echo "🔧 Retrying audio setup..."
                exec "$0"
                ;;
            4)
                echo "❌ Exiting. Please resolve audio setup and try again."
                exit 1
                ;;
            *)
                echo "Invalid choice. Please enter 1, 2, 3, or 4."
                ;;
        esac
    done
fi

# Start recording session
echo ""
echo "🎯 Starting Korean Voice Recording Session"
echo "=========================================="
echo ""
echo "📋 Recording Guidelines:"
echo "- Speak clearly and naturally"
echo "- Maintain consistent volume and pace"
echo "- Pronounce Korean words carefully"
echo "- Take breaks if you feel tired"
echo "- Each recording should be 5-10 seconds"
echo ""

# Initialize session log
echo "# Recording Session Log" > "$SESSION_LOG"
echo "Session ID: $SESSION_ID" >> "$SESSION_LOG"
echo "Date: $(date)" >> "$SESSION_LOG"
echo "Speaker: speaker_001_yourname" >> "$SESSION_LOG"
echo "" >> "$SESSION_LOG"

# Get session preferences
echo "📝 Session Setup:"
read -p "How many phrases would you like to record this session? (1-50, or 'all'): " phrase_count

if [ "$phrase_count" = "all" ]; then
    phrase_count=50
fi

# Validate input
if ! [[ "$phrase_count" =~ ^[0-9]+$ ]] || [ "$phrase_count" -lt 1 ] || [ "$phrase_count" -gt 50 ]; then
    echo "❌ Invalid number. Please enter 1-50 or 'all'"
    exit 1
fi

echo ""
echo "🎤 Recording $phrase_count Korean phrases..."
echo "============================================"

recorded_count=0
session_start_time=$(date +%s)

# Read phrases and record
while IFS='|' read -r filename korean_text && [ "$recorded_count" -lt "$phrase_count" ]; do
    ((recorded_count++))
    
    echo ""
    echo "📱 Phrase $recorded_count/$phrase_count"
    echo "========================"
    echo "File: $filename"
    echo "Korean: $korean_text"
    echo ""
    
    # Check if file already exists
    target_file="$WAVS_DIR/$filename"
    if [ -f "$target_file" ]; then
        echo "⚠️  File $filename already exists."
        read -p "Overwrite? (y/n/skip): " overwrite_choice
        case $overwrite_choice in
            n|N)
                echo "Keeping existing file."
                continue
                ;;
            skip|s|S)
                echo "Skipping this phrase."
                continue
                ;;
            y|Y)
                echo "Will overwrite existing file."
                ;;
            *)
                echo "Invalid choice. Skipping."
                continue
                ;;
        esac
    fi
    
    # Recording loop (allow retakes)
    while true; do
        echo "🎯 Get ready to say: $korean_text"
        echo ""
        read -p "Press Enter when ready to record (or 'quit' to exit)..."
        
        if [ "$REPLY" = "quit" ]; then
            echo "Recording session ended by user."
            break 2
        fi
        
        echo "🔴 Recording in 3... 2... 1..."
        sleep 1
        
        # Record audio (10 second max)
        temp_file="/tmp/recording_$filename"
        echo "🎤 RECORDING NOW - Say: $korean_text"
        
        # Start recording in background and show progress
        arecord -D default -f S16_LE -r 22050 -c 1 -d 10 "$temp_file" 2>/dev/null &
        record_pid=$!
        
        # Show recording progress
        for i in {1..10}; do
            if ! kill -0 $record_pid 2>/dev/null; then
                break
            fi
            echo -n "."
            sleep 1
        done
        echo ""
        
        wait $record_pid
        
        if [ -f "$temp_file" ]; then
            echo "✅ Recording complete!"
            echo ""
            echo "🔊 Playing back your recording..."
            aplay "$temp_file" 2>/dev/null
            echo ""
            
            # Get recording duration
            duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$temp_file" 2>/dev/null)
            duration_rounded=$(printf "%.1f" "$duration")
            
            echo "Duration: ${duration_rounded}s"
            
            read -p "Keep this recording? (y/n/retry): " keep_choice
            case $keep_choice in
                y|Y|yes)
                    # Copy to final location
                    cp "$temp_file" "$target_file"
                    echo "✅ Saved: $filename"
                    
                    # Log the recording
                    echo "$(date '+%H:%M:%S') - $filename - $korean_text - ${duration_rounded}s - Success" >> "$SESSION_LOG"
                    
                    rm -f "$temp_file"
                    break
                    ;;
                n|N|no)
                    echo "❌ Recording discarded."
                    echo "$(date '+%H:%M:%S') - $filename - $korean_text - Discarded" >> "$SESSION_LOG"
                    rm -f "$temp_file"
                    break
                    ;;
                retry|r|R)
                    echo "🔄 Recording again..."
                    rm -f "$temp_file"
                    continue
                    ;;
                *)
                    echo "Invalid choice. Please enter y/n/retry"
                    continue
                    ;;
            esac
        else
            echo "❌ Recording failed. Please try again."
            continue
        fi
    done
    
    # Optional break between recordings
    if [ "$recorded_count" -lt "$phrase_count" ] && [ $((recorded_count % 5)) -eq 0 ]; then
        echo ""
        echo "🍵 Break time! You've recorded $recorded_count phrases."
        read -p "Take a 2-minute break? (y/n): " break_choice
        if [ "$break_choice" = "y" ]; then
            echo "⏰ Taking a 2-minute break..."
            echo "Relax your voice, drink some water!"
            sleep 120
            echo "✅ Break finished! Ready to continue."
        fi
    fi
    
done < "$METADATA_FILE"

# Session summary
session_end_time=$(date +%s)
session_duration=$((session_end_time - session_start_time))
session_minutes=$((session_duration / 60))

echo ""
echo "📊 Recording Session Complete!"
echo "=============================="
echo "Session duration: ${session_minutes} minutes"
echo "Phrases recorded: $recorded_count"

# Count actual files created
actual_files=$(ls -1 "$WAVS_DIR"/*.wav 2>/dev/null | wc -l)
echo "Total audio files: $actual_files/50"

# Calculate total audio duration
if [ "$actual_files" -gt 0 ]; then
    total_duration=0
    for wav_file in "$WAVS_DIR"/*.wav; do
        if [ -f "$wav_file" ]; then
            duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$wav_file" 2>/dev/null)
            if [ -n "$duration" ]; then
                total_duration=$(echo "$total_duration + $duration" | bc)
            fi
        fi
    done
    
    total_minutes=$(echo "scale=1; $total_duration / 60" | bc)
    echo "Total audio duration: ${total_minutes} minutes"
    
    # Update speaker info
    echo "Updating speaker information..."
    temp_json=$(mktemp)
    jq --arg completed "$actual_files" \
       --arg duration "$total_minutes" \
       --arg session_date "$(date)" \
       '.recording_sessions.completed_phrases = ($completed | tonumber) |
        .recording_sessions.total_duration_minutes = ($duration | tonumber) |
        .recording_sessions.session_dates += [$session_date] |
        .last_updated = $session_date' \
       "$SPEAKER_INFO" > "$temp_json" && mv "$temp_json" "$SPEAKER_INFO"
fi

echo ""
echo "💾 Session log saved: $SESSION_LOG"
echo "📁 Audio files location: $WAVS_DIR"
echo "📋 Speaker info updated: $SPEAKER_INFO"

echo ""
echo "🎯 Next Steps:"
echo "============="
if [ "$actual_files" -eq 50 ]; then
    echo "✅ Complete dataset ready!"
    echo "1. Run quality validation: ./validate_recordings.sh speaker_001_yourname"
    echo "2. Process for training: ./process_speaker_dataset.sh speaker_001_yourname"
    echo "3. Start model training!"
else
    echo "📝 Partial dataset ($actual_files/50 files)"
    echo "1. Continue recording: ./record_personal_voice.sh"
    echo "2. Or proceed with partial dataset for testing"
fi

echo ""
echo "🎉 Great job on your Korean voice recording session!"
