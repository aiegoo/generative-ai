#!/bin/bash

# Korean Voice API with Conda Environment
# =======================================
# Launch the Korean voice selection API using conda environment

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$SCRIPT_DIR"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${BLUE}🎤 Korean Voice API (Conda Environment)${NC}"
    echo -e "${BLUE}=======================================${NC}"
    echo
}

print_info() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

check_conda_env() {
    print_info "Checking conda environment..."
    
    if ! conda info --envs | grep -q "texty-korean"; then
        echo "❌ Conda environment 'texty-korean' not found!"
        echo "Please create it with: conda create -n texty-korean python=3.10"
        exit 1
    fi
    
    print_success "Conda environment found ✓"
}

start_voice_api() {
    print_info "Starting Korean Voice Selection API..."
    print_info "Using conda environment: texty-korean"
    echo
    print_info "🌐 API will be available at: http://localhost:8210/voice"
    print_info "📋 API endpoints:"
    print_info "   - GET /voices - List available voices"
    print_info "   - GET /generate?voice=yourname&text=안녕하세요 - Generate TTS"
    print_info "   - GET /voice - Voice selection interface"
    echo
    
    cd "$REPO_ROOT"
    conda run -n texty-korean python "$REPO_ROOT/scripts/korean_voice_api.py"
}

main() {
    print_header
    check_conda_env
    start_voice_api
}

main "$@"
