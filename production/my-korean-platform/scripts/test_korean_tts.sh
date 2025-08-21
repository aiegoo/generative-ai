#!/bin/bash

# Korean TTS Testing Script
# =========================

echo "🧪 Testing Korean TTS Production Setup"
echo "====================================="

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PRODUCTION_DIR="$(dirname "$SCRIPT_DIR")"
INFERENCE_SCRIPT="$PRODUCTION_DIR/inference/korean_tts.py"

# Test phrases
KOREAN_PHRASES=(
    "안녕하세요! 한국어 음성 합성 테스트입니다."
    "오늘 날씨가 참 좋습니다."
    "저는 한국어를 배우고 있습니다."
    "감사합니다."
    "만나서 반갑습니다."
)

echo "📊 Production Directory: $PRODUCTION_DIR"
echo "🎯 Testing inference script: $INFERENCE_SCRIPT"
echo

# Check if inference script exists
if [ ! -f "$INFERENCE_SCRIPT" ]; then
    echo "❌ Inference script not found!"
    exit 1
fi

# Check for models
MODEL_COUNT=$(find "$PRODUCTION_DIR/models" -name "*.onnx" 2>/dev/null | wc -l)
echo "🔍 Found $MODEL_COUNT ONNX model(s)"

if [ "$MODEL_COUNT" -eq 0 ]; then
    echo "⚠️  No ONNX models found. Run training first."
    echo "   Expected location: $PRODUCTION_DIR/models/"
    exit 1
fi

# Test each phrase
echo "🎤 Testing Korean TTS synthesis..."
for i in "${!KOREAN_PHRASES[@]}"; do
    phrase="${KOREAN_PHRASES[$i]}"
    output_file="test_korean_$(printf "%02d" $((i+1))).wav"
    
    echo "[$((i+1))/${#KOREAN_PHRASES[@]}] Testing: $phrase"
    
    if python3 "$INFERENCE_SCRIPT" "$phrase" -o "$output_file"; then
        echo "✅ Success: $output_file"
    else
        echo "❌ Failed: $phrase"
    fi
    echo
done

echo "🎉 Korean TTS testing complete!"
echo "🎵 Audio files saved in current directory"
