#!/bin/bash
#
# Korean TTS Stack Launcher
# =========================
# Unified launcher for Audio API and Interface servers
#

set -e

# Default configuration
AUDIO_API_PORT=${AUDIO_API_PORT:-8210}
INTERFACE_PORT=${INTERFACE_PORT:-8212}
OPEN_BROWSER=${OPEN_BROWSER:-1}
BACKGROUND=${BACKGROUND:-0}

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

print_header() {
    echo -e "${BLUE}================================${NC}"
    echo -e "${BLUE} Korean TTS Stack Launcher${NC}"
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
    
    # Check if FastAPI dependencies are available
    if ! python3 -c "import fastapi, uvicorn" 2>/dev/null; then
        print_warning "FastAPI/uvicorn not found. Installing..."
        pip3 install fastapi uvicorn aiofiles python-multipart || {
            print_error "Failed to install dependencies"
            exit 1
        }
    fi
    
    print_status "Dependencies OK"
}

check_ports() {
    print_status "Checking port availability..."
    
    # Check if ports are in use
    if netstat -tuln 2>/dev/null | grep -q ":${AUDIO_API_PORT} "; then
        print_warning "Port ${AUDIO_API_PORT} is already in use"
    fi
    
    if netstat -tuln 2>/dev/null | grep -q ":${INTERFACE_PORT} "; then
        print_warning "Port ${INTERFACE_PORT} is already in use"
    fi
}

start_audio_api() {
    print_status "Starting Audio API server on port ${AUDIO_API_PORT}..."
    
    if [ ! -f "scripts/run_audio_api.py" ]; then
        print_error "scripts/run_audio_api.py not found"
        exit 1
    fi
    
    export AUDIO_API_PORT
    
    # Use virtual environment if available
    PYTHON_CMD="python3"
    if [ -f ".venv/bin/python" ]; then
        PYTHON_CMD=".venv/bin/python"
    fi
    
    if [ "$BACKGROUND" = "1" ]; then
        $PYTHON_CMD scripts/run_audio_api.py > logs/audio_api.log 2>&1 &
        AUDIO_API_PID=$!
        echo $AUDIO_API_PID > .audio_api.pid
        print_status "Audio API started in background (PID: $AUDIO_API_PID)"
    else
        $PYTHON_CMD scripts/run_audio_api.py &
        AUDIO_API_PID=$!
    fi
}

start_interface() {
    print_status "Starting Interface server on port ${INTERFACE_PORT}..."
    
    if [ ! -f "start_interface.py" ]; then
        print_error "start_interface.py not found"
        exit 1
    fi
    
    export INTERFACE_PORT
    export OPEN_BROWSER
    
    # Use virtual environment if available
    PYTHON_CMD="python3"
    if [ -f ".venv/bin/python" ]; then
        PYTHON_CMD=".venv/bin/python"
    fi
    
    if [ "$BACKGROUND" = "1" ]; then
        $PYTHON_CMD start_interface.py > logs/interface.log 2>&1 &
        INTERFACE_PID=$!
        echo $INTERFACE_PID > .interface.pid
        print_status "Interface started in background (PID: $INTERFACE_PID)"
    else
        $PYTHON_CMD start_interface.py &
        INTERFACE_PID=$!
    fi
}

setup_directories() {
    print_status "Setting up directories..."
    
    # Create necessary directories
    mkdir -p datasets/speaker_001_yourname/wavs
    mkdir -p recordings
    mkdir -p logs
    
    # Create .gitignore for logs if it doesn't exist
    if [ ! -f .gitignore ]; then
        echo "logs/" > .gitignore
        echo "*.pid" >> .gitignore
    fi
}

cleanup() {
    print_status "Cleaning up..."
    
    # Kill background processes if they exist
    if [ -f .audio_api.pid ]; then
        PID=$(cat .audio_api.pid)
        kill $PID 2>/dev/null || true
        rm -f .audio_api.pid
    fi
    
    if [ -f .interface.pid ]; then
        PID=$(cat .interface.pid)
        kill $PID 2>/dev/null || true
        rm -f .interface.pid
    fi
    
    # Kill any remaining processes
    pkill -f "run_audio_api.py" 2>/dev/null || true
    pkill -f "start_interface.py" 2>/dev/null || true
}

show_usage() {
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --help              Show this help message"
    echo "  --api-only          Start only the Audio API server"
    echo "  --interface-only    Start only the Interface server"
    echo "  --background        Run servers in background"
    echo "  --stop              Stop any running servers"
    echo ""
    echo "Environment Variables:"
    echo "  AUDIO_API_PORT      Audio API port (default: 8210)"
    echo "  INTERFACE_PORT      Interface port (default: 8212)"
    echo "  OPEN_BROWSER        Open browser automatically (default: 1)"
    echo ""
    echo "Examples:"
    echo "  $0                                    # Start both servers"
    echo "  $0 --api-only                        # Start only API server"
    echo "  $0 --background                      # Start in background"
    echo "  AUDIO_API_PORT=8215 $0               # Use custom port"
    echo "  $0 --stop                            # Stop all servers"
}

main() {
    print_header
    
    # Parse command line arguments
    API_ONLY=0
    INTERFACE_ONLY=0
    STOP=0
    
    while [[ $# -gt 0 ]]; do
        case $1 in
            --help)
                show_usage
                exit 0
                ;;
            --api-only)
                API_ONLY=1
                shift
                ;;
            --interface-only)
                INTERFACE_ONLY=1
                shift
                ;;
            --background)
                BACKGROUND=1
                shift
                ;;
            --stop)
                STOP=1
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                show_usage
                exit 1
                ;;
        esac
    done
    
    # Handle stop command
    if [ "$STOP" = "1" ]; then
        cleanup
        print_status "All servers stopped"
        exit 0
    fi
    
    # Trap signals for cleanup
    trap cleanup EXIT INT TERM
    
    # Setup
    setup_directories
    check_dependencies
    check_ports
    
    print_status "Configuration:"
    echo "  Audio API Port: ${AUDIO_API_PORT}"
    echo "  Interface Port: ${INTERFACE_PORT}"
    echo "  Open Browser: ${OPEN_BROWSER}"
    echo "  Background Mode: ${BACKGROUND}"
    echo ""
    
    # Start services
    if [ "$INTERFACE_ONLY" != "1" ]; then
        start_audio_api
        sleep 2  # Give API time to start
    fi
    
    if [ "$API_ONLY" != "1" ]; then
        start_interface
        sleep 1
    fi
    
    # Show URLs
    echo ""
    print_status "Services started successfully!"
    echo ""
    echo -e "${GREEN}URLs:${NC}"
    if [ "$INTERFACE_ONLY" != "1" ]; then
        echo "  🔌 Audio API:     http://localhost:${AUDIO_API_PORT}"
        echo "  📊 API Docs:      http://localhost:${AUDIO_API_PORT}/docs"
    fi
    if [ "$API_ONLY" != "1" ]; then
        echo "  🎤 Voice Interface: http://localhost:${INTERFACE_PORT}"
    fi
    echo ""
    
    if [ "$BACKGROUND" = "1" ]; then
        print_status "Running in background. Use '$0 --stop' to stop servers."
    else
        print_status "Press Ctrl+C to stop all servers"
        wait  # Wait for background processes
    fi
}

# Run main function
main "$@"
