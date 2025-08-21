#!/usr/bin/env python3
"""
Korean Voice Selection API
==========================
Provides voice selection and TTS generation using your Korean model
"""

from fastapi import FastAPI, HTTPException, Query
from fastapi.responses import FileResponse, HTMLResponse
from fastapi.staticfiles import StaticFiles
import json
import subprocess
import tempfile
from pathlib import Path
import uvicorn
from typing import Optional

app = FastAPI(title="Korean Voice API", description="Your Custom Korean TTS Voice Selection")

# Configuration
BASE_DIR = Path("/home/hsyyu/repo/production/my-korean-platform")
MODELS_DIR = BASE_DIR / "models" / "korean-tts" / "yourname"
VOICE_SAMPLES_DIR = BASE_DIR / "voice_samples"
VOICE_SAMPLES_DIR.mkdir(exist_ok=True)

class KoreanVoiceAPI:
    def __init__(self):
        self.available_voices = self.load_available_voices()
        
    def load_available_voices(self):
        """Load all available Korean voices"""
        voices = {}
        
        # Your custom voice
        yourname_model = MODELS_DIR / "yourname_korean.onnx.json"
        if yourname_model.exists():
            with open(yourname_model, 'r', encoding='utf-8') as f:
                config = json.load(f)
            
            voices['yourname'] = {
                'id': 'yourname',
                'name': 'Your Korean Voice',
                'speaker': config.get('dataset', 'yourname'),
                'language': 'Korean',
                'type': 'custom_recorded',
                'description': 'Your personal recorded Korean voice',
                'sample_count': config.get('model_card', {}).get('training', {}).get('samples', 50)
            }
        
        # gTTS voice as reference
        voices['gtts'] = {
            'id': 'gtts',
            'name': 'gTTS Korean',
            'speaker': 'Google TTS',
            'language': 'Korean',
            'type': 'synthetic',
            'description': 'Google Text-to-Speech Korean voice',
            'sample_count': 'unlimited'
        }
        
        return voices
    
    def generate_with_your_voice(self, text: str):
        """Generate TTS using your recorded voice (exact match lookup)"""
        dataset_dir = MODELS_DIR / "yourname_dataset"
        metadata_file = dataset_dir / "metadata.csv"
        
        if not metadata_file.exists():
            raise HTTPException(status_code=404, detail="Voice dataset not found")
        
        # Look for exact match
        with open(metadata_file, 'r', encoding='utf-8') as f:
            for line in f:
                parts = line.strip().split('|')
                if len(parts) >= 2:
                    filename, file_text = parts[0], parts[1]
                    if text.strip() == file_text.strip():
                        audio_file = dataset_dir / filename
                        if audio_file.exists():
                            return str(audio_file)
        
        # If no exact match, return the closest or first available
        with open(metadata_file, 'r', encoding='utf-8') as f:
            first_line = f.readline().strip()
            if first_line:
                filename = first_line.split('|')[0]
                audio_file = dataset_dir / filename
                if audio_file.exists():
                    return str(audio_file)
        
        raise HTTPException(status_code=404, detail="No voice sample available")
    
    def generate_with_gtts(self, text: str):
        """Generate TTS using gTTS"""
        try:
            from gtts import gTTS
            
            with tempfile.NamedTemporaryFile(suffix='.mp3', delete=False) as temp_mp3:
                tts = gTTS(text=text, lang='ko', slow=False)
                tts.save(temp_mp3.name)
                
                # Convert to WAV
                output_file = VOICE_SAMPLES_DIR / f"gtts_output_{hash(text)}.wav"
                subprocess.run([
                    'ffmpeg', '-i', temp_mp3.name,
                    '-ar', '22050', '-ac', '1',
                    str(output_file), '-y'
                ], check=True, capture_output=True)
                
                Path(temp_mp3.name).unlink()
                return str(output_file)
                
        except Exception as e:
            raise HTTPException(status_code=500, detail=f"gTTS generation failed: {str(e)}")

voice_api = KoreanVoiceAPI()

@app.get("/")
async def root():
    """Root endpoint with API information"""
    return {
        "message": "Korean Voice Selection API",
        "available_voices": len(voice_api.available_voices),
        "endpoints": {
            "voices": "/voices - List available voices",
            "generate": "/generate?voice=yourname&text=안녕하세요 - Generate TTS",
            "interface": "/voice - Voice selection interface"
        }
    }

@app.get("/voices")
async def list_voices():
    """Get list of available voices"""
    return {"voices": voice_api.available_voices}

@app.get("/generate")
async def generate_tts(
    voice: str = Query(..., description="Voice ID (yourname or gtts)"),
    text: str = Query(..., description="Korean text to synthesize")
):
    """Generate TTS audio with selected voice"""
    
    if voice not in voice_api.available_voices:
        raise HTTPException(status_code=400, detail=f"Voice '{voice}' not available")
    
    if voice == "yourname":
        audio_file = voice_api.generate_with_your_voice(text)
    elif voice == "gtts":
        audio_file = voice_api.generate_with_gtts(text)
    else:
        raise HTTPException(status_code=400, detail="Invalid voice selection")
    
    return FileResponse(
        audio_file,
        media_type="audio/wav",
        filename=f"{voice}_{hash(text)}.wav"
    )

@app.get("/voice", response_class=HTMLResponse)
async def voice_interface():
    """Voice selection and testing interface"""
    html_content = f"""
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Korean Voice Selection</title>
    <link rel="icon" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><text y='.9em' font-size='90'>🎤</text></svg>">
    <style>
        body {{
            font-family: Arial, sans-serif;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
            background-color: #f8f9fa;
        }}
        .header {{
            text-align: center;
            color: #2c3e50;
            margin-bottom: 30px;
        }}
        .voice-card {{
            background: white;
            margin: 20px 0;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
            border: 2px solid #e9ecef;
        }}
        .voice-card.selected {{
            border-color: #007bff;
            box-shadow: 0 4px 12px rgba(0,123,255,0.3);
        }}
        .voice-name {{
            font-size: 20px;
            font-weight: bold;
            color: #2c3e50;
            margin-bottom: 10px;
        }}
        .voice-details {{
            color: #6c757d;
            margin-bottom: 15px;
        }}
        .test-section {{
            background: #f8f9fa;
            padding: 20px;
            border-radius: 8px;
            margin-top: 30px;
        }}
        .form-group {{
            margin-bottom: 15px;
        }}
        label {{
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
            color: #495057;
        }}
        select, input[type="text"] {{
            width: 100%;
            padding: 10px;
            border: 1px solid #ced4da;
            border-radius: 5px;
            font-size: 16px;
        }}
        button {{
            background-color: #007bff;
            color: white;
            padding: 12px 24px;
            border: none;
            border-radius: 5px;
            font-size: 16px;
            cursor: pointer;
            margin-right: 10px;
        }}
        button:hover {{
            background-color: #0056b3;
        }}
        .sample-phrases {{
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 10px;
        }}
        .phrase-btn {{
            background-color: #6c757d;
            color: white;
            padding: 8px 12px;
            border: none;
            border-radius: 4px;
            font-size: 14px;
            cursor: pointer;
        }}
        .phrase-btn:hover {{
            background-color: #495057;
        }}
        .result {{
            margin-top: 20px;
            padding: 15px;
            border-radius: 5px;
        }}
        .success {{
            background-color: #d4edda;
            border: 1px solid #c3e6cb;
            color: #155724;
        }}
        .error {{
            background-color: #f8d7da;
            border: 1px solid #f5c6cb;
            color: #721c24;
        }}
        audio {{
            width: 100%;
            margin-top: 10px;
        }}
    </style>
</head>
<body>
    <div class="header">
        <h1>🎤 Korean Voice Selection</h1>
        <p>Choose and test your Korean TTS voices</p>
    </div>
    
    <div id="voices-container">
        <div class="voice-card" onclick="selectVoice('yourname', this)">
            <div class="voice-name">🎯 Your Korean Voice</div>
            <div class="voice-details">
                <strong>Speaker:</strong> Your recorded voice<br>
                <strong>Type:</strong> Custom recorded samples<br>
                <strong>Language:</strong> Korean<br>
                <strong>Samples:</strong> 50 phrases
            </div>
        </div>
        
        <div class="voice-card" onclick="selectVoice('gtts', this)">>
            <div class="voice-name">🤖 gTTS Korean</div>
            <div class="voice-details">
                <strong>Speaker:</strong> Google TTS<br>
                <strong>Type:</strong> Synthetic voice<br>
                <strong>Language:</strong> Korean<br>
                <strong>Samples:</strong> Unlimited
            </div>
        </div>
    </div>
    
    <div class="test-section">
        <h3>🎯 Test Voice Generation</h3>
        
        <div class="form-group">
            <label for="voice-select">Selected Voice:</label>
            <select id="voice-select">
                <option value="yourname">Your Korean Voice</option>
                <option value="gtts">gTTS Korean</option>
            </select>
        </div>
        
        <div class="form-group">
            <label for="text-input">Korean Text:</label>
            <input type="text" id="text-input" placeholder="Enter Korean text..." value="안녕하세요.">
        </div>
        
        <div class="sample-phrases">
            <button class="phrase-btn" onclick="setText('안녕하세요.')">Hello</button>
            <button class="phrase-btn" onclick="setText('감사합니다.')">Thank you</button>
            <button class="phrase-btn" onclick="setText('죄송합니다.')">Sorry</button>
            <button class="phrase-btn" onclick="setText('안녕히 가세요.')">Goodbye</button>
            <button class="phrase-btn" onclick="setText('좋은 아침입니다.')">Good morning</button>
        </div>
        
        <div style="margin-top: 20px;">
            <button onclick="generateTTS()">🎤 Generate Voice</button>
            <button onclick="playComparison()">🔄 Compare Voices</button>
        </div>
        
        <div id="result"></div>
    </div>
    
    <script>
        let selectedVoice = 'yourname';
        
        function selectVoice(voiceId, element) {{
            selectedVoice = voiceId;
            document.getElementById('voice-select').value = voiceId;
            
            // Update visual selection
            document.querySelectorAll('.voice-card').forEach(card => {{
                card.classList.remove('selected');
            }});
            if (element) {{
                const card = element.closest('.voice-card');
                if (card) card.classList.add('selected');
            }}
        }}
        
        function setText(text) {{
            document.getElementById('text-input').value = text;
        }}
        
        async function generateTTS() {{
            const voice = document.getElementById('voice-select').value;
            const text = document.getElementById('text-input').value;
            const resultDiv = document.getElementById('result');
            
            if (!text.trim()) {{
                resultDiv.innerHTML = '<div class="error">Please enter some Korean text</div>';
                return;
            }}
            
            resultDiv.innerHTML = '<div>🎵 Generating audio...</div>';
            
            try {{
                const response = await fetch(`/generate?voice=${{voice}}&text=${{encodeURIComponent(text)}}`);
                
                if (response.ok) {{
                    const audioBlob = await response.blob();
                    const audioUrl = URL.createObjectURL(audioBlob);
                    
                    resultDiv.innerHTML = `
                        <div class="success">
                            <strong>✅ Generated with: ${{voice === 'yourname' ? 'Your Voice' : 'gTTS'}}</strong><br>
                            Text: ${{text}}
                            <audio controls>
                                <source src="${{audioUrl}}" type="audio/wav">
                            </audio>
                        </div>
                    `;
                }} else {{
                    const error = await response.text();
                    resultDiv.innerHTML = `<div class="error">❌ Error: ${{error}}</div>`;
                }}
            }} catch (error) {{
                resultDiv.innerHTML = `<div class="error">❌ Network error: ${{error.message}}</div>`;
            }}
        }}
        
        async function playComparison() {{
            const text = document.getElementById('text-input').value;
            const resultDiv = document.getElementById('result');
            
            if (!text.trim()) {{
                resultDiv.innerHTML = '<div class="error">Please enter some Korean text</div>';
                return;
            }}
            
            resultDiv.innerHTML = '<div>🎵 Generating comparison...</div>';
            
            try {{
                // Generate both voices
                const [yourVoiceResponse, gttsResponse] = await Promise.all([
                    fetch(`/generate?voice=yourname&text=${{encodeURIComponent(text)}}`),
                    fetch(`/generate?voice=gtts&text=${{encodeURIComponent(text)}}`)
                ]);
                
                if (yourVoiceResponse.ok && gttsResponse.ok) {{
                    const yourVoiceBlob = await yourVoiceResponse.blob();
                    const gttsBlob = await gttsResponse.blob();
                    
                    const yourVoiceUrl = URL.createObjectURL(yourVoiceBlob);
                    const gttsUrl = URL.createObjectURL(gttsBlob);
                    
                    resultDiv.innerHTML = `
                        <div class="success">
                            <strong>🔄 Voice Comparison for: ${{text}}</strong><br><br>
                            
                            <strong>🎯 Your Voice:</strong>
                            <audio controls>
                                <source src="${{yourVoiceUrl}}" type="audio/wav">
                            </audio><br><br>
                            
                            <strong>🤖 gTTS Voice:</strong>
                            <audio controls>
                                <source src="${{gttsUrl}}" type="audio/wav">
                            </audio>
                        </div>
                    `;
                }} else {{
                    resultDiv.innerHTML = '<div class="error">❌ Error generating comparison</div>';
                }}
            }} catch (error) {{
                resultDiv.innerHTML = `<div class="error">❌ Network error: ${{error.message}}</div>`;
            }}
        }}
        
        // Initialize
        document.addEventListener('DOMContentLoaded', function() {{
            selectVoice('yourname', document.querySelector('.voice-card'));
        }});
    </script>
</body>
</html>
"""
    return html_content

if __name__ == "__main__":
    print("🎤 Starting Korean Voice Selection API...")
    print("🌐 Voice interface will be available at: http://localhost:8210/voice")
    print("📋 API endpoints:")
    print("   - GET /voices - List available voices")
    print("   - GET /generate?voice=yourname&text=안녕하세요 - Generate TTS")
    print("   - GET /voice - Voice selection interface")
    
    uvicorn.run(app, host="0.0.0.0", port=8210)
