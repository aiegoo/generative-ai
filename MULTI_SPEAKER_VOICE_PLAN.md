# Multi-Speaker Korean Voice Dataset Plan

## 🎯 Project Overview
**Goal**: Create custom Korean voice models using personal recordings from multiple speakers  
**Target**: High-quality personalized Korean TTS for your team  
**Approach**: Structured data collection with consistent quality standards  

---

## 👥 Multi-Speaker Dataset Structure

```
datasets/
├── speaker_001_yourname/           # Your voice
│   ├── wavs/                       # 0001.wav, 0002.wav, ...
│   ├── metadata.csv               # Text transcripts
│   ├── speaker_info.json          # Speaker metadata
│   └── recording_sessions/        # Session logs
├── speaker_002_colleague1/         # Colleague 1
│   ├── wavs/
│   ├── metadata.csv
│   ├── speaker_info.json
│   └── recording_sessions/
├── speaker_003_colleague2/         # Colleague 2
│   └── ...
└── multi_speaker/                  # Combined dataset
    ├── all_speakers_metadata.csv
    ├── speaker_mapping.json
    └── training_splits/
```

---

## 📋 Recording Standards & Guidelines

### Audio Quality Requirements
- **Format**: 16-bit PCM WAV, 22050 Hz, Mono
- **Duration**: 5-10 seconds per clip (ideal: 6-8 seconds)
- **Environment**: Quiet room, minimal background noise
- **Equipment**: Consistent microphone for each speaker
- **Distance**: Same mic distance throughout recording session

### Recording Environment Setup
```bash
# Test recording setup
arecord -D default -f S16_LE -r 22050 -c 1 -d 5 test_recording.wav
aplay test_recording.wav

# Check audio levels (should be clear, not clipping)
ffmpeg -i test_recording.wav -af "volumedetect" -f null -
```

### Session Standards
- **Session Length**: 10-15 phrases per session (avoid vocal fatigue)
- **Breaks**: 2-3 minute breaks between sessions
- **Consistency**: Same time of day, same vocal energy
- **Quality Check**: Listen to each recording before continuing

---

## 🎤 Recording Workflow

### Phase 1: Your Voice (Speaker 001)
1. **Setup Recording Environment**
2. **Record 50 Korean Phrases** (from metadata.csv)
3. **Quality Validation**
4. **Initial Model Training Test**

### Phase 2: Colleague Voices (Speakers 002+)
1. **Distribute Recording Kit** (guidelines + scripts)
2. **Remote Recording Coordination**
3. **Quality Control & Processing**
4. **Multi-Speaker Model Training**

### Phase 3: Advanced Models
1. **Voice Conversion Between Speakers**
2. **Accent/Style Variations**
3. **Professional Voice Cloning**

---

## 🛠️ Recording Tools & Scripts

### Personal Recording Setup
```bash
# Interactive recording script for your voice
./record_personal_voice.sh speaker_001_yourname

# Batch quality checking
./validate_recordings.sh speaker_001_yourname

# Audio processing pipeline
./process_speaker_dataset.sh speaker_001_yourname
```

### Remote Colleague Recording
```bash
# Generate recording package for colleagues
./create_recording_package.sh speaker_002_colleague1

# Process received recordings
./process_remote_recordings.sh speaker_002_colleague1 /path/to/received/files
```

---

## 📊 Quality Metrics & Validation

### Audio Quality Checks
- **Signal-to-Noise Ratio**: >20dB
- **Peak Levels**: -6dB to -3dB (no clipping)
- **Frequency Response**: Full spectrum 80Hz-8kHz
- **Consistency**: <3dB variation between clips

### Voice Quality Metrics
- **Pronunciation Clarity**: Native Korean speaker validation
- **Emotional Consistency**: Neutral, clear delivery
- **Pace Consistency**: 2-3 words per second
- **Volume Consistency**: Even levels throughout session

### Dataset Completeness
- **Per Speaker**: Minimum 50 phrases (30 minutes)
- **High Quality Target**: 100-200 phrases (1-3 hours)
- **Professional Target**: 500+ phrases (8+ hours)

---

## 🎯 Training Strategy

### Individual Speaker Models
```python
# Train personal voice model
python train_korean_voice.py \
    --dataset datasets/speaker_001_yourname \
    --model_name korean_voice_yourname \
    --epochs 1000 \
    --batch_size 32
```

### Multi-Speaker Model
```python
# Train multi-speaker model
python train_multi_speaker_korean.py \
    --datasets datasets/speaker_*/metadata.csv \
    --model_name korean_voice_team \
    --speaker_embedding_dim 256
```

### Voice Conversion
```python
# Convert between team member voices
python convert_voice.py \
    --source_speaker speaker_001_yourname \
    --target_speaker speaker_002_colleague1 \
    --input_text "안녕하세요"
```

---

## 📱 Distribution & Usage

### Integration Options
1. **Enhanced TTS Service**: Replace gTTS with custom models
2. **Voice Selection Interface**: Choose team member voices
3. **Real-time Conversion**: Live voice swapping during calls
4. **Mobile App**: Personal Korean tutor with familiar voices

### API Integration
```python
# Use custom voice in TTS service
POST /api/v1/tts/custom
{
    "text": "안녕하세요",
    "speaker": "speaker_001_yourname",
    "style": "neutral"
}
```

---

## 🚀 Implementation Timeline

### Week 1: Your Voice Dataset
- ✅ Setup recording environment
- ✅ Record all 50 phrases
- ✅ Quality validation & processing
- ✅ Initial model training test

### Week 2-3: Colleague Onboarding
- 📦 Create recording packages for colleagues
- 📋 Distribute guidelines and tools
- 🎤 Coordinate remote recording sessions
- 🔍 Quality control incoming recordings

### Week 4: Multi-Speaker Training
- 🤖 Train individual voice models
- 🎭 Train multi-speaker model
- 🧪 Voice conversion experiments
- 📊 Performance evaluation

### Week 5+: Production Integration
- 🔗 Integrate into TTS service
- 🎨 Create voice selection interface
- 📱 Mobile app integration
- 🎯 Advanced features (style control, etc.)

---

## 💡 Advanced Features Roadmap

### Voice Personalization
- **Accent Control**: Regional Korean variations
- **Emotion Control**: Happy, formal, casual tones
- **Speed Control**: Slow/fast speech for learning
- **Clarity Enhancement**: Extra clear pronunciation for learners

### Team Collaboration Features
- **Voice Meetings**: Use each other's voices in virtual meetings
- **Language Practice**: Practice with familiar team voices
- **Pronunciation Coaching**: Compare your pronunciation to team members
- **Cultural Context**: Different formality levels from different speakers

### Technical Enhancements
- **Real-time Processing**: Live voice conversion
- **Mobile Optimization**: Efficient models for mobile devices
- **Offline Capability**: Full offline voice synthesis
- **API Scaling**: Support multiple concurrent users

---

**Next Step**: Let's start with setting up your personal recording environment and creating the first speaker dataset!
