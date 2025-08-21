#!/usr/bin/env python3
"""
Static Interface Server for Korean Voice Recording
=================================================
Simple HTTP server to serve the integrated voice recording interface
"""

import os
import sys
import http.server
import socketserver
import webbrowser
import threading
import time
from pathlib import Path

# Configuration
INTERFACE_PORT = int(os.getenv("INTERFACE_PORT", "8212"))
OPEN_BROWSER = os.getenv("OPEN_BROWSER", "1") == "1"

class CustomHandler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        # Serve from the repository root to access integrated_voice_recording.html
        super().__init__(*args, directory=str(Path(__file__).parent.parent), **kwargs)
    
    def do_GET(self):
        # Redirect root to integrated voice recording interface
        if self.path == "/":
            self.path = "/integrated_voice_recording.html"
        
        # Add CORS headers
        super().do_GET()
    
    def end_headers(self):
        self.send_header('Access-Control-Allow-Origin', '*')
        self.send_header('Access-Control-Allow-Methods', 'GET, POST, OPTIONS')
        self.send_header('Access-Control-Allow-Headers', '*')
        super().end_headers()

def open_browser():
    """Open browser after a short delay"""
    time.sleep(1)
    webbrowser.open(f'http://localhost:{INTERFACE_PORT}')

def main():
    """Start the static interface server"""
    print(f"🌐 Korean Voice Recording Interface Server")
    print(f"📍 Port: {INTERFACE_PORT}")
    print(f"🔗 URL: http://localhost:{INTERFACE_PORT}")
    print(f"📄 Serving: integrated_voice_recording.html")
    print()
    
    # Check if the HTML file exists
    html_file = Path(__file__).parent.parent / "integrated_voice_recording.html"
    if not html_file.exists():
        print(f"❌ Error: {html_file} not found!")
        print("   Make sure you're running this from the TextyMcSpeechy repository root.")
        sys.exit(1)
    
    print("📝 Voice Recording Instructions:")
    print("  1. Allow microphone access when prompted")
    print("  2. Record Korean phrases by clicking 'Start Recording'")
    print("  3. Listen to your recordings and re-record if needed")
    print("  4. Download files manually or use API upload (if available)")
    print("  5. Files should be saved to: datasets/speaker_001_yourname/wavs/")
    print()
    
    # Open browser in separate thread if requested
    if OPEN_BROWSER:
        threading.Thread(target=open_browser, daemon=True).start()
        print("🌍 Opening browser automatically...")
    
    print("Press Ctrl+C to stop the server")
    print("=" * 60)
    
    try:
        with socketserver.TCPServer(("", INTERFACE_PORT), CustomHandler) as httpd:
            httpd.serve_forever()
    except KeyboardInterrupt:
        print("\n🛑 Server stopped")
    except OSError as e:
        if e.errno == 98:  # Address already in use
            print(f"❌ Error: Port {INTERFACE_PORT} is already in use")
            print("   Try a different port with: INTERFACE_PORT=8213 python start_interface.py")
        else:
            print(f"❌ Error starting server: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
