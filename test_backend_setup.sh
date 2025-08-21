#!/bin/bash
#
# Test script for Korean TTS Voice Recording Backend
#

set -e

echo "🧪 Testing Korean TTS Voice Recording Backend Setup"
echo "===================================================="

# Test 1: Check if files exist
echo "📋 Test 1: Checking required files..."
required_files=(
    "scripts/run_audio_api.py"
    "start_interface.py" 
    "launch_korean_tts_stack.sh"
    "integrated_voice_recording.html"
    "requirements-api.txt"
)

for file in "${required_files[@]}"; do
    if [ -f "$file" ]; then
        echo "  ✅ $file exists"
    else
        echo "  ❌ $file missing"
        exit 1
    fi
done

# Test 2: Check if scripts are executable
echo ""
echo "🔧 Test 2: Checking script permissions..."
executable_files=(
    "launch_korean_tts_stack.sh"
    "scripts/run_audio_api.py"
    "start_interface.py"
)

for file in "${executable_files[@]}"; do
    if [ -x "$file" ]; then
        echo "  ✅ $file is executable"
    else
        echo "  ❌ $file is not executable"
        chmod +x "$file"
        echo "  🔧 Fixed permissions for $file"
    fi
done

# Test 3: Check Python environment
echo ""
echo "🐍 Test 3: Checking Python environment..."
if [ -f ".venv/bin/python" ]; then
    PYTHON_CMD=".venv/bin/python"
    echo "  ✅ Virtual environment found"
else
    PYTHON_CMD="python3"
    echo "  ⚠️  Using system Python"
fi

echo "  Python version: $($PYTHON_CMD --version)"

# Test 4: Check dependencies
echo ""
echo "📦 Test 4: Checking Python dependencies..."
dependencies=("fastapi" "uvicorn" "aiofiles")

for dep in "${dependencies[@]}"; do
    if $PYTHON_CMD -c "import $dep" 2>/dev/null; then
        echo "  ✅ $dep installed"
    else
        echo "  ❌ $dep not installed"
        echo "  💡 Run: pip install -r requirements-api.txt"
        exit 1
    fi
done

# Test 5: Validate API script syntax
echo ""
echo "🔍 Test 5: Validating Python script syntax..."
if $PYTHON_CMD -m py_compile scripts/run_audio_api.py; then
    echo "  ✅ API script syntax valid"
else
    echo "  ❌ API script has syntax errors"
    exit 1
fi

if $PYTHON_CMD -m py_compile start_interface.py; then
    echo "  ✅ Interface script syntax valid"
else
    echo "  ❌ Interface script has syntax errors"
    exit 1
fi

# Test 6: Check directory structure
echo ""
echo "📁 Test 6: Checking directory structure..."
mkdir -p datasets/speaker_001_yourname/wavs
mkdir -p recordings
mkdir -p logs

if [ -d "datasets/speaker_001_yourname/wavs" ]; then
    echo "  ✅ Upload directory exists"
else
    echo "  ❌ Upload directory missing"
    exit 1
fi

# Test 7: Test launcher help
echo ""
echo "📖 Test 7: Testing launcher help..."
if ./launch_korean_tts_stack.sh --help > /dev/null 2>&1; then
    echo "  ✅ Launcher help works"
else
    echo "  ❌ Launcher help failed"
    exit 1
fi

# Test 8: Check HTML file has upload functionality
echo ""
echo "🌐 Test 8: Checking HTML file for upload functionality..."
if grep -q "uploadAllRecordings" integrated_voice_recording.html; then
    echo "  ✅ Upload functionality found in HTML"
else
    echo "  ❌ Upload functionality missing from HTML"
    exit 1
fi

if grep -q "apiBaseUrl" integrated_voice_recording.html; then
    echo "  ✅ API integration found in HTML"
else
    echo "  ❌ API integration missing from HTML"
    exit 1
fi

echo ""
echo "🎉 All tests passed! Backend setup is ready."
echo ""
echo "💡 Next steps:"
echo "   1. Start the servers: ./launch_korean_tts_stack.sh"
echo "   2. Open browser: http://localhost:8212"
echo "   3. Record Korean phrases and upload to server"
echo ""
echo "📊 Server URLs:"
echo "   Voice Interface: http://localhost:8212"
echo "   API Server:      http://localhost:8210"  
echo "   API Docs:        http://localhost:8210/docs"
