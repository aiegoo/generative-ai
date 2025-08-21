# Korean Voice Dataset Infrastructure - Complete Guide

🎯 **Project Goal**: Create a comprehensive multi-speaker Korean voice dataset for custom TTS model training

## 📋 Project Overview

This infrastructure enables you to:
1. **Record your own Korean voice** for personalized TTS
2. **Collaborate with colleagues** for multi-speaker datasets
3. **Process and validate** all recordings automatically
4. **Prepare training data** for TTS frameworks like Piper

## 🗂️ Directory Structure

```
TextyMcSpeechy/
├── datasets/                           # Main voice datasets
│   ├── speaker_001_yourname/          # Your personal recordings
│   │   ├── wavs/                      # Audio files (0001.wav, 0002.wav, ...)
│   │   ├── metadata.csv               # Text transcriptions
│   │   ├── speaker_info.json          # Speaker metadata
│   │   └── logs/                      # Recording session logs
│   ├── speaker_002_alice/             # Colleague's recordings
│   └── speaker_003_bob/               # Another colleague's recordings
│
├── recording_packages/                 # Packages for remote recording
│   ├── speaker_002_alice/             # Alice's recording kit
│   │   ├── wavs/                      # Where Alice saves recordings
│   │   ├── metadata.csv               # Korean phrases to record
│   │   ├── speaker_info.json          # Alice's info template
│   │   ├── docs/RECORDING_GUIDE.md    # Complete instructions
│   │   └── tools/                     # Validation scripts
│   └── speaker_003_bob/               # Bob's recording kit
│
├── training_data/                      # Prepared for TTS training
│   ├── audio/                         # Combined audio files
│   └── metadata/                      # Training manifests
│
└── Scripts:
    ├── record_personal_voice.sh        # Your recording interface
    ├── validate_recordings.sh          # Quality validation
    ├── create_recording_package.sh     # Generate colleague packages
    ├── process_remote_recordings.sh    # Process returned recordings
    └── manage_dataset.sh               # Master control script
```

## 🚀 Quick Start Guide

### 1. Record Your Own Voice

```bash
cd /home/hsyyu/repo/TextyMcSpeechy
./record_personal_voice.sh
```

This will:
- Guide you through 50 Korean phrases
- Record high-quality audio (22050Hz, 16-bit, mono)
- Validate each recording in real-time
- Save session logs and progress

### 2. Create Package for Colleague

```bash
./create_recording_package.sh speaker_002_alice "Alice Kim"
```

This creates a complete recording kit in `recording_packages/speaker_002_alice/` with:
- Comprehensive recording guide
- All 50 Korean phrases
- Validation tools
- Technical specifications

**Share with colleague**: Zip the folder and send via email/cloud storage.

### 3. Process Received Recordings

When Alice sends back her recordings:

```bash
./process_remote_recordings.sh speaker_002_alice ~/Downloads/alice_recordings.zip
```

This will:
- Extract and validate her recordings
- Convert to correct format if needed
- Integrate into your dataset
- Generate processing logs

### 4. Manage Your Dataset

```bash
# Overview of all speakers
./manage_dataset.sh list

# Detailed statistics
./manage_dataset.sh stats

# Validate specific speaker
./manage_dataset.sh validate speaker_002_alice

# Prepare for training
./manage_dataset.sh prepare
```

## 🎤 Recording Specifications

### Audio Format Requirements
- **Sample Rate**: 22050 Hz
- **Bit Depth**: 16-bit
- **Channels**: Mono (single channel)
- **Format**: PCM WAV
- **Duration**: 5-10 seconds per phrase

### Korean Phrases (50 total)
```
1. 안녕하세요.
2. 오늘 날씨가 참 좋습니다.
3. 저는 한국어를 배우고 있습니다.
4. 커피 한 잔 주세요.
5. 학교에 갑니다.
... (45 more phrases covering common Korean expressions)
```

### Recording Environment
- **Quiet room** (bedroom, office, studio)
- **Consistent microphone** placement (6-12 inches from mouth)
- **Minimal background noise**
- **Same time of day** for voice consistency

## 🛠️ Script Reference

### `record_personal_voice.sh`
**Purpose**: Interactive recording interface for your voice
**Features**:
- Session management (pause/resume)
- Real-time quality checking
- Progress tracking
- Automatic file naming

**Usage**:
```bash
./record_personal_voice.sh
```

### `validate_recordings.sh`
**Purpose**: Comprehensive audio quality analysis
**Features**:
- Format verification (sample rate, channels, bit depth)
- Duration analysis
- Volume level checking
- File integrity validation

**Usage**:
```bash
./validate_recordings.sh datasets/speaker_001_yourname
```

### `create_recording_package.sh`
**Purpose**: Generate recording kits for colleagues
**Features**:
- Complete documentation
- Validation tools
- Cross-platform compatibility (Windows/Mac/Linux)
- Technical specifications

**Usage**:
```bash
./create_recording_package.sh speaker_002_alice "Alice Kim"
```

### `process_remote_recordings.sh`
**Purpose**: Process recordings received from colleagues
**Features**:
- ZIP file extraction
- Format validation and correction
- Integration into main dataset
- Quality assessment

**Usage**:
```bash
./process_remote_recordings.sh speaker_002_alice ~/Downloads/alice_recordings.zip moderate
```

**Validation Levels**:
- `strict`: Perfect format, 50 files minimum
- `moderate`: Auto-correction allowed, 30 files minimum  
- `lenient`: Accept imperfect files, 20 files minimum

### `manage_dataset.sh`
**Purpose**: Master control script for dataset management
**Features**:
- Speaker overview and statistics
- Training data preparation
- Quality validation
- Dataset export

**Common Commands**:
```bash
# List all speakers
./manage_dataset.sh list

# Show detailed statistics
./manage_dataset.sh stats

# Validate speaker recordings
./manage_dataset.sh validate speaker_001_yourname

# Prepare training data
./manage_dataset.sh prepare

# Check dependencies
./manage_dataset.sh check
```

## 📊 Quality Standards

### Minimum Requirements
- **20 files per speaker** for basic training
- **30 files per speaker** for good quality
- **50 files per speaker** for optimal results

### Audio Quality Checks
1. **Format Compliance**: Correct sample rate, bit depth, channels
2. **Duration**: 5-10 seconds per recording (reasonable speech pace)
3. **Volume Levels**: Consistent, no clipping or distortion
4. **Background Noise**: Minimal environmental noise
5. **Pronunciation**: Clear, natural Korean speech

### Validation Process
```bash
# Automatic validation during recording
./record_personal_voice.sh

# Post-recording validation
./validate_recordings.sh datasets/speaker_001_yourname

# Cross-validation with dataset manager
./manage_dataset.sh validate speaker_001_yourname
```

## 🎯 Training Preparation

### Dataset Preparation
```bash
# Prepare all speakers for training
./manage_dataset.sh prepare
```

This creates:
- `training_data/audio/` - Combined audio files with speaker prefixes
- `training_data/metadata/combined_metadata.csv` - Master metadata file
- `training_data/metadata/speakers.txt` - Speaker list
- `training_data/metadata/manifest.json` - Training manifest

### Training Data Format
```
File: speaker_001_yourname_0001.wav
Text: 안녕하세요.
Speaker: speaker_001_yourname
```

### Compatible TTS Frameworks
- **Piper TTS** (recommended for Korean)
- **espeak-ng**
- **Festival**
- **Custom PyTorch/TensorFlow models**

## 🔧 Dependencies

### Required
- `ffmpeg` - Audio processing
- `ffprobe` - Audio analysis
- `bc` - Mathematical calculations
- `unzip` / `zip` - Archive handling

### Optional
- `sox` - Advanced audio processing
- `python3` - JSON processing
- `alsamixer` - Audio level control

### Installation
```bash
# Ubuntu/Debian
sudo apt install ffmpeg bc unzip zip sox

# CentOS/RHEL
sudo yum install ffmpeg bc unzip zip

# macOS
brew install ffmpeg bc sox
```

## 📦 Collaboration Workflow

### For Team Lead (You)
1. **Record your voice**: `./record_personal_voice.sh`
2. **Create packages**: `./create_recording_package.sh speaker_002_alice "Alice"`
3. **Share packages** with colleagues via email/cloud
4. **Process returns**: `./process_remote_recordings.sh speaker_002_alice ~/Downloads/`
5. **Prepare training**: `./manage_dataset.sh prepare`

### For Colleagues
1. **Receive recording package** (zip file)
2. **Extract and read** `docs/RECORDING_GUIDE.md`
3. **Set up recording environment** (quiet room + microphone)
4. **Install Audacity** or similar recording software
5. **Configure audio settings** (22050Hz, 16-bit, mono)
6. **Record all 50 phrases** following the guide
7. **Validate recordings** using provided tools
8. **Update speaker info** with personal details
9. **Send back complete package** (zip file)

## 🎉 Success Metrics

### Individual Speaker
- ✅ 50 Korean phrases recorded
- ✅ High audio quality (no noise, consistent volume)
- ✅ Correct format (22050Hz, 16-bit WAV, mono)
- ✅ 5-10 seconds per recording
- ✅ Clear pronunciation

### Team Dataset
- ✅ Multiple speakers (diversity)
- ✅ Consistent quality across speakers
- ✅ Comprehensive Korean phrase coverage
- ✅ Ready for TTS training
- ✅ Scalable for additional speakers

## 🚀 Next Steps

### Immediate (Personal Voice)
1. **Start recording**: `./record_personal_voice.sh`
2. **Complete 50 phrases** over multiple sessions
3. **Validate quality**: `./validate_recordings.sh datasets/speaker_001_yourname`
4. **Test TTS training** with your voice

### Team Expansion
1. **Identify colleagues** interested in Korean TTS
2. **Create packages**: `./create_recording_package.sh`
3. **Provide support** during recording process
4. **Process returns** and integrate into dataset
5. **Train multi-speaker model**

### Advanced Features
1. **Voice conversion** between team members
2. **Emotional tone variations** (happy, sad, excited)
3. **Speaking style variations** (formal, casual, news)
4. **Extended vocabulary** beyond 50 phrases
5. **Regional accent variations**

## 📞 Support

### Common Issues

**Recording Quality Problems**:
- Use `./validate_recordings.sh` to identify issues
- Check microphone positioning and room noise
- Ensure correct audio settings in recording software

**Format Issues**:
- Use automatic conversion in `process_remote_recordings.sh`
- Refer to recording guide for proper export settings
- Validate with provided tools before submission

**Collaboration Issues**:
- Provide clear instructions with recording packages
- Offer technical support during recording process
- Use flexible validation levels for different skill levels

### Technical Support
- Check dependencies: `./manage_dataset.sh check`
- Review logs in `datasets/*/logs/`
- Validate step-by-step with individual scripts

---

**🎯 Goal**: Build a high-quality Korean multi-speaker voice dataset for custom TTS training

**⏱️ Timeline**: 1-2 hours per speaker, scalable to team size

**🎉 Outcome**: Personalized Korean TTS voices for your team and projects!

---

*Created as part of the Korean Voice Dataset Infrastructure project.*
*All scripts are ready for immediate use.*
