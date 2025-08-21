# Korean TTS - Quick Command Reference
# ====================================

## 🚀 Quick Start Commands

### Setup Environment
```bash
cd /home/hsyyu/repo/TextyMcSpeechy
./setup_conda_env.sh                    # One-time conda setup
```

### Start Training
```bash
./run_container.sh                      # Start Docker container
# Wait 5 seconds, then:
docker exec textymcspeechy-piper bash /app/tts_dojo/tony_korean_voice_dojo/start_cpu_training.sh
```

### Start Voice API
```bash
./launch_korean_voice_conda.sh          # Start voice comparison API
# Visit: http://localhost:8210/voice
```

## 📊 Monitoring Commands

### Check Training Status
```bash
docker stats textymcspeechy-piper --no-stream    # Resource usage
docker exec textymcspeechy-piper top             # Processes inside container
docker logs textymcspeechy-piper --tail 20       # Recent logs
```

### Check Progress
```bash
# Latest checkpoint
ls -la tts_dojo/tony_korean_voice_dojo/training_folder/lightning_logs/*/checkpoints/ | tail -5

# Find all checkpoints
find tts_dojo/tony_korean_voice_dojo -name "*.ckpt"
```

## 🔧 Troubleshooting Commands

### Restart Everything
```bash
docker restart textymcspeechy-piper      # Restart container
./run_container.sh                       # Or recreate container
```

### GPU Check
```bash
nvidia-smi                               # Check GPU status
```

### Clean Start
```bash
docker stop textymcspeechy-piper
docker rm textymcspeechy-piper
./run_container.sh
```

## 🎯 Expected Results

### Successful Training Signs
- CPU usage: 50-200% (CPU training)
- Container memory: 1-2GB
- New checkpoints every 5 epochs
- No error messages in logs

### Voice API Signs
- Port 8210 accessible
- Web interface loads
- Both Korean and gTTS voices work
- Audio files download successfully

## 📁 Important Files

### Configuration
- `setup_conda_env.sh` - Environment setup
- `launch_korean_voice_conda.sh` - API launcher
- `run_container.sh` - Container starter

### Training Scripts
- `start_cpu_training.sh` - Working CPU training
- `start_training_inside_container.sh` - GPU training (broken)
- `force_korean_training.sh` - High-intensity trainer

### API Scripts
- `korean_voice_api.py` - Voice comparison server
- `CONDA_KOREAN_TTS_GUIDE.md` - User guide

## 🐛 Common Issues

### Training Not Starting
```bash
# Check container
docker ps | grep textymcspeechy
# If not running:
./run_container.sh
```

### Low CPU Usage
```bash
# Kill and restart training
docker exec textymcspeechy-piper pkill -f piper_train
docker exec textymcspeechy-piper bash /app/tts_dojo/tony_korean_voice_dojo/start_cpu_training.sh
```

### API Not Working
```bash
# Check conda environment
conda activate texty-korean
conda list | grep fastapi
# If missing packages:
./setup_conda_env.sh
```

## 📈 Progress Tracking

### Training Milestones
- **Epoch 0-10**: Basic voice formation
- **Epoch 10-30**: Voice characteristics develop
- **Epoch 30+**: High quality voice (previously reached 39)
- **Epoch 50+**: Excellent quality

### File Sizes
- **Checkpoint**: ~845MB per file
- **Training data**: ~50 audio files
- **Model export**: ~200MB final model

## 🎵 Test Phrases

```korean
안녕하세요!                    # Hello
감사합니다.                    # Thank you
오늘 날씨가 어때요?            # How's the weather today?
한국어 음성 합성입니다.        # This is Korean speech synthesis
좋은 하루 되세요.              # Have a nice day
```

## 📞 Emergency Recovery

### If Everything Breaks
```bash
# Nuclear option - complete restart
docker stop textymcspeechy-piper
docker rm textymcspeechy-piper
conda env remove -n texty-korean

# Then rebuild
./setup_conda_env.sh
./run_container.sh
# Start training again
```

### Backup Important Files
```bash
# Backup checkpoints
cp -r tts_dojo/tony_korean_voice_dojo/training_folder/lightning_logs/ backup_checkpoints/

# Backup scripts
cp start_cpu_training.sh backup_scripts/
cp korean_voice_api.py backup_scripts/
```

---
**Last Updated**: August 18, 2025  
**Status**: ✅ CPU Training Working, Voice API Operational
