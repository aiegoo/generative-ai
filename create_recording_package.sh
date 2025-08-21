#!/bin/bash

# Create Recording Package for Colleagues
# Generates a complete recording kit for remote speakers

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ $# -eq 0 ]; then
    echo "Usage: $0 <speaker_id> [speaker_name]"
    echo "Example: $0 speaker_002_alice \"Alice Kim\""
    exit 1
fi

SPEAKER_ID="$1"
SPEAKER_NAME="${2:-Colleague}"
PACKAGE_DIR="$SCRIPT_DIR/recording_packages/$SPEAKER_ID"

echo "📦 Creating Recording Package for Colleague"
echo "==========================================="
echo "Speaker ID: $SPEAKER_ID"
echo "Speaker Name: $SPEAKER_NAME"
echo "Package Directory: $PACKAGE_DIR"
echo ""

# Create package directory structure
mkdir -p "$PACKAGE_DIR"/{wavs,tools,docs}

# Create speaker-specific metadata
cat > "$PACKAGE_DIR/metadata.csv" << 'EOF'
0001.wav|안녕하세요.
0002.wav|오늘 날씨가 참 좋습니다.
0003.wav|저는 한국어를 배우고 있습니다.
0004.wav|커피 한 잔 주세요.
0005.wav|학교에 갑니다.
0006.wav|내일은 쉬는 날입니다.
0007.wav|시간이 있으면 영화 보러 갈까요?
0008.wav|서울은 아주 큰 도시입니다.
0009.wav|저는 학생입니다.
0010.wav|이 책은 재미있습니다.
0011.wav|감사합니다.
0012.wav|죄송합니다.
0013.wav|괜찮아요.
0014.wav|제 이름은 민수입니다.
0015.wav|만나서 반갑습니다.
0016.wav|버스를 타고 회사에 갑니다.
0017.wav|지하철이 편리합니다.
0018.wav|물 한 병 주세요.
0019.wav|오늘은 화요일입니다.
0020.wav|내 생일은 5월 3일입니다.
0021.wav|지금 몇 시입니까?
0022.wav|오전 열 시입니다.
0023.wav|저는 음악을 좋아합니다.
0024.wav|운동을 자주 합니다.
0025.wav|오늘 저녁에 친구를 만납니다.
0026.wav|저는 집에서 쉬고 싶습니다.
0027.wav|한국 음식은 맛있습니다.
0028.wav|김치찌개를 좋아합니다.
0029.wav|불고기도 맛있습니다.
0030.wav|라면은 간단합니다.
0031.wav|사과 세 개 주세요.
0032.wav|책상 위에 컴퓨터가 있습니다.
0033.wav|휴대폰이 어디에 있습니까?
0034.wav|문을 닫아 주세요.
0035.wav|창문을 열어 주세요.
0036.wav|왼쪽으로 가세요.
0037.wav|오른쪽으로 가세요.
0038.wav|곧장 가면 됩니다.
0039.wav|여기는 도서관입니다.
0040.wav|조용히 해 주세요.
0041.wav|사진을 찍어도 됩니까?
0042.wav|지금 비가 옵니다.
0043.wav|눈이 내리고 있습니다.
0044.wav|바람이 많이 붑니다.
0045.wav|오늘은 덥습니다.
0046.wav|겨울에는 춥습니다.
0047.wav|여름 방학이 기다려집니다.
0048.wav|학교에서 친구들과 놀았습니다.
0049.wav|시험이 어렵습니다.
0050.wav|저는 매일 한국어를 연습합니다.
EOF

# Create speaker info template
cat > "$PACKAGE_DIR/speaker_info.json" << EOF
{
    "speaker_id": "$SPEAKER_ID",
    "speaker_name": "$SPEAKER_NAME",
    "language": "Korean (한국어)",
    "gender": "please_specify",
    "age_range": "please_specify",
    "accent": "Seoul Standard / Regional (please specify)",
    "recording_environment": {
        "microphone": "please_specify_microphone_model",
        "room_type": "bedroom/office/studio",
        "noise_level": "quiet/moderate/noisy",
        "recording_software": "Audacity/OBS/other"
    },
    "recording_sessions": {
        "target_phrases": 50,
        "completed_phrases": 0,
        "total_duration_minutes": 0,
        "session_dates": [],
        "notes": "Add any recording notes here"
    },
    "voice_characteristics": {
        "speaking_pace": "normal/slow/fast",
        "vocal_energy": "calm/energetic/moderate",
        "formality_level": "casual/formal/mixed",
        "pronunciation_style": "clear/natural/emphasized"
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
    "version": "1.0"
}
EOF

# Create comprehensive recording guide
cat > "$PACKAGE_DIR/docs/RECORDING_GUIDE.md" << 'EOF'
# Korean Voice Recording Guide

## 🎯 Welcome to the Korean Voice Dataset Project!

Thank you for participating in our custom Korean voice model creation. This guide will help you record high-quality audio for training a personalized Korean TTS system.

---

## 🎤 Recording Setup

### Required Equipment
- **Computer/Laptop** with microphone input
- **Microphone**: Built-in laptop mic OK, external USB mic preferred
- **Quiet Environment**: Bedroom, office, or any quiet room
- **Recording Software**: Audacity (free) or any audio recorder

### Software Installation
**Audacity (Recommended - Free)**:
- Windows: Download from https://www.audacityteam.org/
- Mac: Download from App Store or audacityteam.org
- Linux: `sudo apt install audacity`

---

## ⚙️ Recording Settings

### Audio Format (IMPORTANT!)
- **Sample Rate**: 22050 Hz
- **Bit Depth**: 16-bit
- **Channels**: Mono (single channel)
- **Format**: WAV

### Audacity Settings
1. Go to **Edit → Preferences → Quality**
2. Set **Default Sample Rate**: 22050 Hz
3. Set **Default Sample Format**: 16-bit
4. Go to **Edit → Preferences → Recording**
5. Set **Channels**: 1 (Mono)

---

## 🎯 Recording Process

### Before You Start
1. **Find a quiet room** - minimal background noise
2. **Position microphone** 6-12 inches from your mouth
3. **Test recording** - record "테스트" and listen back
4. **Check levels** - speak normally, avoid clipping (red bars)

### Recording Steps
1. **Read the phrase** silently first
2. **Click Record** in Audacity
3. **Speak clearly** and naturally in Korean
4. **Stop recording** after the phrase
5. **Listen back** to check quality
6. **Export as WAV** with filename from metadata.csv

### File Naming
- Save each recording with the exact filename from metadata.csv
- Example: `0001.wav`, `0002.wav`, etc.
- Place all files in the `wavs/` folder

---

## 📝 Korean Phrases to Record

Record all 50 phrases from `metadata.csv`:

```
0001.wav → "안녕하세요."
0002.wav → "오늘 날씨가 참 좋습니다."
0003.wav → "저는 한국어를 배우고 있습니다."
... (continue with all 50)
```

### Pronunciation Tips
- **Speak naturally** - don't over-enunciate
- **Normal pace** - not too fast or slow
- **Clear pronunciation** - but maintain natural flow
- **Consistent volume** - same distance from microphone

---

## ⏱️ Recording Sessions

### Recommended Schedule
- **Session 1**: Record phrases 1-15 (about 20 minutes)
- **Session 2**: Record phrases 16-30 (about 20 minutes)
- **Session 3**: Record phrases 31-45 (about 20 minutes)
- **Session 4**: Record phrases 46-50 (about 10 minutes)

### Session Tips
- **Take breaks** between sessions to avoid vocal fatigue
- **Same environment** for all sessions
- **Same time of day** if possible (voice consistency)
- **Hydrate** - drink water, avoid caffeine/dairy before recording

---

## ✅ Quality Checklist

Before submitting, check each recording:
- [ ] Correct filename (matches metadata.csv)
- [ ] 22050 Hz, 16-bit, mono WAV format
- [ ] 5-10 seconds duration
- [ ] Clear pronunciation
- [ ] Minimal background noise
- [ ] Consistent volume level
- [ ] No clipping or distortion

---

## 📦 Submission

### What to Send Back
1. **All 50 WAV files** in the `wavs/` folder
2. **Updated speaker_info.json** with your details
3. **Any recording notes** or issues encountered

### How to Send
- **Zip the entire folder** and email
- **Cloud storage** (Google Drive, Dropbox) with shared link
- **USB drive** if meeting in person

---

## 🆘 Troubleshooting

### Common Issues

**"My recordings sound muffled"**
- Check microphone is not blocked
- Increase input volume in system settings
- Move closer to microphone (6-8 inches)

**"Background noise in recordings"**
- Find quieter room
- Turn off air conditioning/fans
- Record late at night or early morning
- Use noise reduction in Audacity

**"Volume too low/high"**
- Adjust input levels in system settings
- Maintain consistent distance from microphone
- Use Audacity's amplify effect if needed

**"Clipping/distortion"**
- Reduce input volume
- Move slightly further from microphone
- Speak at normal volume (don't shout)

### Audio Format Issues
If your files aren't in the right format:
1. Open in Audacity
2. Go to **Tracks → Resample** → 22050 Hz
3. Go to **Tracks → Mix → Mix and Render** (for mono)
4. **File → Export → Export as WAV**
5. Choose 16-bit PCM

---

## 🎯 Why This Matters

Your recordings will be used to:
- **Create a custom Korean TTS voice** that sounds like you
- **Improve Korean language learning** tools
- **Enable voice conversion** between team members
- **Build personalized language practice** applications

**Quality recordings = Better voice models!**

---

## 📞 Support

If you have questions or issues:
- **Email**: [your-email@domain.com]
- **Chat**: [preferred contact method]
- **Phone**: [if applicable]

**Estimated time**: 1-2 hours total (spread across multiple sessions)
**Deadline**: [set appropriate deadline]

Thank you for contributing to our Korean voice dataset! 🎉
EOF

# Create simple validation script for colleagues
cat > "$PACKAGE_DIR/tools/validate_my_recordings.sh" << 'EOF'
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
EOF

chmod +x "$PACKAGE_DIR/tools/validate_my_recordings.sh"

# Create batch processing script for Windows users
cat > "$PACKAGE_DIR/tools/convert_to_correct_format.bat" << 'EOF'
@echo off
echo Converting audio files to correct format...
echo.

if not exist "ffmpeg.exe" (
    echo Error: ffmpeg.exe not found in this directory
    echo Please download ffmpeg and place ffmpeg.exe in the tools folder
    echo Download from: https://www.gyan.dev/ffmpeg/builds/
    pause
    exit /b 1
)

if not exist "..\wavs\" (
    echo Error: wavs folder not found
    echo Please create a wavs folder and place your recordings there
    pause
    exit /b 1
)

cd ..\wavs

for %%f in (*.wav) do (
    echo Converting %%f...
    ..\tools\ffmpeg.exe -i "%%f" -ar 22050 -ac 1 -c:a pcm_s16le "converted_%%f" -y
)

echo.
echo Conversion complete!
echo Original files kept, converted files have "converted_" prefix
echo You can delete the original files and rename the converted ones
pause
EOF

# Create README for the package
cat > "$PACKAGE_DIR/README.md" << EOF
# Korean Voice Recording Package

**Speaker ID**: $SPEAKER_ID  
**Speaker Name**: $SPEAKER_NAME  
**Created**: $(date)

## 📁 Package Contents

- \`wavs/\` - Place your 50 recorded WAV files here
- \`metadata.csv\` - List of Korean phrases to record
- \`speaker_info.json\` - Your speaker information (please update)
- \`docs/RECORDING_GUIDE.md\` - Complete recording instructions
- \`tools/validate_my_recordings.sh\` - Check your recordings (Linux/Mac)
- \`tools/convert_to_correct_format.bat\` - Format converter (Windows)

## 🚀 Quick Start

1. **Read** \`docs/RECORDING_GUIDE.md\` thoroughly
2. **Set up** your recording environment (quiet room + microphone)
3. **Install** Audacity or similar recording software
4. **Configure** audio settings (22050Hz, 16-bit, mono)
5. **Record** all 50 Korean phrases from \`metadata.csv\`
6. **Save** as WAV files in \`wavs/\` folder with exact filenames
7. **Validate** using \`tools/validate_my_recordings.sh\`
8. **Update** \`speaker_info.json\` with your details
9. **Zip and send** the complete folder back

## ⏱️ Time Estimate

- **Reading guide**: 10 minutes
- **Setup**: 15 minutes  
- **Recording**: 60-90 minutes (multiple sessions recommended)
- **Validation**: 5 minutes
- **Total**: ~2 hours

## 🎯 Goals

- **50 Korean phrases** recorded clearly
- **High audio quality** (no background noise, consistent volume)
- **Correct format** (22050Hz, 16-bit WAV, mono)
- **5-10 seconds** per recording

## 📞 Questions?

Contact the project coordinator if you need help!

**Thank you for contributing to our Korean voice dataset! 🎉**
EOF

echo "✅ Recording package created successfully!"
echo ""
echo "📦 Package location: $PACKAGE_DIR"
echo ""
echo "📁 Package contains:"
echo "   ✅ Korean phrases metadata (50 phrases)"
echo "   ✅ Speaker information template"
echo "   ✅ Complete recording guide"
echo "   ✅ Validation tools"
echo "   ✅ Format conversion utilities"
echo ""
echo "📧 Next steps:"
echo "1. Share the package with $SPEAKER_NAME"
echo "2. Provide support during recording process"
echo "3. Process returned recordings with: ./process_remote_recordings.sh $SPEAKER_ID /path/to/received/files"
echo ""
echo "💡 Tip: Create a zip file for easy sharing:"
echo "cd recording_packages && zip -r ${SPEAKER_ID}_recording_kit.zip $SPEAKER_ID/"
