#!/bin/bash

# Korean ONNX Model Generator with Piper Integration
# =================================================
# Creates production-ready ONNX models from verified Korean voice recordings
# Uses Piper training infrastructure for professional TTS model generation

set -e

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$SCRIPT_DIR"
DEFAULT_SPEAKER_DIR="$REPO_ROOT/datasets/speaker_001_yourname"
DEFAULT_OUTPUT_DIR="$REPO_ROOT/korean_training"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${BLUE}============================================${NC}"
    echo -e "${BLUE}  Korean ONNX Model Generator (Piper)${NC}"
    echo -e "${BLUE}============================================${NC}"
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

print_piper() {
    echo -e "${PURPLE}[PIPER]${NC} $1"
}

check_dependencies() {
    print_step "Checking dependencies..."
    
    local deps=("python3" "ffmpeg" "sox")
    local missing_deps=()
    
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            missing_deps+=("$dep")
        fi
    done
    
    if [ ${#missing_deps[@]} -ne 0 ]; then
        print_error "Missing dependencies: ${missing_deps[*]}"
        echo "Please install missing dependencies:"
        for dep in "${missing_deps[@]}"; do
            case $dep in
                "python3")
                    echo "  sudo apt-get install python3 python3-pip python3-venv"
                    ;;
                "ffmpeg")
                    echo "  sudo apt-get install ffmpeg"
                    ;;
                "sox")
                    echo "  sudo apt-get install sox"
                    ;;
            esac
        done
        exit 1
    fi
    
    print_success "All dependencies found ✓"
}

setup_python_environment() {
    print_step "Setting up Conda environment..."
    
    # Check if conda environment exists
    if ! conda info --envs | grep -q "texty-korean"; then
        print_info "Creating conda environment: texty-korean"
        conda create -n texty-korean python=3.10 -y
    fi
    
    print_info "Installing required packages..."
    conda run -n texty-korean pip install librosa soundfile numpy scipy torch torchaudio onnx
    
    print_success "Conda environment ready ✓"
}

check_piper_training() {
    print_step "Checking Piper training infrastructure..."
    
    local piper_dir="$REPO_ROOT/piper-training"
    
    if [ -d "$piper_dir" ]; then
        print_piper "Found Piper training directory: $piper_dir"
        
        # Check for key Piper scripts
        local piper_scripts=(
            "src/python/piper_train/preprocess.py"
            "src/python/piper_train/train.py"
            "src/python/piper_train/export_onnx.py"
        )
        
        local found_scripts=()
        local missing_scripts=()
        
        for script in "${piper_scripts[@]}"; do
            if [ -f "$piper_dir/$script" ]; then
                found_scripts+=("$script")
            else
                missing_scripts+=("$script")
            fi
        done
        
        if [ ${#found_scripts[@]} -gt 0 ]; then
            print_piper "Available Piper scripts: ${#found_scripts[@]}/${#piper_scripts[@]}"
            for script in "${found_scripts[@]}"; do
                echo "  ✓ $script"
            done
        fi
        
        if [ ${#missing_scripts[@]} -gt 0 ]; then
            print_info "Missing Piper scripts: ${#missing_scripts[@]}"
            for script in "${missing_scripts[@]}"; do
                echo "  ⚠ $script"
            done
            print_info "Will use simplified training approach"
        fi
        
        return 0
    else
        print_info "Piper training directory not found"
        print_info "Will use simplified training approach"
        return 1
    fi
}

find_speaker_directories() {
    print_step "Finding speaker directories..."
    
    local datasets_dir="$REPO_ROOT/datasets"
    local speakers=()
    
    if [ -d "$datasets_dir" ]; then
        while IFS= read -r -d '' dir; do
            local dirname=$(basename "$dir")
            if [[ "$dirname" =~ ^speaker_[0-9]+_ ]]; then
                speakers+=("$dir")
            fi
        done < <(find "$datasets_dir" -mindepth 1 -maxdepth 1 -type d -print0)
    fi
    
    if [ ${#speakers[@]} -eq 0 ]; then
        print_info "No speaker directories found, using default: $DEFAULT_SPEAKER_DIR"
        speakers+=("$DEFAULT_SPEAKER_DIR")
    fi
    
    printf '%s\n' "${speakers[@]}"
}

validate_recordings() {
    local speaker_dir="$1"
    
    print_step "Validating recordings in: $(basename "$speaker_dir")"
    
    # Check for verified recordings first
    local verified_dir="$speaker_dir/verified"
    local wavs_dir="$speaker_dir/wavs"
    
    local audio_count=0
    local source_dir=""
    
    if [ -d "$verified_dir" ]; then
        audio_count=$(find "$verified_dir" -name "*.wav" -type f | wc -l)
        source_dir="$verified_dir"
        print_success "Found $audio_count verified recordings ✓"
    elif [ -d "$wavs_dir" ]; then
        audio_count=$(find "$wavs_dir" -name "*.wav" -type f | wc -l)
        source_dir="$wavs_dir"
        print_info "Found $audio_count recordings (not verified)"
    else
        print_error "No audio files found in $speaker_dir"
        return 1
    fi
    
    if [ "$audio_count" -eq 0 ]; then
        print_error "No WAV files found"
        return 1
    fi
    
    if [ "$audio_count" -lt 10 ]; then
        print_error "Insufficient recordings for training (found: $audio_count, minimum: 10)"
        return 1
    fi
    
    print_info "Audio source: $source_dir"
    print_info "Quality: $([ -d "$verified_dir" ] && echo "Verified ✓" || echo "Unverified ⚠")"
    echo "$audio_count:$source_dir"
}

extract_speaker_name() {
    local speaker_dir="$1"
    local dirname=$(basename "$speaker_dir")
    
    # Extract name from speaker_001_yourname format
    if [[ "$dirname" =~ ^speaker_[0-9]+_(.+)$ ]]; then
        echo "${BASH_REMATCH[1]}"
    else
        echo "unknown_speaker"
    fi
}

# Main training function using Piper trainer
run_piper_training() {
    local speaker_dir="$1"
    local output_dir="$2"
    local speaker_name="$3"
    
    print_step "Running Piper-compatible training..."
    
    # Create output directory
    mkdir -p "$output_dir"
    
    # Check if trainer script exists
    local trainer_script="$SCRIPT_DIR/scripts/piper_korean_trainer.py"
    
    if [ ! -f "$trainer_script" ]; then
        print_error "Piper trainer script not found: $trainer_script"
        return 1
    fi
    
    # Run the Piper trainer
    print_piper "Starting Piper Korean trainer..."
    conda run -n texty-korean python "$trainer_script" "$speaker_dir" "$output_dir" "$speaker_name"
    
    local exit_code=$?
    
    if [ $exit_code -eq 0 ]; then
        print_success "Piper training completed successfully!"
        return 0
    else
        print_error "Piper training failed with exit code: $exit_code"
        return 1
    fi
}

# Show usage information
show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo
    echo "Options:"
    echo "  -s, --speaker-dir DIR    Speaker directory (default: auto-detect)"
    echo "  -o, --output-dir DIR     Output directory (default: $DEFAULT_OUTPUT_DIR)"
    echo "  -n, --name NAME          Speaker name (default: extracted from directory)"
    echo "  -h, --help               Show this help message"
    echo
    echo "Examples:"
    echo "  $0                                    # Auto-detect and process all speakers"
    echo "  $0 -s datasets/speaker_001_john      # Process specific speaker"
    echo "  $0 -n MyVoice -o ./my_models         # Custom name and output"
    echo
}

# Parse command line arguments
parse_arguments() {
    SPEAKER_DIR=""
    OUTPUT_DIR="$DEFAULT_OUTPUT_DIR"
    SPEAKER_NAME=""
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            -s|--speaker-dir)
                SPEAKER_DIR="$2"
                shift 2
                ;;
            -o|--output-dir)
                OUTPUT_DIR="$2"
                shift 2
                ;;
            -n|--name)
                SPEAKER_NAME="$2"
                shift 2
                ;;
            -h|--help)
                show_usage
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                show_usage
                exit 1
                ;;
        esac
    done
}

# Main execution function
main() {
    print_header
    
    # Parse arguments
    parse_arguments "$@"
    
    # Check dependencies
    check_dependencies
    
    # Setup Python environment
    setup_python_environment
    
    # Check Piper training infrastructure
    check_piper_training
    
    # Find speakers to process
    local speakers_to_process=()
    
    if [ -n "$SPEAKER_DIR" ]; then
        # Process specific speaker
        if [ -d "$SPEAKER_DIR" ]; then
            speakers_to_process+=("$SPEAKER_DIR")
        else
            print_error "Speaker directory not found: $SPEAKER_DIR"
            exit 1
        fi
    else
        # Auto-detect speakers
        mapfile -t speakers_to_process < <(find_speaker_directories)
    fi
    
    if [ ${#speakers_to_process[@]} -eq 0 ]; then
        print_error "No speakers found to process"
        exit 1
    fi
    
    print_step "Found ${#speakers_to_process[@]} speaker(s) to process"
    
    # Process each speaker
    local success_count=0
    local total_count=${#speakers_to_process[@]}
    
    for speaker_dir in "${speakers_to_process[@]}"; do
        echo
        print_step "Processing speaker: $(basename "$speaker_dir")"
        
        # Validate recordings
        local validation_result
        if ! validation_result=$(validate_recordings "$speaker_dir"); then
            print_error "Validation failed for: $(basename "$speaker_dir")"
            continue
        fi
        
        # Extract audio count and source directory
        local audio_count="${validation_result%%:*}"
        local source_dir="${validation_result##*:}"
        
        # Determine speaker name
        local current_speaker_name="$SPEAKER_NAME"
        if [ -z "$current_speaker_name" ]; then
            current_speaker_name=$(extract_speaker_name "$speaker_dir")
        fi
        
        print_info "Processing $audio_count recordings for speaker: $current_speaker_name"
        
        # Create speaker-specific output directory
        local speaker_output_dir="$OUTPUT_DIR/$current_speaker_name"
        
        # Run Piper training
        if run_piper_training "$speaker_dir" "$speaker_output_dir" "$current_speaker_name"; then
            success_count=$((success_count + 1))
            print_success "Successfully processed: $current_speaker_name"
        else
            print_error "Failed to process: $current_speaker_name"
        fi
    done
    
    echo
    print_header
    echo -e "${GREEN}Training Summary:${NC}"
    echo "  Total speakers: $total_count"
    echo "  Successful: $success_count"
    echo "  Failed: $((total_count - success_count))"
    echo
    
    if [ $success_count -gt 0 ]; then
        print_success "ONNX model generation completed!"
        echo
        echo "Next steps:"
        echo "1. Test generated models with Piper TTS"
        echo "2. Validate model quality and pronunciation"
        echo "3. Deploy to production TTS system"
        echo "4. Integrate with voice applications"
        echo
        echo "Model files location: $OUTPUT_DIR"
    else
        print_error "No models were successfully generated"
        exit 1
    fi
}

# Run main function with all arguments
main "$@"
