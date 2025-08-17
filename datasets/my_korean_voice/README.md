# Korean Voice Dataset Creation

## 🎤 Custom Korean Voice Training for Offline TTS

**Branch**: `korean-voice-dataset`  
**Goal**: Create personalized Korean voice model using Piper TTS  
**Dataset**: 50 Korean phrases for basic voice training  

---

## 📁 Dataset Structure

```
datasets/
└── my_korean_voice/
    ├── wavs/              # Audio files: 0001.wav, 0002.wav, ...
    └── metadata.csv       # Transcript mapping
```

## 🎯 Recording Specifications

### Audio Format Requirements
- **Format**: 16-bit PCM WAV
- **Sample Rate**: 22050 Hz (Piper default)
- **Duration**: 5-10 seconds per clip
- **Environment**: Quiet room, consistent microphone distance
- **Target**: 30 minutes minimum (50 clips ≈ 6-8 minutes each)

### Recording Guidelines
1. **Consistent Environment**: Same room, same microphone position
2. **Clear Pronunciation**: Natural Korean pronunciation
3. **Consistent Volume**: Avoid clipping, maintain even levels
4. **Minimal Noise**: Record in quiet environment
5. **Natural Pace**: Normal speaking speed, not too fast or slow

---

## 📝 Korean Phrases for Recording

**50 Essential Korean Phrases** (5-10 seconds each):

```
0001.wav|안녕하세요.
0002.wav|오늘 날씨가 참 좋습니다.
0003.wav|저는 한국어를 배우고 있습니다.
... (50 total phrases)
```

### Phrase Categories:
- **Greetings** (1, 11, 12, 14, 15): Basic social interactions
- **Daily Activities** (2, 5, 16, 17, 25): Common daily routines  
- **Learning** (3, 9, 10, 49, 50): Educational context
- **Food & Drink** (4, 18, 27-30, 31): Food-related vocabulary
- **Time & Date** (19, 20, 21, 22): Temporal expressions
- **Directions** (36, 37, 38): Navigation vocabulary
- **Weather** (42, 43, 44, 45, 46): Weather descriptions
- **Locations** (8, 39, 40): Place-related phrases

---

## 🛠️ Recording Methods

### Method 1: Using Existing TTS Interface
**URL**: `http://localhost:8206/voice`

**Process**:
1. Open Korean voice interface
2. Enter each phrase from metadata.csv
3. Record audio output from TTS synthesis
4. Convert and rename files to match dataset format

**Advantages**: 
- Quick generation of all 50 phrases
- Consistent voice quality
- No manual recording needed

### Method 2: Manual Recording
**Process**:
1. Set up microphone and recording software
2. Record each phrase manually
3. Save as 16-bit PCM WAV, 22050 Hz
4. Name files sequentially (0001.wav, 0002.wav, ...)

**Advantages**:
- Natural human voice
- Personalized pronunciation
- Better for custom voice cloning

---

## 🔧 Audio Processing Tools

### Format Conversion Script
```bash
# Convert audio to Piper format
ffmpeg -i input.wav -ar 22050 -ac 1 -c:a pcm_s16le output.wav
```

### Batch Processing
```bash
# Process all files in directory
for file in *.wav; do
    ffmpeg -i "$file" -ar 22050 -ac 1 -c:a pcm_s16le "processed_$file"
done
```

### Volume Normalization
```bash
# Normalize audio levels
ffmpeg -i input.wav -af "volumedetect" -f null /dev/null
ffmpeg -i input.wav -af "volume=0.8" output.wav
```

---

## 📊 Dataset Quality Metrics

### Target Metrics:
- **Total Duration**: 30+ minutes (minimum for basic voice)
- **Average Clip Length**: 6-8 seconds
- **Sample Rate**: 22050 Hz (consistent)
- **Bit Depth**: 16-bit PCM
- **Signal Quality**: Clear, minimal background noise
- **Volume Consistency**: Even levels across all clips

### Quality Checks:
```bash
# Check audio format
file *.wav | head -5

# Check duration
for f in *.wav; do echo "$f: $(ffprobe -v quiet -show_entries format=duration -of csv=p=0 "$f")s"; done

# Check sample rate
for f in *.wav; do echo "$f: $(ffprobe -v quiet -show_entries stream=sample_rate -of csv=p=0 "$f")Hz"; done
```

---

## 🚀 Training Process (Future)

### Step 1: Dataset Validation
- Verify all 50 audio files are present
- Check metadata.csv format and encoding (UTF-8)
- Validate audio specifications (22050Hz, 16-bit PCM)

### Step 2: Piper Training Setup
```bash
# Install Piper training tools
pip install piper-tts[train]

# Prepare dataset
python -m piper_train.preprocess \
    --dataset-dir datasets/my_korean_voice \
    --output-dir preprocessed/my_korean_voice
```

### Step 3: Model Training
```bash
# Train Korean voice model
python -m piper_train.train \
    --dataset-dir preprocessed/my_korean_voice \
    --output-dir models/my_korean_voice \
    --config config/korean_voice.json
```

### Step 4: Voice Testing
```bash
# Test generated voice
echo "안녕하세요" | piper \
    --model models/my_korean_voice/model.onnx \
    --output-file test_output.wav
```

---

## 📋 Current Status

- ✅ **Branch Created**: `korean-voice-dataset`
- ✅ **Directory Structure**: Created in TextyMcSpeechy repo
- ✅ **Metadata File**: 50 Korean phrases prepared
- ✅ **Recording Template**: Ready for audio collection
- 🔄 **Next Step**: Record/collect audio files
- ⏳ **Future**: Piper model training and testing

---

## 💡 Recording Tips

### For Best Results:
1. **Warm Up**: Read through all phrases first
2. **Consistent Setup**: Same mic position for all recordings
3. **Take Breaks**: Avoid vocal fatigue
4. **Multiple Takes**: Record 2-3 versions, keep the best
5. **Quality Check**: Listen to each recording before moving on

### Common Issues to Avoid:
- Inconsistent volume levels
- Background noise (air conditioning, traffic)
- Mouth sounds (clicks, pops)
- Rush pronunciation
- Varying distance from microphone

**Target**: High-quality Korean voice dataset ready for Piper TTS training!
