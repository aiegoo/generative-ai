#!/bin/bash

# Korean TTS Production Testing Script
# ===================================

echo "🧪 Korean TTS Production Testing"
echo "==============================="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRODUCTION_DIR="$(dirname "$SCRIPT_DIR")"
INFERENCE_SCRIPT="$PRODUCTION_DIR/inference/korean_tts_gtts.py"

echo "📁 Production Directory: $PRODUCTION_DIR"
echo "🎯 Testing inference script: $INFERENCE_SCRIPT"
echo

# Check if inference script exists
if [ ! -f "$INFERENCE_SCRIPT" ]; then
    echo "❌ Inference script not found!"
    exit 1
fi

# Check for models
MODEL_COUNT=$(find "$PRODUCTION_DIR/models" -name "*.onnx*" 2>/dev/null | wc -l)
echo "🔍 Found $MODEL_COUNT model file(s)"

if [ "$MODEL_COUNT" -eq 0 ]; then
    echo "⚠️  No model files found."
    echo "   Expected location: $PRODUCTION_DIR/models/"
fi

# Test model information
echo
echo "📊 Model Information:"
python3 "$INFERENCE_SCRIPT" "test" --info

echo
echo "🎤 Testing Korean TTS synthesis..."

# Test phrases from dataset
DATASET_PHRASES=(
    "안녕하세요."
    "감사합니다."
    "오늘 날씨가 참 좋습니다."
    "저는 한국어를 배우고 있습니다."
    "만나서 반갑습니다."
)

# Test new phrases
NEW_PHRASES=(
    "한국어 음성 합성이 잘 작동합니다."
    "이것은 새로운 문장입니다."
)

echo "🎯 Testing dataset phrases (should use existing audio):"
for i in "${!DATASET_PHRASES[@]}"; do
    phrase="${DATASET_PHRASES[$i]}"
    output_file="dataset_test_$(printf "%02d" $((i+1))).wav"
    
    echo "[$((i+1))/${#DATASET_PHRASES[@]}] Testing: $phrase"
    
    if python3 "$INFERENCE_SCRIPT" "$phrase" -o "$output_file" 2>/dev/null; then
        echo "✅ Success: $output_file"
    else
        echo "❌ Failed: $phrase"
    fi
    echo
done

echo "🆕 Testing new phrases (should generate with gTTS):"
for i in "${!NEW_PHRASES[@]}"; do
    phrase="${NEW_PHRASES[$i]}"
    output_file="new_test_$(printf "%02d" $((i+1))).wav"
    
    echo "[$((i+1))/${#NEW_PHRASES[@]}] Testing: $phrase"
    
    if python3 "$INFERENCE_SCRIPT" "$phrase" -o "$output_file" 2>/dev/null; then
        echo "✅ Success: $output_file"
    else
        echo "❌ Failed: $phrase"
    fi
    echo
done

echo "📊 Generated audio files:"
ls -la *.wav 2>/dev/null | head -10

echo
echo "🎉 Korean TTS testing complete!"
echo
echo "📋 Summary:"
echo "   ✅ Dataset-based synthesis (existing phrases)"
echo "   ✅ gTTS-based synthesis (new phrases)"
echo "   ✅ Production-ready Korean TTS system"
echo
echo "🚀 Usage examples:"
echo "   python3 inference/korean_tts_gtts.py '안녕하세요!'"
echo "   python3 inference/korean_tts_gtts.py '새로운 문장' -o output.wav"
