# Korean TTS with Conda Environment - Complete Guide

## Quick Start

1. **Setup conda environment** (one-time):
   ```bash
   ./setup_conda_env.sh
   ```

2. **Launch Korean Voice API**:
   ```bash
   ./launch_korean_voice_conda.sh
   ```

3. **Open in browser**: http://localhost:8210/voice

## What You Have Now

### 🎯 Voice Testing Interface
- **Web UI**: Compare your Korean model vs gTTS
- **Real-time testing**: Type Korean text and hear both voices
- **Voice selection**: Switch between available models
- **File downloads**: Save generated audio files

### 🐍 Conda Environment
- **Environment**: `texty-korean` with Python 3.10
- **Packages**: FastAPI, uvicorn, gtts, torch, onnxruntime
- **Isolation**: Clean separation from system Python

### 🚀 Production Ready
- **Korean Model**: Deployed to production/my-korean-platform/models/
- **API Server**: FastAPI with voice comparison endpoints
- **Web Interface**: Browser-based testing interface

## Using Your Voice

### Test Korean Text
```
안녕하세요! 저는 한국어 음성 합성 모델입니다.
오늘 날씨가 정말 좋네요.
한국어로 말하는 것이 자연스럽게 들리나요?
```

### Voice Comparison
1. Enter Korean text in the web interface
2. Click "Generate Both Voices" 
3. Listen to your custom model vs gTTS
4. Download audio files if needed

## Environment Management

### Check Environment
```bash
conda env list
conda activate texty-korean
conda list | grep -E "(fastapi|torch|gtts)"
```

### Update Environment
```bash
conda activate texty-korean
conda install new-package
# or
pip install new-package
```

### Remove Environment (if needed)
```bash
conda env remove -n texty-korean
```

## Troubleshooting

### Port Issues
- Default port: 8210
- Check if running: `lsof -i :8210`
- Kill process: `pkill -f korean_voice_api`

### Model Issues
- Check model path: `ls -la production/my-korean-platform/models/`
- Verify ONNX files are present
- Check file permissions

### Environment Issues
- Reactivate: `conda activate texty-korean`
- Reinstall: `./setup_conda_env.sh`
- Check conda: `conda info`

## File Structure
```
/home/hsyyu/repo/TextyMcSpeechy/
├── setup_conda_env.sh           # Environment setup
├── launch_korean_voice_conda.sh # Launch API
├── scripts/korean_voice_api.py  # Voice comparison API
└── production/my-korean-platform/models/ # Korean TTS model
```

## Next Steps

1. **Fine-tune voice**: Record more Korean samples with `./record_personal_voice.sh`
2. **Train improvements**: Use `./train_korean_simple.sh` for model updates
3. **Deploy elsewhere**: Copy model files to other systems
4. **Integration**: Use API endpoints in other applications

## API Endpoints

- `GET /voice` - Web interface
- `POST /generate/korean` - Generate Korean TTS
- `POST /generate/gtts` - Generate gTTS comparison
- `POST /generate/compare` - Generate both and compare
- `GET /audio/{filename}` - Download audio files

Enjoy your Korean TTS system! 🎉
