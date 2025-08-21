#!/bin/bash

# TextyMcSpeechy Korean TTS - Conda Environment Setup
# ===================================================
# Sets up conda environment for Korean TTS development

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${BLUE}================================================${NC}"
    echo -e "${BLUE}  TextyMcSpeechy Korean TTS - Conda Setup${NC}"
    echo -e "${BLUE}================================================${NC}"
    echo
}

print_step() {
    echo -e "${GREEN}[STEP]${NC} $1"
}

print_info() {
    echo -e "${YELLOW}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

print_conda() {
    echo -e "${PURPLE}[CONDA]${NC} $1"
}

check_conda() {
    print_step "Checking conda installation..."
    
    if ! command -v conda &> /dev/null; then
        print_error "Conda not found!"
        echo "Please install Miniconda or Anaconda:"
        echo "  https://docs.conda.io/en/latest/miniconda.html"
        exit 1
    fi
    
    print_success "Conda found: $(conda --version)"
}

setup_conda_environment() {
    print_step "Setting up conda environment..."
    
    local env_name="texty-korean"
    
    # Check if environment already exists
    if conda info --envs | grep -q "$env_name"; then
        print_info "Environment '$env_name' already exists"
        print_info "Updating packages..."
    else
        print_conda "Creating environment: $env_name"
        conda create -n "$env_name" python=3.10 -y
    fi
    
    # Install packages
    print_conda "Installing packages..."
    conda run -n "$env_name" pip install \
        gtts \
        fastapi \
        uvicorn \
        aiofiles \
        librosa \
        soundfile \
        numpy \
        scipy \
        torch \
        torchaudio \
        onnx \
        scikit-learn
    
    print_success "Conda environment '$env_name' ready!"
}

remove_old_venv() {
    print_step "Cleaning up old virtual environment..."
    
    if [ -d ".venv_backup" ]; then
        print_info "Removing old .venv backup..."
        rm -rf .venv_backup
    fi
    
    if [ -d ".venv" ]; then
        print_info "Moving .venv to .venv_backup..."
        mv .venv .venv_backup
        print_info "Old virtual environment backed up"
    fi
    
    print_success "Environment cleanup complete"
}

create_activation_script() {
    print_step "Creating activation script..."
    
    cat > activate_korean_env.sh << 'EOF'
#!/bin/bash
# Activate the Korean TTS conda environment

echo "🎤 Activating Korean TTS Environment..."
conda activate texty-korean

echo "✅ Environment activated!"
echo "📋 Available commands:"
echo "   ./launch_korean_voice_conda.sh   - Start voice API"
echo "   ./generate_korean_onnx_piper.sh  - Generate ONNX models"
echo "   conda deactivate                 - Deactivate environment"
EOF
    
    chmod +x activate_korean_env.sh
    print_success "Created activation script: activate_korean_env.sh"
}

show_usage_info() {
    print_step "Setup complete! 🎉"
    echo
    echo -e "${BLUE}📋 Usage Instructions:${NC}"
    echo
    echo "1. 🚀 Start Korean Voice API:"
    echo "   ./launch_korean_voice_conda.sh"
    echo "   Then open: http://localhost:8210/voice"
    echo
    echo "2. 🎯 Generate ONNX models:"
    echo "   ./generate_korean_onnx_piper.sh"
    echo
    echo "3. 🧪 Test voice samples:"
    echo "   conda run -n texty-korean python scripts/test_korean_voice.py"
    echo
    echo "4. 🔧 Activate environment manually:"
    echo "   conda activate texty-korean"
    echo
    echo -e "${GREEN}📁 Project Structure:${NC}"
    echo "   production/my-korean-platform/models/  - Model files"
    echo "   korean_training/yourname/              - Training data"
    echo "   voice_samples/                         - Voice samples"
    echo "   scripts/                               - Python scripts"
    echo
    echo -e "${YELLOW}💡 Tips:${NC}"
    echo "   - Use 'conda activate texty-korean' to work with the environment"
    echo "   - Your voice model is at: production/my-korean-platform/models/yourname_korean.onnx"
    echo "   - Voice samples are in: voice_samples/"
    echo
}

main() {
    print_header
    
    check_conda
    remove_old_venv
    setup_conda_environment
    create_activation_script
    show_usage_info
    
    echo -e "${GREEN}🎉 Korean TTS conda environment setup complete!${NC}"
}

main "$@"
