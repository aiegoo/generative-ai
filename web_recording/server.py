#!/usr/bin/env python3
import http.server
import socketserver
import webbrowser
import threading
import time
import os

PORT = 8207  # Use different port to avoid conflicts

class Handler(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=os.path.dirname(os.path.abspath(__file__)), **kwargs)

def open_browser():
    time.sleep(1)
    webbrowser.open(f'http://localhost:{PORT}')

if __name__ == "__main__":
    # Open browser in a separate thread
    threading.Thread(target=open_browser).start()
    
    with socketserver.TCPServer(("", PORT), Handler) as httpd:
        print(f"🌐 Web recording interface running at http://localhost:{PORT}")
        print("📝 Recording instructions:")
        print("  1. Allow microphone access when prompted")
        print("  2. Click 'Start Recording' for each phrase")
        print("  3. Speak the Korean phrase clearly")
        print("  4. Click 'Stop' when finished")
        print("  5. Listen to your recording")
        print("  6. Click 'Next Phrase' to continue")
        print("  7. Download each WAV file and save to datasets/speaker_001_yourname/wavs/")
        print("")
        print("Press Ctrl+C to stop the server")
        
        try:
            httpd.serve_forever()
        except KeyboardInterrupt:
            print("\n🛑 Server stopped")
