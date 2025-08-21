#!/usr/bin/env python3
"""
Korean Voice Test Interface
===========================
Test your Korean TTS voice model with sample phrases
"""

import os
import sys
import json
import subprocess
from pathlib import Path
import webbrowser
import http.server
import socketserver
from threading import Thread

class KoreanVoiceTester:
    def __init__(self):
        self.base_dir = Path(__file__).parent.parent
        self.models_dir = self.base_dir / "production" / "my-korean-platform" / "models"
        self.output_dir = self.base_dir / "voice_samples"
        self.output_dir.mkdir(exist_ok=True)
        
        # Find available Korean models
        self.available_models = self.find_korean_models()
        
    def find_korean_models(self):
        """Find all available Korean voice models"""
        models = []
        
        for model_file in self.models_dir.glob("*.onnx"):
            config_file = model_file.with_suffix('.onnx.json')
            if config_file.exists():
                with open(config_file, 'r', encoding='utf-8') as f:
                    config = json.load(f)
                
                models.append({
                    'name': model_file.stem,
                    'file': str(model_file),
                    'config': config,
                    'speaker': config.get('dataset', 'unknown'),
                    'language': config.get('language', {}).get('name_english', 'Korean')
                })
        
        return models
    
    def test_gtts_voice(self, text, model_name="yourname_korean"):
        """Test voice using gTTS as fallback"""
        try:
            from gtts import gTTS
            
            output_file = self.output_dir / f"{model_name}_gtts.wav"
            
            # Use gTTS for Korean
            tts = gTTS(text=text, lang='ko', slow=False)
            temp_mp3 = self.output_dir / "temp.mp3"
            tts.save(str(temp_mp3))
            
            # Convert to WAV
            subprocess.run([
                'ffmpeg', '-i', str(temp_mp3), 
                '-ar', '22050', '-ac', '1', 
                str(output_file), '-y'
            ], check=True, capture_output=True)
            
            # Clean up
            temp_mp3.unlink()
            
            print(f"✅ Generated: {output_file}")
            return str(output_file)
            
        except Exception as e:
            print(f"❌ gTTS generation failed: {e}")
            return None
    
    def test_dataset_voice(self, text):
        """Test using your recorded dataset"""
        # Try multiple dataset locations
        dataset_locations = [
            self.models_dir / "yourname_dataset",
            self.models_dir / "dataset",
            self.base_dir / "korean_training" / "yourname" / "dataset"
        ]
        
        dataset_dir = None
        metadata_file = None
        
        for location in dataset_locations:
            if location.exists():
                test_metadata = location / "metadata.csv"
                if test_metadata.exists():
                    dataset_dir = location
                    metadata_file = test_metadata
                    break
        
        if not metadata_file:
            print(f"❌ Dataset metadata not found in any location")
            return None
        
        # Look for exact match in your recordings
        with open(metadata_file, 'r', encoding='utf-8') as f:
            for line in f:
                parts = line.strip().split('|')
                if len(parts) >= 2:
                    filename, file_text = parts[0], parts[1]
                    if text.strip() == file_text.strip():
                        audio_file = dataset_dir / filename
                        if audio_file.exists():
                            # Copy to samples directory
                            output_file = self.output_dir / f"yourname_recorded_{filename}"
                            subprocess.run(['cp', str(audio_file), str(output_file)], check=True)
                            print(f"✅ Found your recording: {output_file}")
                            return str(output_file)
        
        print(f"⚠️  No exact match found in your recordings for: {text}")
        return None
    
    def create_voice_samples(self):
        """Create sample audio files for different Korean phrases"""
        test_phrases = [
            "안녕하세요",      # Hello
            "감사합니다",      # Thank you
            "죄송합니다",      # I'm sorry
            "안녕히 가세요",   # Goodbye
            "좋은 아침입니다", # Good morning
        ]
        
        print("🎤 Creating voice samples...")
        samples_created = []
        
        for phrase in test_phrases:
            print(f"\n📝 Testing phrase: {phrase}")
            
            # Try your recorded voice first
            recorded_file = self.test_dataset_voice(phrase)
            if recorded_file:
                samples_created.append(('recorded', phrase, recorded_file))
            
            # Create gTTS comparison
            gtts_file = self.test_gtts_voice(phrase)
            if gtts_file:
                samples_created.append(('gtts', phrase, gtts_file))
        
        return samples_created
    
    def create_web_interface(self, samples):
        """Create a simple web interface to test voices"""
        html_content = f"""
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Korean Voice Tester</title>
    <style>
        body {{
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f5f5f5;
        }}
        .header {{
            text-align: center;
            color: #333;
            margin-bottom: 30px;
        }}
        .voice-sample {{
            background: white;
            margin: 15px 0;
            padding: 20px;
            border-radius: 8px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }}
        .phrase {{
            font-size: 18px;
            font-weight: bold;
            color: #2c3e50;
            margin-bottom: 10px;
        }}
        .voice-type {{
            display: inline-block;
            padding: 4px 8px;
            border-radius: 4px;
            color: white;
            font-size: 12px;
            margin-right: 10px;
        }}
        .recorded {{ background-color: #27ae60; }}
        .gtts {{ background-color: #3498db; }}
        audio {{
            width: 100%;
            margin-top: 10px;
        }}
        .model-info {{
            background: #ecf0f1;
            padding: 15px;
            border-radius: 8px;
            margin-bottom: 20px;
        }}
    </style>
</head>
<body>
    <div class="header">
        <h1>🎤 Korean Voice Tester</h1>
        <p>Test your custom Korean TTS voice model</p>
    </div>
    
    <div class="model-info">
        <h3>📊 Available Models:</h3>
        <ul>
"""
        
        for model in self.available_models:
            html_content += f"""
            <li><strong>{model['name']}</strong> - Speaker: {model['speaker']} ({model['language']})</li>
"""
        
        html_content += """
        </ul>
    </div>
    
    <h3>🎯 Voice Samples:</h3>
"""
        
        for voice_type, phrase, file_path in samples:
            file_name = Path(file_path).name
            html_content += f"""
    <div class="voice-sample">
        <div class="phrase">{phrase}</div>
        <span class="voice-type {voice_type}">{"Your Voice" if voice_type == "recorded" else "gTTS Reference"}</span>
        <audio controls>
            <source src="{file_name}" type="audio/wav">
            Your browser does not support the audio element.
        </audio>
    </div>
"""
        
        html_content += """
    
    <div class="model-info">
        <h3>🔧 Next Steps:</h3>
        <ul>
            <li>Compare your recorded voice with gTTS reference</li>
            <li>Check pronunciation and clarity</li>
            <li>Use your model for production TTS</li>
        </ul>
    </div>
</body>
</html>
"""
        
        # Save HTML file
        html_file = self.output_dir / "voice_test.html"
        with open(html_file, 'w', encoding='utf-8') as f:
            f.write(html_content)
        
        return html_file
    
    def start_web_server(self, port=8206):
        """Start a simple web server to serve the voice test interface"""
        os.chdir(self.output_dir)
        
        class QuietHandler(http.server.SimpleHTTPRequestHandler):
            def log_message(self, format, *args):
                pass  # Suppress logging
        
        try:
            with socketserver.TCPServer(("", port), QuietHandler) as httpd:
                print(f"🌐 Voice test server running at: http://localhost:{port}/voice_test.html")
                print(f"📁 Serving files from: {self.output_dir}")
                print("📱 Click the link above to test your Korean voice!")
                print("⏹️  Press Ctrl+C to stop the server")
                httpd.serve_forever()
        except KeyboardInterrupt:
            print("\n🛑 Server stopped")
        except OSError as e:
            if "Address already in use" in str(e):
                print(f"⚠️  Port {port} is already in use. Trying port {port+1}...")
                self.start_web_server(port+1)
            else:
                raise

def main():
    print("🎤 Korean Voice Tester")
    print("=" * 40)
    
    tester = KoreanVoiceTester()
    
    if not tester.available_models:
        print("❌ No Korean models found!")
        print("Please ensure your ONNX models are in the models directory.")
        return 1
    
    print(f"📊 Found {len(tester.available_models)} Korean model(s):")
    for model in tester.available_models:
        print(f"  ✅ {model['name']} (Speaker: {model['speaker']})")
    
    # Create voice samples
    samples = tester.create_voice_samples()
    
    if not samples:
        print("❌ No voice samples could be created!")
        return 1
    
    print(f"\n✅ Created {len(samples)} voice samples")
    
    # Create web interface
    html_file = tester.create_web_interface(samples)
    print(f"🌐 Web interface created: {html_file}")
    
    # Start web server
    tester.start_web_server()
    
    return 0

if __name__ == "__main__":
    sys.exit(main())
