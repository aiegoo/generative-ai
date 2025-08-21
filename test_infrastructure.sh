#!/bin/bash

# Test Korean Voice Dataset Infrastructure
# Verifies all components are working correctly

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "🧪 Testing Korean Voice Dataset Infrastructure"
echo "============================================="
echo ""

# Test 1: Check script files exist and are executable
echo "📋 Test 1: Script Files"
echo "======================="

scripts=(
    "record_personal_voice.sh"
    "validate_recordings.sh" 
    "create_recording_package.sh"
    "process_remote_recordings.sh"
    "manage_dataset.sh"
)

script_tests_passed=0
for script in "${scripts[@]}"; do
    if [ -f "$SCRIPT_DIR/$script" ]; then
        if [ -x "$SCRIPT_DIR/$script" ]; then
            echo "✅ $script (exists and executable)"
            ((script_tests_passed++))
        else
            echo "⚠️  $script (exists but not executable)"
        fi
    else
        echo "❌ $script (missing)"
    fi
done

echo "Scripts: $script_tests_passed/${#scripts[@]} passed"
echo ""

# Test 2: Check dependencies
echo "🔧 Test 2: Dependencies"
echo "======================"

dependencies=("ffmpeg" "ffprobe" "bc" "unzip" "zip")
deps_passed=0

for dep in "${dependencies[@]}"; do
    if command -v "$dep" >/dev/null 2>&1; then
        echo "✅ $dep"
        ((deps_passed++))
    else
        echo "❌ $dep (missing)"
    fi
done

echo "Dependencies: $deps_passed/${#dependencies[@]} available"
echo ""

# Test 3: Check directory structure
echo "📁 Test 3: Directory Structure"
echo "=============================="

directories=(
    "datasets"
    "datasets/speaker_001_yourname"
    "datasets/speaker_001_yourname/wavs"
)

dir_tests_passed=0
for dir in "${directories[@]}"; do
    if [ -d "$SCRIPT_DIR/$dir" ]; then
        echo "✅ $dir (exists)"
        ((dir_tests_passed++))
    else
        echo "⚠️  $dir (missing - will be created when needed)"
    fi
done

echo "Directories: $dir_tests_passed/${#directories[@]} exist"
echo ""

# Test 4: Check metadata files
echo "📝 Test 4: Metadata Files"
echo "========================="

metadata_files=(
    "datasets/speaker_001_yourname/metadata.csv"
    "datasets/speaker_001_yourname/speaker_info.json"
)

metadata_tests_passed=0
for file in "${metadata_files[@]}"; do
    if [ -f "$SCRIPT_DIR/$file" ]; then
        echo "✅ $file (exists)"
        ((metadata_tests_passed++))
    else
        echo "⚠️  $file (missing - will be created when needed)"
    fi
done

echo "Metadata files: $metadata_tests_passed/${#metadata_files[@]} exist"
echo ""

# Test 5: Test script functionality
echo "⚙️  Test 5: Script Functionality"
echo "================================"

functionality_passed=0

# Test manage_dataset.sh help
if [ -x "$SCRIPT_DIR/manage_dataset.sh" ]; then
    if "$SCRIPT_DIR/manage_dataset.sh" help >/dev/null 2>&1; then
        echo "✅ manage_dataset.sh help works"
        ((functionality_passed++))
    else
        echo "❌ manage_dataset.sh help failed"
    fi
else
    echo "❌ manage_dataset.sh not executable"
fi

# Test create_recording_package.sh without args (should show usage)
if [ -x "$SCRIPT_DIR/create_recording_package.sh" ]; then
    if "$SCRIPT_DIR/create_recording_package.sh" 2>&1 | grep -q "Usage:"; then
        echo "✅ create_recording_package.sh usage works"
        ((functionality_passed++))
    else
        echo "❌ create_recording_package.sh usage failed"
    fi
else
    echo "❌ create_recording_package.sh not executable"
fi

# Test validate_recordings.sh without args (should show usage)
if [ -x "$SCRIPT_DIR/validate_recordings.sh" ]; then
    if "$SCRIPT_DIR/validate_recordings.sh" 2>&1 | grep -q "Usage:"; then
        echo "✅ validate_recordings.sh usage works"
        ((functionality_passed++))
    else
        echo "❌ validate_recordings.sh usage failed"
    fi
else
    echo "❌ validate_recordings.sh not executable"
fi

echo "Functionality tests: $functionality_passed/3 passed"
echo ""

# Test 6: Audio format validation (if ffprobe available)
echo "🎵 Test 6: Audio Format Validation"
echo "=================================="

if command -v ffprobe >/dev/null 2>&1; then
    echo "✅ ffprobe available for audio validation"
    echo "✅ Can check sample rate, channels, bit depth"
    echo "✅ Can measure audio duration"
    audio_tests_passed=3
else
    echo "⚠️  ffprobe not available - audio validation limited"
    echo "📝 Install ffmpeg for full audio validation capabilities"
    audio_tests_passed=0
fi

echo "Audio validation: $audio_tests_passed/3 capabilities available"
echo ""

# Overall summary
echo "📊 Overall Test Results"
echo "======================"

total_tests=6
tests_with_issues=0

if [ "$script_tests_passed" -lt "${#scripts[@]}" ]; then
    echo "⚠️  Some scripts missing or not executable"
    ((tests_with_issues++))
else
    echo "✅ All scripts present and executable"
fi

if [ "$deps_passed" -lt "${#dependencies[@]}" ]; then
    echo "⚠️  Some dependencies missing"
    ((tests_with_issues++))
else
    echo "✅ All dependencies available"
fi

if [ "$dir_tests_passed" -eq 0 ]; then
    echo "⚠️  Dataset directories not yet created"
    ((tests_with_issues++))
elif [ "$dir_tests_passed" -lt "${#directories[@]}" ]; then
    echo "🟡 Some dataset directories missing (normal before first use)"
else
    echo "✅ Dataset structure ready"
fi

if [ "$metadata_tests_passed" -eq 0 ]; then
    echo "⚠️  Metadata files not yet created"
    ((tests_with_issues++))
elif [ "$metadata_tests_passed" -lt "${#metadata_files[@]}" ]; then
    echo "🟡 Some metadata files missing (normal before first use)"
else
    echo "✅ Metadata files ready"
fi

if [ "$functionality_passed" -lt 3 ]; then
    echo "❌ Some script functionality issues"
    ((tests_with_issues++))
else
    echo "✅ All script functionality working"
fi

if [ "$audio_tests_passed" -eq 0 ]; then
    echo "⚠️  Audio validation capabilities limited"
    ((tests_with_issues++))
else
    echo "✅ Audio validation ready"
fi

echo ""
echo "🎯 Final Assessment"
echo "==================="

if [ "$tests_with_issues" -eq 0 ]; then
    echo "🎉 EXCELLENT! All systems ready for Korean voice recording!"
    echo ""
    echo "🚀 Ready to start:"
    echo "   ./record_personal_voice.sh"
    echo ""
    echo "💡 For team collaboration:"
    echo "   ./create_recording_package.sh speaker_002_alice \"Alice Kim\""
elif [ "$tests_with_issues" -le 2 ]; then
    echo "👍 GOOD! System mostly ready with minor issues"
    echo ""
    echo "🔧 To resolve issues:"
    if [ "$deps_passed" -lt "${#dependencies[@]}" ]; then
        echo "   Install missing dependencies: sudo apt install ffmpeg bc unzip zip"
    fi
    if [ "$script_tests_passed" -lt "${#scripts[@]}" ]; then
        echo "   Make scripts executable: chmod +x *.sh"
    fi
    echo ""
    echo "🚀 Should be able to start recording after fixes"
else
    echo "⚠️  NEEDS ATTENTION! Several issues need to be resolved"
    echo ""
    echo "🔧 Priority fixes needed:"
    echo "   1. Install dependencies: sudo apt install ffmpeg bc unzip zip"
    echo "   2. Make scripts executable: chmod +x *.sh"
    echo "   3. Review script functionality"
fi

echo ""
echo "📖 For complete guide: cat KOREAN_VOICE_DATASET_GUIDE.md"
echo "🆘 For help: ./manage_dataset.sh help"

# Return appropriate exit code
if [ "$tests_with_issues" -eq 0 ]; then
    exit 0
elif [ "$tests_with_issues" -le 2 ]; then
    exit 1
else
    exit 2
fi
