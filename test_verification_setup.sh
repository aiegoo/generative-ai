#!/bin/bash
#
# Test script for Korean Voice Verification System
#

set -e

echo "🧪 Testing Korean Voice Verification System"
echo "==========================================="

# Test 1: Check if verification files exist
echo "📋 Test 1: Checking verification system files..."
verification_files=(
    "scripts/run_verification_api.py"
    "launch_verification.sh"
    "VOICE_VERIFICATION_GUIDE.md"
)

for file in "${verification_files[@]}"; do
    if [ -f "$file" ]; then
        echo "  ✅ $file exists"
    else
        echo "  ❌ $file missing"
        exit 1
    fi
done

# Test 2: Check if scripts are executable
echo ""
echo "🔧 Test 2: Checking verification script permissions..."
if [ -x "launch_verification.sh" ]; then
    echo "  ✅ launch_verification.sh is executable"
else
    echo "  ❌ launch_verification.sh is not executable"
    chmod +x launch_verification.sh
    echo "  🔧 Fixed permissions"
fi

if [ -x "scripts/run_verification_api.py" ]; then
    echo "  ✅ run_verification_api.py is executable"
else
    echo "  ❌ run_verification_api.py is not executable"
    chmod +x scripts/run_verification_api.py
    echo "  🔧 Fixed permissions"
fi

# Test 3: Check Python environment and dependencies
echo ""
echo "🐍 Test 3: Checking Python environment for verification..."
if [ -f ".venv/bin/python" ]; then
    PYTHON_CMD=".venv/bin/python"
    echo "  ✅ Virtual environment found"
else
    PYTHON_CMD="python3"
    echo "  ⚠️  Using system Python"
fi

# Test 4: Validate verification API script syntax
echo ""
echo "🔍 Test 4: Validating verification API syntax..."
if $PYTHON_CMD -m py_compile scripts/run_verification_api.py; then
    echo "  ✅ Verification API script syntax valid"
else
    echo "  ❌ Verification API script has syntax errors"
    exit 1
fi

# Test 5: Check enhanced recording interface
echo ""
echo "🌐 Test 5: Checking enhanced recording interface..."
if grep -q "speakerNameInput" integrated_voice_recording.html; then
    echo "  ✅ Speaker name input found in recording interface"
else
    echo "  ❌ Speaker name input missing from recording interface"
    exit 1
fi

if grep -q "setupSpeaker" integrated_voice_recording.html; then
    echo "  ✅ Speaker setup function found"
else
    echo "  ❌ Speaker setup function missing"
    exit 1
fi

# Test 6: Test launcher help
echo ""
echo "📖 Test 6: Testing verification launcher help..."
if ./launch_verification.sh --help > /dev/null 2>&1; then
    echo "  ✅ Verification launcher help works"
else
    echo "  ❌ Verification launcher help failed"
    exit 1
fi

# Test 7: Check folder structure capabilities
echo ""
echo "📁 Test 7: Testing folder structure setup..."
mkdir -p datasets/speaker_test_user/wavs
mkdir -p datasets/speaker_test_user/verified

if [ -d "datasets/speaker_test_user/wavs" ] && [ -d "datasets/speaker_test_user/verified" ]; then
    echo "  ✅ Speaker folder structure can be created"
    # Clean up test folder
    rm -rf datasets/speaker_test_user
else
    echo "  ❌ Failed to create speaker folder structure"
    exit 1
fi

# Test 8: Check if existing recordings can be found
echo ""
echo "🎵 Test 8: Checking for existing recordings..."
total_speakers=0
total_recordings=0

for speaker_dir in datasets/speaker_*; do
    if [ -d "$speaker_dir" ]; then
        total_speakers=$((total_speakers + 1))
        speaker_name=$(basename "$speaker_dir" | sed 's/speaker_//')
        
        if [ -d "$speaker_dir/wavs" ]; then
            recording_count=$(find "$speaker_dir/wavs" -name "*.wav" 2>/dev/null | wc -l)
            total_recordings=$((total_recordings + recording_count))
            echo "  📂 Found speaker: $speaker_name ($recording_count recordings)"
        fi
    fi
done

if [ $total_speakers -gt 0 ]; then
    echo "  ✅ Found $total_speakers speakers with $total_recordings total recordings"
    echo "  🎯 Ready for verification!"
else
    echo "  ⚠️  No existing recordings found"
    echo "  💡 Record some audio first with: ./launch_korean_tts_stack.sh"
fi

echo ""
echo "🎉 All verification system tests passed!"
echo ""
echo "💡 Next steps:"
echo "   1. Record audio: ./launch_korean_tts_stack.sh"
echo "   2. Verify quality: ./launch_verification.sh"
echo "   3. Export verified recordings for training"
echo ""
echo "📊 Verification URLs:"
echo "   Verification Interface: http://localhost:8213"
echo "   API Documentation:      http://localhost:8213/docs"
