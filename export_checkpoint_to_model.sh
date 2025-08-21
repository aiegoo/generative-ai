#!/bin/bash

# Reproducible Checkpoint to Working Model Export Script
# Usage: ./export_checkpoint_to_model.sh <checkpoint_path> <output_name>
# Example: ./export_checkpoint_to_model.sh training_folder/lightning_logs/version_96/checkpoints/epoch=22-step=1840.ckpt tonylee_v22

set -e  # Exit on any error

if [ $# -ne 2 ]; then
    echo "Usage: $0 <checkpoint_path> <output_name>"
    echo "Example: $0 training_folder/lightning_logs/version_96/checkpoints/epoch=22-step=1840.ckpt tonylee_v22"
    exit 1
fi

CHECKPOINT_PATH="$1"
OUTPUT_NAME="$2"
ONNX_FILE="${OUTPUT_NAME}.onnx"
CONFIG_FILE="${OUTPUT_NAME}.onnx.json"

echo "🚀 Starting checkpoint export process..."
echo "📂 Checkpoint: $CHECKPOINT_PATH"
echo "📝 Output name: $OUTPUT_NAME"

# Step 1: Check if checkpoint exists
if [ ! -f "$CHECKPOINT_PATH" ]; then
    echo "❌ Error: Checkpoint file not found: $CHECKPOINT_PATH"
    exit 1
fi

# Step 2: Check if dataset config exists
if [ ! -f "target_voice_dataset/config.json" ]; then
    echo "❌ Error: Dataset config not found: target_voice_dataset/config.json"
    exit 1
fi

# Step 3: Export ONNX model with timeout
echo "⏳ Exporting ONNX model (this may take a few minutes)..."
timeout 300 python3 -m piper_train.export_onnx "$CHECKPOINT_PATH" "$ONNX_FILE" || {
    echo "❌ Export timed out or failed"
    exit 1
}

# Step 4: Verify ONNX file was created
if [ ! -f "$ONNX_FILE" ]; then
    echo "❌ Error: ONNX file was not created"
    exit 1
fi

# Step 5: Extract epoch number from checkpoint filename
EPOCH_NUM=$(echo "$CHECKPOINT_PATH" | grep -o 'epoch=[0-9]*' | cut -d'=' -f2)
if [ -z "$EPOCH_NUM" ]; then
    EPOCH_NUM="unknown"
fi

# Step 6: Create complete config file with phoneme_id_map
echo "📋 Creating configuration file..."
python3 -c "
import json
import sys

try:
    # Load dataset config to get phoneme_id_map and num_symbols
    with open('target_voice_dataset/config.json', 'r', encoding='utf-8') as f:
        dataset_config = json.load(f)

    # Create complete ONNX config
    config = {
        'audio': {'sample_rate': 22050},
        'dataset': '${OUTPUT_NAME}_korean',
        'espeak': {'voice': 'ko'},
        'inference': {'noise_scale': 0.667, 'length_scale': 1.0, 'noise_w': 0.8},
        'language': {
            'code': 'ko_KR',
            'family': 'ko', 
            'region': 'KR',
            'name_native': '한국어',
            'name_english': 'Korean',
            'country_english': 'South Korea'
        },
        'model_type': 'vits',
        'num_speakers': 1,
        'num_symbols': dataset_config['num_symbols'],
        'phoneme_id_map': dataset_config['phoneme_id_map'],
        'speaker_id_map': {},
        'training': {
            'epochs_trained': ${EPOCH_NUM},
            'dataset_size': len(dataset_config['phoneme_id_map'])
        }
    }

    # Save config file
    with open('${CONFIG_FILE}', 'w', encoding='utf-8') as f:
        json.dump(config, f, indent=2, ensure_ascii=False)
    
    print('✅ Configuration file created successfully')
    
except Exception as e:
    print(f'❌ Error creating config file: {e}')
    sys.exit(1)
"

# Step 7: Verify config file was created
if [ ! -f "$CONFIG_FILE" ]; then
    echo "❌ Error: Config file was not created"
    exit 1
fi

# Step 8: Test the model with sample Korean text
echo "🎵 Testing the exported model..."
TEST_OUTPUT="${OUTPUT_NAME}_test.wav"
echo '안녕하세요, 모델 테스트입니다.' | piper --model "$ONNX_FILE" --output-file "$TEST_OUTPUT" || {
    echo "❌ Model test failed"
    exit 1
}

# Step 9: Verify test audio was created
if [ ! -f "$TEST_OUTPUT" ]; then
    echo "❌ Error: Test audio file was not created"
    exit 1
fi

# Step 10: Display results
echo ""
echo "🎉 SUCCESS! Model export completed successfully!"
echo "📊 Model Information:"
echo "  📂 ONNX Model: $ONNX_FILE ($(du -h "$ONNX_FILE" | cut -f1))"
echo "  📋 Config File: $CONFIG_FILE"
echo "  🎵 Test Audio: $TEST_OUTPUT ($(du -h "$TEST_OUTPUT" | cut -f1))"
echo "  🏆 Epochs Trained: $EPOCH_NUM"
echo ""
echo "🧪 Quick Test Commands:"
echo "  echo '안녕하세요' | piper --model $ONNX_FILE --output-file greeting.wav"
echo "  echo 'Hello, this is Tony Lee speaking Korean' | piper --model $ONNX_FILE --output-file english_test.wav"
echo ""
echo "✅ Your model is ready for use!"
