# Korean TTS Voice Recording Backend Setup

This setup provides a complete backend API for the Korean voice recording interface with file upload/download capabilities.

## Components Created

### 1. Audio API Server (`scripts/run_audio_api.py`)
- FastAPI-based REST API server
- Handles file uploads, downloads, and management
- Serves the integrated voice recording interface
- Default port: 8210

### 2. Static Interface Server (`start_interface.py`)
- Simple HTTP server for serving the voice recording interface
- CORS-enabled for API communication
- Default port: 8212

### 3. Unified Launcher (`launch_korean_tts_stack.sh`)
- Manages both servers with a single command
- Background mode support
- Automatic dependency checking
- Port configuration

### 4. Enhanced Voice Recording Interface
- Added upload functionality to existing HTML interface
- Client-side recordings can now be uploaded to server
- Automatic file organization in `datasets/speaker_001_yourname/wavs/`

## Installation

1. **Install Python dependencies:**
   ```bash
   pip install -r requirements-api.txt
   ```

2. **Make scripts executable:**
   ```bash
   chmod +x launch_korean_tts_stack.sh
   chmod +x scripts/run_audio_api.py
   chmod +x start_interface.py
   ```

## Usage

### Quick Start (Recommended)
```bash
./launch_korean_tts_stack.sh
```

This starts both the API server (port 8210) and interface server (port 8212).

### Individual Components

**Start only the API server:**
```bash
./launch_korean_tts_stack.sh --api-only
```

**Start only the interface server:**
```bash
./launch_korean_tts_stack.sh --interface-only
```

**Run in background:**
```bash
./launch_korean_tts_stack.sh --background
```

**Stop all servers:**
```bash
./launch_korean_tts_stack.sh --stop
```

### Custom Ports
```bash
AUDIO_API_PORT=8215 INTERFACE_PORT=8216 ./launch_korean_tts_stack.sh
```

### Manual Server Start

**API Server:**
```bash
python3 scripts/run_audio_api.py
```

**Interface Server:**
```bash
python3 start_interface.py
```

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/` | GET | Serve voice recording interface |
| `/api/v1/health` | GET | Health check |
| `/api/v1/upload/recording` | POST | Upload audio recording |
| `/api/v1/recordings` | GET | List all recordings |
| `/api/v1/download/{filename}` | GET | Download specific recording |
| `/api/v1/recordings/{filename}` | DELETE | Delete recording |
| `/api/v1/status` | GET | Server status and statistics |
| `/docs` | GET | Interactive API documentation |

## File Upload Process

1. **Record Audio**: Use the web interface to record Korean phrases
2. **Upload Options**:
   - **Manual**: Download individual files and place in `datasets/speaker_001_yourname/wavs/`
   - **Automatic**: Click "Upload All to Server" button (requires API server)

3. **Server Storage**: Files are automatically saved to:
   ```
   datasets/speaker_001_yourname/wavs/
   ├── 0001.wav
   ├── 0002.wav
   ├── 0003.wav
   └── ...
   ```

4. **Metadata**: Recording metadata is saved to `datasets/speaker_001_yourname/metadata.json`

## URLs

- **Voice Recording Interface**: http://localhost:8212
- **API Server**: http://localhost:8210
- **API Documentation**: http://localhost:8210/docs
- **Health Check**: http://localhost:8210/api/v1/health

## Directory Structure

```
TextyMcSpeechy/
├── scripts/
│   └── run_audio_api.py          # FastAPI server
├── start_interface.py            # Static server
├── launch_korean_tts_stack.sh    # Unified launcher
├── requirements-api.txt          # Python dependencies
├── integrated_voice_recording.html  # Enhanced web interface
└── datasets/
    └── speaker_001_yourname/
        ├── wavs/                 # Audio files uploaded here
        └── metadata.json         # Recording metadata
```

## Configuration

Environment variables:
- `AUDIO_API_PORT`: API server port (default: 8210)
- `INTERFACE_PORT`: Interface server port (default: 8212)
- `OPEN_BROWSER`: Auto-open browser (default: 1)

## Troubleshooting

### Port Already in Use
```bash
# Use different ports
AUDIO_API_PORT=8215 INTERFACE_PORT=8216 ./launch_korean_tts_stack.sh
```

### API Server Not Available
1. Check if server is running: `curl http://localhost:8210/api/v1/health`
2. Check logs if running in background
3. Restart with: `./launch_korean_tts_stack.sh --stop && ./launch_korean_tts_stack.sh`

### Upload Fails
1. Ensure API server is running
2. Check browser console for errors
3. Verify file size (max 50MB per file)

## Features

- ✅ Client-side audio recording
- ✅ Server-side file upload/storage
- ✅ Automatic file organization
- ✅ Metadata tracking
- ✅ RESTful API
- ✅ Interactive API documentation
- ✅ CORS support
- ✅ Background process management
- ✅ Health monitoring

This setup provides a complete end-to-end solution for Korean voice dataset collection with both manual download and automatic server upload capabilities.
