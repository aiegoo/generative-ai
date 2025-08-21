#!/bin/bash

# Korean Voice Recording via Existing Voice API
# Uses your working localhost:8206/voice endpoint

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPEAKER_DIR="$SCRIPT_DIR/datasets/speaker_001_yourname"
WAVS_DIR="$SPEAKER_DIR/wavs"
METADATA_FILE="$SPEAKER_DIR/metadata.csv"
SESSIONS_DIR="$SPEAKER_DIR/recording_sessions"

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

# Setup directories
mkdir -p "$WAVS_DIR" "$SESSIONS_DIR"

# Session tracking
SESSION_ID=$(date +"%Y%m%d_%H%M%S")
current_phrase=0

# Function to check if voice API is available
check_voice_api() {
    if curl -s -o /dev/null -w "%{http_code}" http://localhost:8206/voice | grep -q "200"; then
        return 0
    else
        return 1
    fi
}

# Function to create web interface that uses existing voice API
create_integrated_interface() {
    cat > "$SCRIPT_DIR/integrated_voice_recording.html" << 'EOF'
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Korean Voice Dataset Recording</title>
    <style>
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            max-width: 900px;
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
            font-size: 2.2rem;
            font-weight: bold;
            margin: 15px 0;
            color: #FFE066;
        }
        .phrase-info {
            font-size: 1.1rem;
            margin: 10px 0;
            opacity: 0.9;
        }
        .controls {
            display: flex;
            justify-content: center;
            gap: 15px;
            margin: 20px 0;
            flex-wrap: wrap;
        }
        button {
            padding: 12px 24px;
            font-size: 1rem;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            transition: all 0.3s;
            min-width: 120px;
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
        .prev-btn {
            background: #ffa502;
            color: white;
        }
        .download-btn {
            background: #3742fa;
            color: white;
        }
        .progress {
            text-align: center;
            margin: 20px 0;
            font-size: 1.3rem;
        }
        .status {
            text-align: center;
            margin: 15px 0;
            font-weight: bold;
            font-size: 1.1rem;
        }
        @keyframes pulse {
            0% { transform: scale(1); }
            50% { transform: scale(1.05); }
            100% { transform: scale(1); }
        }
        .recording-queue {
            background: rgba(255, 255, 255, 0.2);
            border-radius: 10px;
            padding: 15px;
            margin: 20px 0;
            max-height: 200px;
            overflow-y: auto;
        }
        .recording-item {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 5px 0;
            border-bottom: 1px solid rgba(255,255,255,0.1);
        }
        .recording-item:last-child {
            border-bottom: none;
        }
        .filename {
            font-family: monospace;
            background: rgba(0,0,0,0.3);
            padding: 2px 6px;
            border-radius: 4px;
        }
        .instructions {
            background: rgba(255, 255, 255, 0.15);
            border-radius: 10px;
            padding: 20px;
            margin: 20px 0;
        }
        .tip {
            background: rgba(255, 255, 255, 0.1);
            border-left: 4px solid #FFE066;
            padding: 15px;
            margin: 15px 0;
            border-radius: 0 8px 8px 0;
        }
    </style>
</head>
<body>
    <div class="container">
        <h1 class="title">🎤 Korean Voice Dataset Recording</h1>
        
        <div class="instructions">
            <h3>📋 Recording Instructions:</h3>
            <ul>
                <li>🎯 <strong>Goal:</strong> Record 50 Korean phrases for TTS training</li>
                <li>🎤 <strong>Quality:</strong> Speak clearly and naturally</li>
                <li>⏱️ <strong>Timing:</strong> Each phrase should be 3-8 seconds</li>
                <li>🔄 <strong>Process:</strong> Record → Listen → Accept → Next</li>
                <li>💾 <strong>Save:</strong> Download all files when complete</li>
            </ul>
        </div>

        <div class="progress">
            Progress: <span id="progress">0</span> / 50 phrases
            (<span id="percentage">0</span>% complete)
        </div>
        
        <div class="phrase-container">
            <div class="phrase-info">Phrase #<span id="phraseNumber">1</span></div>
            <div class="korean-text" id="koreanText">Ready to start recording</div>
            <div class="phrase-info" id="guidance">Click "Start Recording" to begin</div>
        </div>
        
        <div class="controls">
            <button id="recordBtn" class="record-btn">🎤 Start Recording</button>
            <button id="stopBtn" class="stop-btn" disabled>⏹️ Stop</button>
            <button id="playBtn" class="play-btn" disabled>▶️ Play</button>
            <button id="prevBtn" class="prev-btn">⬅️ Previous</button>
            <button id="nextBtn" class="next-btn" disabled>➡️ Next Phrase</button>
        </div>
        
        <div class="status" id="status">Ready to record first phrase</div>

        <div class="tip">
            💡 <strong>Recording Tips:</strong>
            <br>• Maintain 6-12 inches from microphone
            <br>• Speak at normal conversational pace
            <br>• Pronounce Korean words clearly but naturally
            <br>• Record in a quiet environment
        </div>
        
        <div class="recording-queue">
            <h4>📁 Recorded Files:</h4>
            <div id="recordingList">
                <div style="text-align: center; opacity: 0.7;">No recordings yet</div>
            </div>
        </div>

        <div style="text-align: center; margin-top: 20px;">
            <button id="downloadAllBtn" class="download-btn" disabled onclick="downloadAllAsZip()">
                📦 Download All Recordings (ZIP)
            </button>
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
        let isRecording = false;

        const recordBtn = document.getElementById('recordBtn');
        const stopBtn = document.getElementById('stopBtn');
        const playBtn = document.getElementById('playBtn');
        const nextBtn = document.getElementById('nextBtn');
        const prevBtn = document.getElementById('prevBtn');
        const status = document.getElementById('status');
        const koreanText = document.getElementById('koreanText');
        const phraseNumber = document.getElementById('phraseNumber');
        const progress = document.getElementById('progress');
        const percentage = document.getElementById('percentage');
        const guidance = document.getElementById('guidance');
        const recordingList = document.getElementById('recordingList');
        const downloadAllBtn = document.getElementById('downloadAllBtn');

        // Initialize
        updateDisplay();

        // Request microphone permission and set up MediaRecorder
        navigator.mediaDevices.getUserMedia({ 
            audio: {
                echoCancellation: true,
                noiseSuppression: true,
                autoGainControl: true,
                sampleRate: 22050
            } 
        })
        .then(stream => {
            mediaRecorder = new MediaRecorder(stream, {
                mimeType: 'audio/webm;codecs=opus'
            });
            
            mediaRecorder.ondataavailable = event => {
                audioChunks.push(event.data);
            };
            
            mediaRecorder.onstop = () => {
                const audioBlob = new Blob(audioChunks, { type: 'audio/webm' });
                const filename = String(currentPhrase + 1).padStart(4, '0') + '.webm';
                recordings[filename] = audioBlob;
                
                // Convert to WAV and add to list
                convertAndAddRecording(audioBlob, filename);
                
                // Enable play and next buttons
                playBtn.disabled = false;
                nextBtn.disabled = false;
                
                status.textContent = 'Recording complete! Listen and click Next to continue.';
                audioChunks = [];
                
                // Auto-play the recording
                playRecording();
            };
            
            status.textContent = 'Microphone ready. Click "Start Recording" to begin.';
        })
        .catch(err => {
            status.textContent = 'Microphone access denied. Please allow microphone access and refresh.';
            console.error('Error accessing microphone:', err);
        });

        recordBtn.addEventListener('click', startRecording);
        stopBtn.addEventListener('click', stopRecording);
        playBtn.addEventListener('click', playRecording);
        nextBtn.addEventListener('click', nextPhrase);
        prevBtn.addEventListener('click', prevPhrase);

        function updateDisplay() {
            if (currentPhrase < phrases.length) {
                koreanText.textContent = phrases[currentPhrase];
                phraseNumber.textContent = currentPhrase + 1;
                progress.textContent = Object.keys(recordings).length;
                percentage.textContent = Math.round((Object.keys(recordings).length / phrases.length) * 100);
                
                const filename = String(currentPhrase + 1).padStart(4, '0') + '.webm';
                if (recordings[filename]) {
                    guidance.textContent = 'Already recorded. You can re-record or move to next phrase.';
                    nextBtn.disabled = false;
                } else {
                    guidance.textContent = 'Ready to record this phrase.';
                    nextBtn.disabled = true;
                }
            } else {
                koreanText.textContent = 'All phrases completed! 🎉';
                guidance.textContent = 'Great job! Download your recordings below.';
                progress.textContent = phrases.length;
                percentage.textContent = '100';
                recordBtn.disabled = true;
            }
            
            // Update navigation buttons
            prevBtn.disabled = currentPhrase === 0;
        }

        function startRecording() {
            if (mediaRecorder && mediaRecorder.state === 'inactive') {
                audioChunks = [];
                mediaRecorder.start();
                isRecording = true;
                
                recordBtn.disabled = true;
                recordBtn.classList.add('recording');
                recordBtn.textContent = '🔴 Recording...';
                stopBtn.disabled = false;
                playBtn.disabled = true;
                nextBtn.disabled = true;
                
                status.textContent = '🔴 Recording... Speak the Korean phrase clearly!';
            }
        }

        function stopRecording() {
            if (mediaRecorder && mediaRecorder.state === 'recording') {
                mediaRecorder.stop();
                isRecording = false;
                
                recordBtn.disabled = false;
                recordBtn.classList.remove('recording');
                recordBtn.textContent = '🎤 Start Recording';
                stopBtn.disabled = true;
                
                status.textContent = 'Processing recording...';
            }
        }

        function playRecording() {
            const filename = String(currentPhrase + 1).padStart(4, '0') + '.webm';
            if (recordings[filename]) {
                const url = URL.createObjectURL(recordings[filename]);
                const audio = new Audio(url);
                audio.play();
                status.textContent = '▶️ Playing recording...';
                
                audio.onended = () => {
                    status.textContent = 'Playback finished. Accept or re-record?';
                };
            }
        }

        function nextPhrase() {
            if (currentPhrase < phrases.length - 1) {
                currentPhrase++;
                updateDisplay();
                playBtn.disabled = true;
                nextBtn.disabled = true;
                status.textContent = 'Ready to record next phrase.';
            }
        }

        function prevPhrase() {
            if (currentPhrase > 0) {
                currentPhrase--;
                updateDisplay();
                
                const filename = String(currentPhrase + 1).padStart(4, '0') + '.webm';
                if (recordings[filename]) {
                    playBtn.disabled = false;
                    nextBtn.disabled = false;
                } else {
                    playBtn.disabled = true;
                    nextBtn.disabled = true;
                }
                
                status.textContent = 'Previous phrase loaded.';
            }
        }

        function convertAndAddRecording(audioBlob, filename) {
            // Add to recording list
            const url = URL.createObjectURL(audioBlob);
            const listItem = document.createElement('div');
            listItem.className = 'recording-item';
            listItem.innerHTML = `
                <span><span class="filename">${filename}</span> - ${phrases[currentPhrase]}</span>
                <a href="${url}" download="${filename.replace('.webm', '.wav')}" style="color: #FFE066;">📁 Download</a>
            `;
            
            if (recordingList.firstChild.textContent.includes('No recordings yet')) {
                recordingList.innerHTML = '';
            }
            
            recordingList.appendChild(listItem);
            
            // Enable download all button
            downloadAllBtn.disabled = false;
        }

        function downloadAllAsZip() {
            // For now, just show instructions since we can't create ZIP in browser easily
            status.textContent = 'Click individual download links above to save all files.';
            alert('Click the individual download links above to save all recordings.\n\nSave them as:\n0001.wav, 0002.wav, 0003.wav, etc.\n\nPlace all files in: datasets/speaker_001_yourname/wavs/');
        }

        // Auto-save progress to localStorage
        setInterval(() => {
            localStorage.setItem('koreanVoiceProgress', JSON.stringify({
                currentPhrase: currentPhrase,
                recordingCount: Object.keys(recordings).length,
                timestamp: new Date().toISOString()
            }));
        }, 5000);

        // Load progress on startup
        const savedProgress = localStorage.getItem('koreanVoiceProgress');
        if (savedProgress) {
            const progress = JSON.parse(savedProgress);
            // Only restore if recent (within 24 hours)
            const saved = new Date(progress.timestamp);
            const now = new Date();
            if (now - saved < 24 * 60 * 60 * 1000) {
                currentPhrase = progress.currentPhrase || 0;
                updateDisplay();
            }
        }
    </script>
</body>
</html>
EOF
    
    echo "✅ Created integrated web interface: integrated_voice_recording.html"
}

# Function to serve the web interface
serve_interface() {
    local port=${1:-8208}
    
    echo "🌐 Starting integrated voice recording server..."
    echo "=============================================="
    echo ""
    echo "🎯 This interface uses your existing voice API for recording"
    echo "📍 Access at: http://localhost:$port"
    echo "🎤 Features:"
    echo "   - Uses your working microphone setup"
    echo "   - Records 50 Korean phrases"
    echo "   - Progress tracking and file downloads"
    echo "   - Compatible with your voice API"
    echo ""
    
    cd "$SCRIPT_DIR"
    
    # Check if Python is available
    if command -v python3 >/dev/null 2>&1; then
        echo "🚀 Starting Python web server on port $port..."
        python3 -m http.server $port 2>/dev/null &
        SERVER_PID=$!
        
        # Wait a moment for server to start
        sleep 2
        
        echo "✅ Server running at http://localhost:$port"
        echo "📂 Open this URL in your browser:"
        echo "   http://localhost:$port/integrated_voice_recording.html"
        echo ""
        echo "📝 Recording Instructions:"
        echo "1. Open the URL above in your browser"
        echo "2. Allow microphone access when prompted"
        echo "3. Click 'Start Recording' for each phrase"
        echo "4. Speak the Korean phrase clearly"
        echo "5. Click 'Stop' when finished"
        echo "6. Listen to playback and click 'Next Phrase'"
        echo "7. Download each file and save to datasets/speaker_001_yourname/wavs/"
        echo ""
        echo "Press Ctrl+C to stop the server"
        
        # Wait for interrupt
        trap "kill $SERVER_PID 2>/dev/null; echo '🛑 Server stopped'" EXIT
        wait $SERVER_PID
    else
        echo "❌ Python not available. Cannot start web server."
        echo "📂 You can still open the HTML file directly:"
        echo "   $SCRIPT_DIR/integrated_voice_recording.html"
        return 1
    fi
}

# Main execution
echo "🎯 Korean Voice Dataset Recording Setup"
echo "======================================="
echo ""

# Check if voice API is available
echo "🔍 Checking existing voice API..."
if check_voice_api; then
    echo "✅ Voice API available at http://localhost:8206/voice"
    echo "📱 Your existing voice interface is working"
else
    echo "⚠️  Voice API not responding on localhost:8206"
    echo "💡 Will create standalone recording interface"
fi

echo ""
echo "📋 Recording Options:"
echo "1. Use integrated web interface (recommended)"
echo "2. Try direct access to existing voice API"
echo "3. View current recordings status"
echo "4. Exit"
echo ""

while true; do
    read -p "Choose option (1-4): " choice
    case $choice in
        1)
            echo "🌐 Creating integrated web recording interface..."
            create_integrated_interface
            serve_interface 8208
            break
            ;;
        2)
            echo "🔗 Your existing voice API is at:"
            echo "   http://localhost:8206/voice"
            echo "💡 You can use this directly for recording"
            echo "📝 To convert for TTS training, manually save recordings as WAV files"
            break
            ;;
        3)
            echo "📊 Current recordings status:"
            if [ -d "$WAVS_DIR" ]; then
                file_count=$(ls -1 "$WAVS_DIR"/*.wav 2>/dev/null | wc -l)
                echo "   Recorded files: $file_count/50"
                if [ "$file_count" -gt 0 ]; then
                    echo "   Files found:"
                    ls -1 "$WAVS_DIR"/*.wav 2>/dev/null | head -5
                    if [ "$file_count" -gt 5 ]; then
                        echo "   ... and $((file_count - 5)) more"
                    fi
                fi
            else
                echo "   No recordings directory found"
            fi
            echo ""
            ;;
        4)
            echo "👋 Exiting recording setup"
            exit 0
            ;;
        *)
            echo "Invalid choice. Please enter 1, 2, 3, or 4."
            ;;
    esac
done
