# 🎯 Korean Voice Verification System

A comprehensive audio quality verification tool with checkmarks for each recording and personalized folder management.

## ✨ Features

### 🎤 **Enhanced Recording Interface**
- **Speaker Name Input**: Personalized folder structure (`datasets/speaker_YourName/wavs/`)
- **Automatic File Organization**: Files saved with proper naming (0001.wav, 0002.wav, etc.)
- **Server Upload**: Direct upload to organized folders via API

### ✅ **Quality Verification Interface**
- **Audio Playback**: Play each recording with volume control
- **Visual Checkmarks**: Mark recordings as verified with checkbox system
- **Progress Tracking**: Real-time verification progress with progress bar
- **Korean Text Display**: Shows the text that should be spoken for each file
- **Export Verified**: Copy only verified recordings to `verified/` folder

### 📁 **Advanced Folder Structure**
```
datasets/
├── speaker_John_Kim/
│   ├── wavs/              # Original recordings
│   │   ├── 0001.wav
│   │   ├── 0002.wav
│   │   └── ...
│   ├── verified/          # Quality-checked recordings
│   │   ├── 0001.wav
│   │   ├── 0003.wav
│   │   └── verified_metadata.json
│   ├── metadata.json      # Recording metadata
│   └── verification.json  # Verification state
└── speaker_Sarah_Park/
    └── ...
```

## 🚀 Quick Start

### 1. **Record Audio with Speaker Name**
```bash
# Start recording interface with backend
./launch_korean_tts_stack.sh
```
- Navigate to http://localhost:8212
- Enter your speaker name (e.g., "John_Kim")
- Click "Setup" to create personalized folder
- Record all 50 Korean phrases
- Use "Upload All to Server" for automatic organization

### 2. **Verify Audio Quality**
```bash
# Start verification interface
./launch_verification.sh
```
- Navigate to http://localhost:8213
- Enter speaker name and click "Setup Speaker Folder"
- Click "Load Recordings" to see all audio files
- Play each recording and check quality
- Mark verified recordings with checkboxes
- Export verified recordings when complete

## 📊 Verification Interface Guide

### **Speaker Setup**
1. Enter your speaker name (same as used in recording)
2. Click "Setup Speaker Folder"
3. Click "Load Recordings" to populate the verification grid

### **Quality Checking Process**
For each recording:
1. **Play Audio**: Click ▶️ to listen to the recording
2. **Check Quality**: Verify clarity, volume, and pronunciation
3. **Mark Verified**: Check the box if quality is acceptable
4. **Review Text**: Ensure the spoken Korean matches the displayed text

### **Quality Criteria**
- ✅ **Clear pronunciation** of Korean words
- ✅ **Appropriate volume** (not too quiet/loud)
- ✅ **No background noise** or distortion
- ✅ **Complete phrase** recorded
- ✅ **Correct Korean text** spoken

### **Export Process**
- Click "📦 Export Verified Recordings" when done
- Only checked recordings are copied to `verified/` folder
- Metadata includes verification date and original file info

## 🎨 Interface Features

### **Visual Feedback**
- **Green border**: Verified recordings
- **Red border**: Unverified recordings
- **Progress bar**: Shows verification completion percentage
- **Real-time counters**: Displays verified/total counts

### **Audio Controls**
- **Play button**: Instant playback of each recording
- **Volume slider**: Adjust playback volume for all files
- **File info**: Shows filename, Korean text, and file details

## 🛠️ Technical Details

### **API Endpoints**
| Endpoint | Method | Description |
|----------|--------|-------------|
| `/` | GET | Verification interface |
| `/api/v2/recordings/{speaker}` | GET | List speaker recordings |
| `/api/v2/audio/{speaker}/{file}` | GET | Serve audio file |
| `/api/v2/verification/{speaker}` | POST | Save verification state |
| `/api/v2/export/{speaker}` | POST | Export verified recordings |
| `/api/v2/speakers` | GET | List all speakers |

### **File Management**
- **Auto-save**: Verification state saved every 30 seconds
- **Persistent storage**: Verification choices preserved between sessions
- **Metadata tracking**: Complete audit trail of recordings and verification

### **Supported Formats**
- **Input**: WAV, WebM, MP3
- **Output**: WAV (standardized)
- **Quality**: Preserves original audio quality

## 🔧 Configuration

### **Ports**
- **Recording Interface**: 8212 (via `launch_korean_tts_stack.sh`)
- **Verification Interface**: 8213 (via `launch_verification.sh`)
- **API Documentation**: http://localhost:8213/docs

### **Custom Ports**
```bash
# Use custom verification port
VERIFICATION_PORT=8215 ./launch_verification.sh

# Or use command line option
./launch_verification.sh --port 8215
```

## 📈 Workflow Example

### **Complete Voice Dataset Creation**
1. **Setup**: Install dependencies and create environment
2. **Record**: Use recording interface with speaker name
3. **Upload**: Automatically organize files by speaker
4. **Verify**: Use verification interface to check quality
5. **Export**: Generate final dataset with only verified recordings
6. **Train**: Use verified recordings for TTS model training

### **Multi-Speaker Support**
- Each speaker gets own folder structure
- Independent verification states
- Bulk export capabilities
- Speaker statistics and progress tracking

## 🎯 Benefits

- ✅ **Quality Assurance**: Systematic verification of all recordings
- ✅ **Organization**: Clean, speaker-specific folder structure
- ✅ **Efficiency**: Visual interface speeds up verification process
- ✅ **Flexibility**: Re-verify and re-export as needed
- ✅ **Audit Trail**: Complete tracking of verification decisions
- ✅ **Multi-Speaker**: Support for multiple voice contributors

This verification system ensures your Korean voice dataset meets quality standards before training, resulting in better TTS model performance.
