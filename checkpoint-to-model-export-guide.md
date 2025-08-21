# 🚀 Checkpoint to Model Export Guide (Reproducible)

## Overview
This guide provides a complete, reproducible workflow for converting Piper training checkpoints into working TTS models for testing and production use.

## 🎯 Quick Start (One-Liner)

Export the latest checkpoint as a working model:
```bash
# Run from host machine - exports latest checkpoint to working model
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/[speaker_name]_korean_dojo && ./export_model.sh"
```

## 📋 Detailed Export Process

### Step 1: Create the Export Script

Create an automated export script inside the training directory:

```bash
# Create the export script
docker exec textymcspeechy-piper bash -c "cat > /app/tts_dojo/tonylee_korean_dojo/export_model.sh << 'EOF'
#!/bin/bash

# Checkpoint to Model Export Script
# Usage: ./export_model.sh [epoch_number] [model_name]

set -e

SPEAKER_NAME=\"tonylee\"
DATASET_DIR=\"target_voice_dataset\"
TRAINING_DIR=\"training_folder\"
EXPORT_DIR=\"exported_models\"

# Get parameters or use defaults
EPOCH_NUM=\${1:-\"latest\"}
MODEL_NAME=\${2:-\"\${SPEAKER_NAME}_korean_test_model\"}

echo \"=== Checkpoint to Model Export ===\"
echo \"Speaker: \$SPEAKER_NAME\"
echo \"Epoch: \$EPOCH_NUM\"
echo \"Model: \$MODEL_NAME\"

# Create export directory
mkdir -p \$EXPORT_DIR

# Find checkpoint
if [ \"\$EPOCH_NUM\" = \"latest\" ]; then
    CHECKPOINT=\\\$(find \$TRAINING_DIR/lightning_logs/version_*/checkpoints/ -name '*.ckpt' 2>/dev/null | sort -V | tail -1)
    if [ -z \"\$CHECKPOINT\" ]; then
        echo \"❌ No checkpoints found!\"
        exit 1
    fi
    EPOCH_NUM=\\\$(echo \$CHECKPOINT | grep -o 'epoch=[0-9]*' | cut -d'=' -f2)
else
    CHECKPOINT=\\\$(find \$TRAINING_DIR/lightning_logs/version_*/checkpoints/ -name \"*epoch=\$EPOCH_NUM*.ckpt\" 2>/dev/null | head -1)
    if [ -z \"\$CHECKPOINT\" ]; then
        echo \"❌ Checkpoint for epoch \$EPOCH_NUM not found!\"
        exit 1
    fi
fi

echo \"📁 Using checkpoint: \$CHECKPOINT\"

# Export to ONNX
echo \"🔄 Exporting checkpoint to ONNX model...\"
python3 -m piper_train.export_onnx \\
    \$CHECKPOINT \\
    \$EXPORT_DIR/\$MODEL_NAME.onnx

if [ ! -f \"\$EXPORT_DIR/\$MODEL_NAME.onnx\" ]; then
    echo \"❌ ONNX export failed!\"
    exit 1
fi

echo \"✅ ONNX model exported: \$EXPORT_DIR/\$MODEL_NAME.onnx\"

# Create proper config file
echo \"🔧 Creating model configuration...\"
python3 -c \"
import json
import sys
sys.path.append('/app/piper/src/python')

# Load dataset config for phoneme mapping
with open('\$DATASET_DIR/config.json', 'r', encoding='utf-8') as f:
    dataset_config = json.load(f)

# Extract configuration
config = {
    'audio': {
        'sample_rate': dataset_config['audio']['sample_rate']
    },
    'espeak': {
        'voice': dataset_config['espeak']['voice']
    },
    'inference': {
        'noise_scale': 0.667,
        'length_scale': 1.0,
        'noise_w': 0.8
    },
    'phoneme_id_map': dataset_config.get('phoneme_id_map', {}),
    'speaker_id_map': dataset_config.get('speaker_id_map', {})
}

# Save config
with open('\$EXPORT_DIR/\$MODEL_NAME.onnx.json', 'w', encoding='utf-8') as f:
    json.dump(config, f, indent=2, ensure_ascii=False)

print('✅ Configuration file created')
\"

# Verify files exist
if [ -f \"\$EXPORT_DIR/\$MODEL_NAME.onnx\" ] && [ -f \"\$EXPORT_DIR/\$MODEL_NAME.onnx.json\" ]; then
    echo \"\"
    echo \"🎉 Model export successful!\"
    echo \"📁 Model files:\"
    echo \"   - \$EXPORT_DIR/\$MODEL_NAME.onnx\"
    echo \"   - \$EXPORT_DIR/\$MODEL_NAME.onnx.json\"
    echo \"\"
    echo \"📊 Model info:\"
    echo \"   - Speaker: \$SPEAKER_NAME\"
    echo \"   - Epoch: \$EPOCH_NUM\"
    echo \"   - Size: \\\$(du -h \$EXPORT_DIR/\$MODEL_NAME.onnx | cut -f1)\"
    echo \"\"
    echo \"🧪 Test the model:\"
    echo \"   echo '안녕하세요, 저는 \$SPEAKER_NAME입니다.' | piper --model \$EXPORT_DIR/\$MODEL_NAME.onnx --output-file test_output.wav\"
else
    echo \"❌ Export failed - missing files\"
    exit 1
fi
EOF"

# Make executable
docker exec textymcspeechy-piper chmod +x /app/tts_dojo/tonylee_korean_dojo/export_model.sh
```

### Step 2: Export a Test Model

```bash
# Export latest checkpoint as test model
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && ./export_model.sh"

# Or export specific epoch
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && ./export_model.sh 19 tonylee_epoch19_model"
```

### Step 3: Test the Exported Model

```bash
# Test with Korean text
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && echo '안녕하세요, 저는 토니 리입니다.' | piper --model exported_models/tonylee_korean_test_model.onnx --output-file test_sample.wav"

# Check if audio file was created
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && ls -la test_sample.wav && file test_sample.wav"
```

### Step 4: Copy Model to Host (Optional)

```bash
# Copy exported model to host machine
docker cp textymcspeechy-piper:/app/tts_dojo/tonylee_korean_dojo/exported_models/ ./tonylee_models/

# Test on host (if piper is installed)
echo "안녕하세요, 저는 토니 리입니다." | piper --model ./tonylee_models/tonylee_korean_test_model.onnx --output-file host_test.wav
```

## 🔧 Advanced Export Options

### Export Multiple Checkpoints for Quality Comparison

```bash
# Create batch export script
docker exec textymcspeechy-piper bash -c "cat > /app/tts_dojo/tonylee_korean_dojo/batch_export.sh << 'EOF'
#!/bin/bash

EPOCHS=(5 10 15 19)
for epoch in \"\${EPOCHS[@]}\"; do
    echo \"Exporting epoch \$epoch...\"
    ./export_model.sh \$epoch \"tonylee_epoch\${epoch}_model\"
done

echo \"🎉 Batch export complete!\"
ls -la exported_models/
EOF"

docker exec textymcspeechy-piper chmod +x /app/tts_dojo/tonylee_korean_dojo/batch_export.sh
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && ./batch_export.sh"
```

### Quality Comparison Testing

```bash
# Create quality test script
docker exec textymcspeechy-piper bash -c "cat > /app/tts_dojo/tonylee_korean_dojo/quality_test.sh << 'EOF'
#!/bin/bash

TEST_TEXT=\"안녕하세요, 저는 토니 리입니다. 오늘 날씨가 정말 좋네요.\"

echo \"🧪 Testing model quality across epochs...\"

for model in exported_models/*.onnx; do
    model_name=\\\$(basename \"\$model\" .onnx)
    echo \"Testing: \$model_name\"
    echo \"\$TEST_TEXT\" | piper --model \"\$model\" --output-file \"quality_test_\${model_name}.wav\"
done

echo \"✅ Quality test files generated\"
ls -la quality_test_*.wav
EOF"

docker exec textymcspeechy-piper chmod +x /app/tts_dojo/tonylee_korean_dojo/quality_test.sh
```

## 🚨 Troubleshooting

### Common Issues and Solutions

**1. Phoneme ID Map Missing**
```bash
# Check dataset config
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && cat target_voice_dataset/config.json | jq '.phoneme_id_map'"
```

**2. ONNX Export Fails**
```bash
# Check checkpoint validity
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && python3 -c 'import torch; print(torch.load(\"[checkpoint_path]\", map_location=\"cpu\").keys())'"
```

**3. Model Config Issues**
```bash
# Validate model config
docker exec textymcspeechy-piper bash -c "cd /app/tts_dojo/tonylee_korean_dojo && python3 -c 'import json; print(json.load(open(\"exported_models/model.onnx.json\")))'  
```

## 📋 Checklist for Successful Export

- [ ] Training checkpoint exists and is valid
- [ ] Dataset config.json contains phoneme_id_map
- [ ] Export script has execute permissions
- [ ] ONNX model file is created (should be ~70-100MB)
- [ ] JSON config file is created with proper phoneme mapping
- [ ] Test audio file generates successfully
- [ ] Audio file contains actual speech (not silence)

## 🔄 Automation for Future Use

This export process is now completely scripted and reproducible. For any future speaker:

1. Replace `tonylee_korean_dojo` with `[speaker_name]_korean_dojo`
2. Run the export script
3. Test with appropriate language text
4. Deploy or iterate as needed

The scripts handle all the complex configuration automatically, making this process truly reproducible for future colleague voice training projects.
