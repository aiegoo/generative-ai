#!/bin/bash

# Force Korean Training - Direct High-Intensity Training Script
# ============================================================

set -e

CONTAINER_NAME="textymcspeechy-piper"
DOJO_NAME="tony_korean_voice_dojo"

echo "🎯 Force Starting Korean TTS Training"
echo "====================================="

# Check if container is running
if ! docker ps | grep -q $CONTAINER_NAME; then
    echo "❌ Container $CONTAINER_NAME is not running!"
    echo "🚀 Starting container..."
    cd /home/hsyyu/repo/TextyMcSpeechy && ./run_container.sh
    sleep 5
fi

echo "✅ Container running"

# Kill any existing training processes
echo "🧹 Cleaning up any existing training processes..."
docker exec $CONTAINER_NAME bash -c "pkill -f piper_train" 2>/dev/null || true
docker exec $CONTAINER_NAME bash -c "tmux kill-session -t training" 2>/dev/null || true

# Start intensive training directly
echo "🚀 Starting HIGH-INTENSITY Korean training..."
echo "📊 This should show 900%+ CPU usage within 1-2 minutes"

# Use the most intensive training settings
docker exec -d $CONTAINER_NAME bash -c "
cd /app/piper/src/python && \
python -m piper_train \
    --dataset-dir '/app/tts_dojo/$DOJO_NAME/training_folder/' \
    --accelerator gpu \
    --devices 1 \
    --batch-size 4 \
    --validation-split 0.0 \
    --num-test-examples 0 \
    --max_epochs 50000 \
    --checkpoint-epochs 5 \
    --precision 32 \
    --quality medium \
    --log-every-n-steps 10
"

echo ""
echo "🔥 Training started! Monitor with:"
echo "   docker stats $CONTAINER_NAME --no-stream"
echo ""
echo "💡 You should see CPU usage jump to 900%+ within 2 minutes"
echo "📋 Check training logs with:"
echo "   docker logs $CONTAINER_NAME --tail 50"
echo ""
echo "🎯 Training will create checkpoints every 5 epochs"
echo "📁 Checkpoints saved to: tts_dojo/$DOJO_NAME/training_folder/lightning_logs/"
