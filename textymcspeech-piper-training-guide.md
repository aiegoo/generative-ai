# TextyMcSpeechy Piper Training Guide
*Voice Data Collection & Training Guidelines*

## 🎯 Overview
This guide documents the complete process for adding colleague voice data to your Korean TTS (Text-to-Speech) system using the TextyMcSpeechy Piper training infrastructure.

## 📋 Prerequisites
- Docker container: `textymcspeechy-piper` running
- Base dataset: `my_korean_voice_2025` (your voice recordings)
- Training infrastructure: `/app/tts_dojo/` directory structure
- GPU: NVIDIA GeForce RTX 4050 (6GB VRAM) or CPU fallback

## 🏗️ System Architecture

### Container Structure
```
/app/
├── piper/                          # Piper TTS training framework
└── tts_dojo/                       # Training workspace
    ├── DATASETS/                   # Voice datasets storage
    │   └── my_korean_voice_2025/   # Base Korean voice dataset
    ├── DOJO_CONTENTS/              # Template for new voice training
    ├── korean_voice_gTTS_dojo/     # Your gTTS-generated voice
    ├── tony_korean_voice_dojo/     # Tony's voice training
    └── tonylee_korean_dojo/        # Tony Lee's voice training
```

### Port Configuration
- **Container**: `textymcspeechy-piper` (port 6006 - TensorBoard)
- **Host Access**: Via docker exec commands
- **GPU Access**: CUDA 12.9 support

## 🚨 Known Issues & Solutions

### GPU Training Issues
**Problem**: `cuFFT error: CUFFT_INTERNAL_ERROR`
- **Cause**: CUDA memory fragmentation/compatibility issues
- **Solution**: Use CPU training with optimized parameters

**Problem**: Training killed (Exit Code 137)
- **Cause**: Memory limits or OOM killer
- **Solution**: Reduce batch size, use CPU acceleration

### Working Training Configuration
```bash
# Initial Testing/Validation (3 epochs - ~3 minutes)
python3 -m piper_train \
  --dataset-dir target_voice_dataset \
  --default_root_dir training_folder \
  --batch-size 1 \
  --max_epochs 3 \
  --accelerator cpu \
  --precision 32

# Production Quality Training (100+ epochs - several hours)
python3 -m piper_train \
  --dataset-dir target_voice_dataset \
  --default_root_dir training_folder \
  --batch-size 1 \
  --max_epochs 200 \
  --accelerator cpu \
  --precision 32
```

## 📊 Training Progress Monitoring

### Expected Progress Metrics
- **Epoch 0**: Loss ~105 → ~48 (good convergence)
- **Training batches**: 40 per epoch (with batch_size=1)
- **Speed**: ~1.36s per batch on CPU
- **Checkpoints**: Auto-saved every epoch

### Key Indicators
- ✅ **Success**: Decreasing loss, stable progress
- ❌ **Failure**: cuFFT errors, "Killed" status
- ⚠️ **Warning**: Memory warnings, slow progress

## 🎤 Voice Data Collection Process

### 1. Dataset Structure Requirements
```
target_voice_dataset/
├── dataset.jsonl           # Training metadata
├── config.json            # Model configuration
├── wav/                   # Audio files directory
├── metadata.csv           # File mappings
└── dataset.conf           # Dataset configuration
```

### 2. Audio Requirements
- **Format**: WAV files, 22050 Hz sampling rate
- **Duration**: 2-10 seconds per clip
- **Language**: Korean phrases
- **Quality**: Clear, consistent recording environment

### 3. Recording Guidelines for Colleagues
- **Quantity**: Minimum 40-50 phrases
- **Consistency**: Same microphone, environment, volume
- **Content**: Korean learning phrases (provided dataset)
- **Naming**: Sequential numbering (001.wav, 002.wav, etc.)

## 🔧 Docker Management Commands

### Container Operations
```bash
# Check running containers
docker ps

# Connect to training container
docker exec -it textymcspeechy-piper bash

# Execute commands without entering container
docker exec textymcspeechy-piper [command]

# Monitor container resources
docker stats textymcspeechy-piper --no-stream

# Check GPU status inside container
docker exec textymcspeechy-piper nvidia-smi
```

### Production Training CLI Commands

#### Step 1: Initial 100-Epoch Training
```bash
# Start 100-epoch training for colleague
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && python3 -m piper_train --dataset-dir target_voice_dataset --default_root_dir training_folder --batch-size 1 --max_epochs 100 --accelerator cpu --precision 32"
```

#### Step 2: Check Training Results
```bash
# Check final checkpoint and loss
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && ls -la training_folder/lightning_logs/*/checkpoints/ | tail -5"

# Check training logs for final loss
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && find training_folder/lightning_logs -name '*.log' -exec tail -10 {} \;"
```

#### Step 3: Resume Training if Needed (100 → 200 epochs)
```bash
# Find the latest checkpoint
LATEST_CHECKPOINT=$(docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && find training_folder/lightning_logs -name '*.ckpt' -printf '%T@ %p\n' | sort -n | tail -1 | cut -d' ' -f2")

# Resume from checkpoint for additional 100 epochs (total 200)
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && python3 -m piper_train --dataset-dir target_voice_dataset --default_root_dir training_folder --batch-size 1 --max_epochs 200 --accelerator cpu --precision 32 --resume_from_checkpoint $LATEST_CHECKPOINT"
```

#### Step 4: One-Liner Training Pipeline
```bash
# Complete training pipeline with quality check
docker exec textymcspeechy-piper bash -c "
cd /app/tts_dojo/tonylee_korean_dojo && 
echo '🚀 Starting 100-epoch training...' && 
python3 -m piper_train --dataset-dir target_voice_dataset --default_root_dir training_folder --batch-size 1 --max_epochs 100 --accelerator cpu --precision 32 && 
echo '✅ 100 epochs complete! Checking final loss...' && 
FINAL_LOSS=\$(find training_folder/lightning_logs -name '*.log' -exec grep -h 'loss=' {} \; | tail -1 | grep -o 'loss=[0-9.]*' | cut -d= -f2) && 
echo \"📊 Final loss: \$FINAL_LOSS\" && 
if (( \$(echo \"\$FINAL_LOSS > 10\" | bc -l) )); then 
    echo '⚠️  Loss still high (\$FINAL_LOSS > 10). Consider resuming training for 100 more epochs.'; 
else 
    echo '🎉 Excellent loss (\$FINAL_LOSS ≤ 10)! Model ready for production.'; 
fi
"
```

### Training Management
```bash
# Check if training is currently running
docker exec textymcspeechy-piper ps aux | grep piper

# Monitor training progress in real-time
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && tail -f training_folder/lightning_logs/*/events.out.tfevents.*"

# Check memory usage during training
docker exec textymcspeechy-piper free -h

# Kill training if needed (emergency stop)
docker exec textymcspeechy-piper pkill -f piper_train
```

## 👥 Adding New Colleague Voice Data

### Step 1: Prepare Colleague Recording Environment
1. **Create recording package** using existing scripts:
   ```bash
   # From host system
   cd /home/hsyyu/repo/TextyMcSpeechy
   ./create_recording_package.sh [colleague_name]
   ```

2. **Share recording instructions**:
   - Provide WAV recording software
   - Korean phrase list (from dataset)
   - Recording quality guidelines
   - File naming conventions

### Step 2: Set Up Training Dojo
1. **Copy template structure**:
   ```bash
   docker exec textymcspeechy-piper cp -r /app/tts_dojo/DOJO_CONTENTS /app/tts_dojo/[colleague_name]_korean_dojo
   ```

2. **Link voice dataset**:
   ```bash
   # Create symlinks to colleague's recordings
   docker exec textymcspeechy-piper ln -s /app/tts_dojo/DATASETS/[colleague_voice_data] /app/tts_dojo/[colleague_name]_korean_dojo/target_voice_dataset/wav
   ```

### Step 3: Configure Training
1. **Update dataset configuration**:
   - Modify `dataset.jsonl` with colleague's data
   - Update `config.json` with proper paths
   - Set `metadata.csv` mappings

2. **Initialize training environment**:
   ```bash
   cd /app/tts_dojo/[colleague_name]_korean_dojo
   ./run_training.sh
   ```

### Step 4: Execute Training

#### Robust Continuous Training (Recommended)

**Create the persistent training script:**
```bash
# Create continuous training script inside container
docker exec textymcspeechy-piper bash -c "cat > /app/tts_dojo/[colleague_name]_korean_dojo/continuous_training.sh << 'EOF'
#!/bin/bash

# Continuous training script with auto-resume
DATASET_DIR=\"target_voice_dataset\"
TRAINING_DIR=\"training_folder\"
MAX_EPOCHS=100
BATCH_SIZE=1

cd /app/tts_dojo/[colleague_name]_korean_dojo

echo \"=== Continuous Training Started at \$(date) ===\"
echo \"Target: \$MAX_EPOCHS epochs\"

while true; do
    # Find the latest checkpoint
    LATEST_CHECKPOINT=\$(find \$TRAINING_DIR/lightning_logs/version_*/checkpoints/ -name '*.ckpt' 2>/dev/null | sort -V | tail -1)
    
    if [ -z \"\$LATEST_CHECKPOINT\" ]; then
        echo \"No checkpoint found. Starting fresh training...\"
        RESUME_CMD=\"\"
    else
        echo \"Resuming from: \$LATEST_CHECKPOINT\"
        RESUME_CMD=\"--resume_from_checkpoint \$LATEST_CHECKPOINT\"
    fi
    
    # Get current epoch from checkpoint filename if available
    if [ -n \"\$LATEST_CHECKPOINT\" ]; then
        CURRENT_EPOCH=\$(echo \$LATEST_CHECKPOINT | grep -o 'epoch=[0-9]*' | cut -d'=' -f2)
        if [ \$CURRENT_EPOCH -ge \$((MAX_EPOCHS - 1)) ]; then
            echo \"Training completed! Reached epoch \$CURRENT_EPOCH\"
            break
        fi
        echo \"Current progress: Epoch \$CURRENT_EPOCH / \$MAX_EPOCHS\"
    fi
    
    # Run training with auto-restart on failure
    echo \"Starting training session at \$(date)\"
    python3 -m piper_train \\
        --dataset-dir \$DATASET_DIR \\
        --default_root_dir \$TRAINING_DIR \\
        --batch-size \$BATCH_SIZE \\
        --max_epochs \$MAX_EPOCHS \\
        --accelerator cpu \\
        --precision 32 \\
        \$RESUME_CMD
    
    EXIT_CODE=\$?
    echo \"Training session ended with code \$EXIT_CODE at \$(date)\"
    
    # If training completed successfully (exit code 0), break
    if [ \$EXIT_CODE -eq 0 ]; then
        echo \"Training completed successfully!\"
        break
    fi
    
    # Wait 5 seconds before restarting
    echo \"Restarting in 5 seconds...\"
    sleep 5
done

echo \"=== Continuous Training Finished at \$(date) ===\"
EOF"

# Make script executable
docker exec textymcspeechy-piper chmod +x /app/tts_dojo/[colleague_name]_korean_dojo/continuous_training.sh
```

**Start the continuous training:**
```bash
# Run continuous training in detached mode (runs until completion)
docker exec -d textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && nohup ./continuous_training.sh > training_log.txt 2>&1 &"
```

**Monitor training progress:**
```bash
# Watch training progress in real-time
docker exec textymcspeechy-piper tail -f /app/tts_dojo/[colleague_name]_korean_dojo/training_log.txt

# Check current checkpoint status
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && find training_folder/lightning_logs/version_*/checkpoints/ -name '*.ckpt' | sort -V | tail -5"

# Check if training is still running
docker exec textymcspeechy-piper bash -c "ps aux | grep piper_train | grep -v grep"
```

#### Legacy Manual Training (For Reference)
```bash
# Step 4A: Production Training (100 epochs - ~1.5 hours)
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && python3 -m piper_train --dataset-dir target_voice_dataset --default_root_dir training_folder --batch-size 1 --max_epochs 100 --accelerator cpu --precision 32"

# Step 4B: Check Results and Resume if Needed
# If loss > 10, resume for additional 100 epochs:
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && LATEST_CHECKPOINT=\$(find training_folder/lightning_logs -name '*.ckpt' -printf '%T@ %p\n' | sort -n | tail -1 | cut -d' ' -f2) && python3 -m piper_train --dataset-dir target_voice_dataset --default_root_dir training_folder --batch-size 1 --max_epochs 200 --accelerator cpu --precision 32 --resume_from_checkpoint \$LATEST_CHECKPOINT"
```

**Training Time Estimates:**
- **100 epochs**: ~1.5 hours (production baseline)
- **200 epochs**: ~3 hours (high quality)
- **Target loss**: <10 for excellent quality, <5 for exceptional quality

## 📈 Training Optimization Guidelines

### Resource Management
- **CPU Training**: More stable, slower but reliable
- **Batch Size**: Start with 1, increase if stable
- **Epochs**: 
  - **Initial Testing**: 3-5 epochs (validate setup and convergence)
  - **Production Quality**: 100+ epochs (typically 200-500 for best results)
  - **Quick Validation**: 10-20 epochs (decent quality for testing)
- **Memory**: Monitor with `docker stats` and `free -h`

### Quality Assurance
- **Loss Tracking**: Should decrease consistently
- **Checkpoint Validation**: Test intermediate models
- **Audio Quality**: Validate generated samples
- **Training Stability**: No "Killed" or cuFFT errors

### Troubleshooting Checklist
1. ✅ Container running and accessible
2. ✅ GPU/CPU resources available
3. ✅ Dataset properly linked and formatted
4. ✅ No competing processes using GPU
5. ✅ Sufficient disk space for checkpoints
6. ✅ Training parameters within safe limits

## 🎯 Success Criteria

### Training Completion Indicators
- **Checkpoints saved**: `training_folder/lightning_logs/version_X/checkpoints/`
- **Loss convergence**: Stable decrease over epochs
- **No crashes**: Training completes without kills
- **Model size**: ~845MB checkpoint files

### Quality Validation
- **TTS Output**: Clear, recognizable colleague voice
- **Korean Pronunciation**: Accurate phoneme generation
- **Voice Consistency**: Stable across different phrases
- **Production Ready**: Suitable for deployment

## 🔄 Deployment Integration

### Model Export Process

#### Reproducible Checkpoint-to-Model Export Script ⭐ **RECOMMENDED**

**Copy the proven export script:**
```bash
# Copy the reliable export script to your training directory
docker cp export_checkpoint_to_model.sh textymcspeechy-piper:/app/tts_dojo/[colleague_name]_korean_dojo/
docker exec textymcspeechy-piper chmod +x /app/tts_dojo/[colleague_name]_korean_dojo/export_checkpoint_to_model.sh
```

**One-command export (handles all the complex configuration):**
```bash
# Usage: ./export_checkpoint_to_model.sh <checkpoint_path> <output_name>
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && ./export_checkpoint_to_model.sh training_folder/lightning_logs/version_XX/checkpoints/epoch=YY-step=ZZZZ.ckpt [colleague_name]_vYY"
```

**Example - Export epoch 22 checkpoint:**
```bash
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && ./export_checkpoint_to_model.sh training_folder/lightning_logs/version_96/checkpoints/epoch=22-step=1840.ckpt [colleague_name]_v22"
```

**The script automatically handles:**
- ✅ ONNX model export with timeout protection
- ✅ Complete config file with phoneme_id_map from dataset
- ✅ Model testing with Korean text  
- ✅ Error handling and validation
- ✅ File size reporting and usage examples

**Find available checkpoints:**
```bash
# List all checkpoints
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && find training_folder/lightning_logs/version_*/checkpoints/ -name '*.ckpt' | sort -V"

# Get latest checkpoint  
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && find training_folder/lightning_logs/version_*/checkpoints/ -name '*.ckpt' | sort -V | tail -1"
```

**Test exported models:**
```bash
# Korean text test
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && echo '안녕하세요, 저는 [colleague_name]입니다.' | piper --model [colleague_name]_v22.onnx --output-file greeting.wav"

# English text test  
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && echo 'Hello, this is [colleague_name] speaking' | piper --model [colleague_name]_v22.onnx --output-file english.wav"

# Long text test
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && echo '안녕하세요, 저는 [colleague_name]입니다. 한국어 텍스트를 음성으로 변환하는 테스트입니다. 이 모델은 22번째 에포크에서 생성되었습니다.' | piper --model [colleague_name]_v22.onnx --output-file long_test.wav"
```

#### Legacy Manual Export Process
```bash
# Create comprehensive export script
docker exec textymcspeechy-piper bash -c "cat > /app/tts_dojo/export_checkpoint.sh << 'EOF'
#!/bin/bash

# Reproducible Checkpoint-to-Model Export Script
# Usage: ./export_checkpoint.sh <checkpoint_path> <output_name> [voice_name] [dataset_size] [language]

CHECKPOINT_PATH=\$1
OUTPUT_NAME=\$2
VOICE_NAME=\${3:-\"korean_voice\"}
DATASET_SIZE=\${4:-50}
LANGUAGE=\${5:-\"ko\"}

if [ -z \"\$CHECKPOINT_PATH\" ] || [ -z \"\$OUTPUT_NAME\" ]; then
    echo \"Usage: \$0 <checkpoint_path> <output_name> [voice_name] [dataset_size] [language]\"
    echo \"Example: \$0 training_folder/lightning_logs/version_10/checkpoints/epoch=19-step=1600.ckpt tonylee_test_model tonylee_korean 50 ko\"
    exit 1
fi

# Extract epoch number from checkpoint filename
EPOCH_NUM=\$(echo \$CHECKPOINT_PATH | grep -o 'epoch=[0-9]*' | cut -d'=' -f2)
if [ -z \"\$EPOCH_NUM\" ]; then
    EPOCH_NUM=0
fi

echo \"=== Exporting Checkpoint to ONNX Model ===\"
echo \"Checkpoint: \$CHECKPOINT_PATH\"
echo \"Output: \$OUTPUT_NAME.onnx\"
echo \"Voice: \$VOICE_NAME\"
echo \"Epoch: \$EPOCH_NUM\"
echo \"Dataset Size: \$DATASET_SIZE\"
echo \"Language: \$LANGUAGE\"
echo

# Step 1: Export ONNX model
echo \"[1/3] Exporting ONNX model...\"
python3 -m piper_train.export_onnx \$CHECKPOINT_PATH \$OUTPUT_NAME.onnx
if [ \$? -ne 0 ]; then
    echo \"ERROR: Failed to export ONNX model\"
    exit 1
fi

# Step 2: Extract phoneme_id_map from config.json
echo \"[2/3] Extracting phoneme mapping...\"
if [ -f \"target_voice_dataset/config.json\" ]; then
    PHONEME_MAP=\$(python3 -c \"
import json
with open('target_voice_dataset/config.json', 'r') as f:
    config = json.load(f)
    phoneme_map = config.get('phoneme_id_map', {})
    print(json.dumps(phoneme_map))
\")
else
    echo \"WARNING: config.json not found, using empty phoneme map\"
    PHONEME_MAP=\"{}\"
fi

# Step 3: Create complete ONNX JSON config
echo \"[3/3] Creating ONNX configuration...\"
python3 -c \"
import json

# Language configurations
languages = {
    'ko': {
        'code': 'ko_KR',
        'family': 'ko',
        'region': 'KR', 
        'name_native': '한국어',
        'name_english': 'Korean',
        'country_english': 'South Korea'
    },
    'en': {
        'code': 'en_US',
        'family': 'en',
        'region': 'US',
        'name_native': 'English',
        'name_english': 'English', 
        'country_english': 'United States'
    }
}

lang_config = languages.get('$LANGUAGE', languages['ko'])
phoneme_map = $PHONEME_MAP

config = {
    'audio': {
        'sample_rate': 22050
    },
    'dataset': '$VOICE_NAME',
    'espeak': {
        'voice': '$LANGUAGE'
    },
    'inference': {
        'noise_scale': 0.667,
        'length_scale': 1.0,
        'noise_w': 0.8
    },
    'language': lang_config,
    'model_type': 'vits',
    'num_speakers': 1,
    'num_symbols': 256,
    'phoneme_id_map': phoneme_map,
    'speaker_id_map': {},
    'training': {
        'epochs_trained': $EPOCH_NUM,
        'dataset_size': $DATASET_SIZE
    }
}

with open('$OUTPUT_NAME.onnx.json', 'w', encoding='utf-8') as f:
    json.dump(config, f, indent=2, ensure_ascii=False)

print('✅ Created $OUTPUT_NAME.onnx.json')
\"

echo
echo \"=== Export Complete ===\"
echo \"Files created:\"
echo \"  - \$OUTPUT_NAME.onnx\"
echo \"  - \$OUTPUT_NAME.onnx.json\"
echo
echo \"Test the model:\"
echo \"  echo '안녕하세요!' | piper --model \$OUTPUT_NAME.onnx --output-file test.wav\"
echo
EOF"

# Make script executable
docker exec textymcspeechy-piper chmod +x /app/tts_dojo/export_checkpoint.sh
```

#### Export Usage Examples

**Export intermediate checkpoint for testing:**
```bash
# Export epoch 19 checkpoint (good for testing)
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && ../export_checkpoint.sh training_folder/lightning_logs/version_13/checkpoints/epoch=19-step=1600.ckpt tonylee_test_model tonylee_korean 50 ko"
```

**Export final production model:**
```bash
# Export the final trained model (when training completes)
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[colleague_name]_korean_dojo && LATEST_CHECKPOINT=\$(find training_folder/lightning_logs/version_*/checkpoints/ -name '*.ckpt' | sort -V | tail -1) && ../export_checkpoint.sh \$LATEST_CHECKPOINT [colleague_name]_korean_model [colleague_name]_korean 50 ko"
```

#### Model Testing

**Test the exported model:**
```bash
# Simple test
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && echo '안녕하세요, 저는 토니 리입니다.' | piper --model tonylee_test_model.onnx --output-file test_greeting.wav"

# Complex test with longer text
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && echo '오늘 날씨가 정말 좋네요. 한국어 텍스트를 음성으로 변환하는 테스트를 진행하고 있습니다.' | piper --model tonylee_test_model.onnx --output-file test_complex.wav"

# Verify files were created
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && ls -la *.wav *.onnx*"
```

#### Copy Models to Host

**Copy exported models to host for deployment:**
```bash
# Copy models to host
docker cp textymcspeechy-piper:/app/tts_dojo/tonylee_korean_dojo/tonylee_test_model.onnx /home/hsyyu/repo/TextyMcSpeechy/exported_models/
docker cp textymcspeechy-piper:/app/tts_dojo/tonylee_korean_dojo/tonylee_test_model.onnx.json /home/hsyyu/repo/TextyMcSpeechy/exported_models/

# Create exported models directory if it doesn't exist
mkdir -p /home/hsyyu/repo/TextyMcSpeechy/exported_models/
```

### Integration Points
- **Korean Platform**: `/home/hsyyu/repo/production/my-korean-platform/`
- **API Endpoints**: Audio generation services
- **Frontend**: Voice selection interface
- **Testing**: Validation scripts

## 📚 Reference Resources

### Key Scripts
- `create_recording_package.sh` - Recording setup
- `run_training.sh` - Training execution
- `verify_recordings.py` - Quality validation
- Container management scripts in `/home/hsyyu/repo/TextyMcSpeechy/`

### Documentation Files
- `KOREAN_VOICE_DATASET_GUIDE.md`
- `VOICE_RECORDING_BACKEND_SETUP.md`
- `quick_start_guide.md`
- `UNIFIED_KOREAN_TTS_STACK_REFERENCE.md`

### Training Logs Location
- Host: `/home/hsyyu/repo/TextyMcSpeechy/`
- Container: `/app/tts_dojo/[dojo_name]/training_folder/`

---

## 🎉 Proven Workflow Summary

Based on successful Tony Lee voice training:

1. **Prepare**: Ensure container running, resources available
2. **Configure**: Set up colleague dojo with proper dataset links
3. **Test Setup**: Use 3 epochs to validate configuration (~3 minutes)
4. **Production Training**: Run 100-200 epochs for high-quality voice (~3-4 hours)
5. **Monitor**: Check progress via docker exec commands
6. **Validate**: Test generated audio quality at different epoch checkpoints
7. **Deploy**: Integrate final model into production Korean TTS stack

**Key Success Factors**: 
- Use CPU training to avoid GPU compatibility issues
- Start with 3 epochs to validate setup
- Use 100+ epochs for production-quality voice models
- Monitor loss convergence (should decrease from ~105 to <10)