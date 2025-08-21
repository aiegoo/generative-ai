#!/bin/bash
#
# Korean Voice Verification Launcher
# ==================================
# Launch the verification interface for audio quality checking
#

set -e

# Default configuration
VERIFICATION_PORT=${VERIFICATION_PORT:-8213}
OPEN_BROWSER=${OPEN_BROWSER:-1}

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE} Korean Voice Verification Tool${NC}"
    echo -e "${BLUE}================================${NC}"
}

print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

check_dependencies() {
    print_status "Checking dependencies..."
    
    # Check Python
    if ! command -v python3 &> /dev/null; then
        print_error "Python 3 is required but not installed"
        exit 1
    fi
    
    # Use virtual environment if available
    PYTHON_CMD="python3"
    if [ -f ".venv/bin/python" ]; then
        PYTHON_CMD=".venv/bin/python"
        print_status "Using virtual environment"
    fi
    
    # Check if dependencies are available
    if ! $PYTHON_CMD -c "import fastapi, uvicorn, aiofiles" 2>/dev/null; then
        print_warning "Some dependencies missing. Installing..."
        $PYTHON_CMD -m pip install fastapi uvicorn aiofiles python-multipart || {
            print_error "Failed to install dependencies"
            exit 1
        }
    fi
    
    print_status "Dependencies OK"
}

check_recordings() {
    print_status "Checking for existing recordings..."
    
    if [ ! -d "datasets" ]; then
        print_warning "No datasets directory found. Creating..."
        mkdir -p datasets
    fi
    
    # Count speakers and recordings
    speaker_count=0
    total_recordings=0
    
    for speaker_dir in datasets/speaker_*; do
        if [ -d "$speaker_dir" ]; then
            speaker_count=$((speaker_count + 1))
            if [ -d "$speaker_dir/wavs" ]; then
                recording_count=$(find "$speaker_dir/wavs" -name "*.wav" 2>/dev/null | wc -l)
                total_recordings=$((total_recordings + recording_count))
                speaker_name=$(basename "$speaker_dir" | sed 's/speaker_//')
                print_status "Found speaker: $speaker_name ($recording_count recordings)"
            fi
        fi
    done
    
    if [ $speaker_count -eq 0 ]; then
        print_warning "No speakers found. You may need to record some audio first."
        echo "   Use: ./launch_korean_tts_stack.sh to start recording interface"
    else
        print_status "Found $speaker_count speakers with $total_recordings total recordings"
    fi
}

start_verification_server() {
    print_status "Starting verification server on port $VERIFICATION_PORT..."
    
    if [ ! -f "scripts/run_verification_api.py" ]; then
        print_error "scripts/run_verification_api.py not found"
        exit 1
    fi
    
    # Use virtual environment if available
    PYTHON_CMD="python3"
    if [ -f ".venv/bin/python" ]; then
        PYTHON_CMD=".venv/bin/python"
    fi
    
    export AUDIO_API_PORT=$VERIFICATION_PORT
    
    # Open browser if requested
    if [ "$OPEN_BROWSER" = "1" ]; then
        (sleep 2 && python3 -m webbrowser "http://localhost:$VERIFICATION_PORT") &
    fi
    
    print_status "Starting verification interface..."
    echo ""
    echo -e "${GREEN}URLs:${NC}"
    echo "  🎯 Verification Interface: http://localhost:$VERIFICATION_PORT"
    echo "  📊 API Documentation:     http://localhost:$VERIFICATION_PORT/docs"
    echo ""
    echo -e "${YELLOW}Instructions:${NC}"
    echo "  1. Enter speaker name and click 'Setup Speaker Folder'"
    echo "  2. Click 'Load Recordings' to see all audio files"
    echo "  3. Play each recording and check the verification box if quality is good"
    echo "  4. Export verified recordings to verified folder when done"
    echo ""
    print_status "Press Ctrl+C to stop the server"
    echo ""
    
    $PYTHON_CMD scripts/run_verification_api.py
}

show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --help              Show this help message"
    echo "  --port PORT         Set verification server port (default: 8213)"
    echo "  --no-browser        Don't open browser automatically"
    echo ""
    echo "Environment Variables:"
    echo "  VERIFICATION_PORT   Verification server port (default: 8213)"
    echo "  OPEN_BROWSER        Open browser automatically (default: 1)"
    echo ""
    echo "Examples:"
    echo "  $0                           # Start verification server"
    echo "  $0 --port 8215              # Use custom port"
    echo "  $0 --no-browser             # Start without opening browser"
    echo "  VERIFICATION_PORT=8214 $0   # Use environment variable"
}

main() {
    print_header
    
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --help)
                show_usage
                exit 0
                ;;
            --port)
                VERIFICATION_PORT="$2"
                shift 2
                ;;
            --no-browser)
                OPEN_BROWSER=0
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                show_usage
                exit 1
                ;;
        esac
    done
    
    # Check port availability
    if netstat -tuln 2>/dev/null | grep -q ":${VERIFICATION_PORT} "; then
        print_warning "Port ${VERIFICATION_PORT} is already in use"
        print_warning "Try a different port with: $0 --port 8214"
        exit 1
    fi
    
    check_dependencies
    check_recordings
    start_verification_server
}

# Run main function
main "$@"
