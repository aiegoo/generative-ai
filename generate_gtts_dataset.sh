#!/bin/bash

# Automated Korean Voice Dataset Generation using gTTS
# Fast track solution to create complete 50-phrase dataset

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SPEAKER_DIR="$SCRIPT_DIR/datasets/speaker_001_yourname"
WAVS_DIR="$SPEAKER_DIR/wavs"
METADATA_FILE="$SPEAKER_DIR/metadata.csv"
TEMP_DIR="/tmp/gtts_korean_$$"

echo "🤖 Automated Korean Voice Dataset Generation"
echo "==========================================="
echo "🎯 Goal: Generate all 50 Korean phrases using gTTS"
echo "📁 Output: $WAVS_DIR"
echo "⚡ Method: Google Text-to-Speech (Korean voice)"
echo ""

# Create directories
mkdir -p "$WAVS_DIR" "$TEMP_DIR"

# Check dependencies
echo "🔍 Checking dependencies..."

# Check if gTTS is installed
if ! python3 -c "import gtts" 2>/dev/null; then
    echo "📦 Installing gTTS (Google Text-to-Speech)..."
    pip install gtts
fi

# Check if ffmpeg is available
if ! command -v ffmpeg >/dev/null 2>&1; then
    echo "❌ ffmpeg not found. Please install: sudo apt install ffmpeg"
    exit 1
fi

echo "✅ All dependencies ready"
echo ""

# Korean phrases (same as in metadata.csv)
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

# Create Python gTTS script
cat > "$TEMP_DIR/generate_gtts.py" << 'EOF'
#!/usr/bin/env python3
import os
import sys
from gtts import gTTS
import tempfile
import subprocess

def generate_korean_audio(text, output_file, temp_dir):
    """Generate Korean audio using gTTS and convert to Piper format"""
    try:
        # Create gTTS object for Korean
        tts = gTTS(text=text, lang='ko', slow=False)
        
        # Save to temporary MP3 file
        temp_mp3 = os.path.join(temp_dir, f"temp_{os.path.basename(output_file)}.mp3")
        tts.save(temp_mp3)
        
        # Convert MP3 to WAV with Piper specifications
        # 22050 Hz, 16-bit, mono
        cmd = [
            'ffmpeg', '-i', temp_mp3,
            '-ar', '22050',  # Sample rate
            '-ac', '1',      # Mono
            '-c:a', 'pcm_s16le',  # 16-bit PCM
            '-y',            # Overwrite
            output_file
        ]
        
        result = subprocess.run(cmd, capture_output=True, text=True)
        
        # Clean up temp file
        if os.path.exists(temp_mp3):
            os.remove(temp_mp3)
        
        if result.returncode == 0:
            return True, None
        else:
            return False, result.stderr
            
    except Exception as e:
        return False, str(e)

if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("Usage: python3 generate_gtts.py <text> <output_file> <temp_dir>")
        sys.exit(1)
    
    text = sys.argv[1]
    output_file = sys.argv[2]
    temp_dir = sys.argv[3]
    
    success, error = generate_korean_audio(text, output_file, temp_dir)
    
    if success:
        print(f"✅ Generated: {os.path.basename(output_file)}")
        sys.exit(0)
    else:
        print(f"❌ Error: {error}")
        sys.exit(1)
EOF

chmod +x "$TEMP_DIR/generate_gtts.py"

echo "🎵 Starting automated Korean phrase generation..."
echo "================================================"
echo ""

generated_count=0
failed_count=0
total_phrases=${#PHRASES[@]}

# Progress tracking
start_time=$(date +%s)

for i in $(seq 0 $((total_phrases - 1))); do
    phrase="${PHRASES[$i]}"
    filename=$(printf "%04d.wav" $((i + 1)))
    output_path="$WAVS_DIR/$filename"
    
    # Skip if file already exists
    if [ -f "$output_path" ]; then
        echo "⏭️  Skipping $filename (already exists)"
        ((generated_count++))
        continue
    fi
    
    # Show progress
    progress=$((((i + 1) * 100) / total_phrases))
    echo "🎤 [$progress%] Generating $filename: \"$phrase\""
    
    # Generate audio using Python script
    if python3 "$TEMP_DIR/generate_gtts.py" "$phrase" "$output_path" "$TEMP_DIR"; then
        ((generated_count++))
        
        # Verify file was created and has reasonable size
        if [ -f "$output_path" ]; then
            file_size=$(stat -c%s "$output_path" 2>/dev/null || echo "0")
            if [ "$file_size" -gt 10000 ]; then  # At least 10KB
                echo "   ✅ Success (${file_size} bytes)"
            else
                echo "   ⚠️  Warning: File seems too small (${file_size} bytes)"
            fi
        fi
    else
        echo "   ❌ Failed to generate $filename"
        ((failed_count++))
    fi
    
    # Small delay to avoid overwhelming the service
    sleep 0.5
done

echo ""
echo "🎉 Generation Complete!"
echo "======================"

# Calculate statistics
end_time=$(date +%s)
duration=$((end_time - start_time))
minutes=$((duration / 60))
seconds=$((duration % 60))

echo "📊 Statistics:"
echo "   Total phrases: $total_phrases"
echo "   Generated: $generated_count"
echo "   Failed: $failed_count"
echo "   Success rate: $((generated_count * 100 / total_phrases))%"
echo "   Duration: ${minutes}m ${seconds}s"

if [ "$generated_count" -gt 0 ]; then
    echo ""
    echo "📁 Audio files saved to: $WAVS_DIR"
    echo "📝 Metadata available in: $METADATA_FILE"
    
    # Calculate total audio duration
    echo ""
    echo "🎵 Audio Analysis:"
    if command -v ffprobe >/dev/null 2>&1; then
        total_duration=0
        for wav_file in "$WAVS_DIR"/*.wav; do
            if [ -f "$wav_file" ]; then
                duration=$(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$wav_file" 2>/dev/null || echo "0")
                total_duration=$(echo "$total_duration + $duration" | bc 2>/dev/null || echo "$total_duration")
            fi
        done
        
        if command -v bc >/dev/null 2>&1 && [ "$total_duration" != "0" ]; then
            total_minutes=$(echo "scale=1; $total_duration / 60" | bc)
            avg_duration=$(echo "scale=1; $total_duration / $generated_count" | bc)
            echo "   Total duration: ${total_minutes} minutes"
            echo "   Average per phrase: ${avg_duration} seconds"
        fi
    fi
    
    echo ""
    echo "✅ Dataset ready for TTS training!"
    echo ""
    echo "🚀 Next steps:"
    echo "1. Validate the dataset: ./validate_recordings.sh $SPEAKER_DIR"
    echo "2. Review audio quality with: ./manage_dataset.sh stats"
    echo "3. Prepare for training: ./manage_dataset.sh prepare"
    echo "4. Later replace with your own voice recordings when ready"
    echo ""
    echo "💡 This gTTS dataset provides:"
    echo "   - Immediate offline Korean TTS capability"
    echo "   - Consistent pronunciation and quality"
    echo "   - Complete 50-phrase coverage"
    echo "   - Proper format for Piper training"
    echo ""
    echo "🎯 When you're ready to record your own voice:"
    echo "   ./voice_api_recording.sh (web interface)"
    echo "   or"
    echo "   ./record_personal_voice.sh (when you have a quiet place)"
    
else
    echo ""
    echo "❌ No files were generated successfully."
    echo "🔍 Check your internet connection and try again."
    echo "💡 gTTS requires internet access to generate speech."
fi

# Cleanup
rm -rf "$TEMP_DIR"

echo ""
echo "🎤 Korean voice dataset generation complete!"
