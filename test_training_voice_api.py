#!/usr/bin/env python3
"""
Training Voice Test API
======================
Tests your current training checkpoints vs gTTS
"""

from fastapi import FastAPI, HTTPException, Query
from fastapi.responses import FileResponse, HTMLResponse
import subprocess
import tempfile
from pathlib import Path
import uvicorn
from gtts import gTTS

app = FastAPI(title="Training Voice Test API", description="Test Current Training Progress")

# Configuration
BASE_DIR = Path(__file__).parent
TRAINING_DIR = Path("/app/tts_dojo/tony_korean_voice_dojo/training_folder")
VOICE_SAMPLES_DIR = BASE_DIR / "training_voice_samples"
VOICE_SAMPLES_DIR.mkdir(exist_ok=True)

class TrainingVoiceAPI:
    def __init__(self):
        self.latest_checkpoint = self.find_latest_checkpoint()
        
    def find_latest_checkpoint(self):
        """Find the latest training checkpoint"""
        try:
            # Check if we can access the training directory via Docker
            result = subprocess.run([
                'docker', 'exec', 'textymcspeechy-piper', 
                'ls', '-t', '/app/tts_dojo/tony_korean_voice_dojo/training_folder/lightning_logs/version_1/checkpoints/'
            ], capture_output=True, text=True, check=True)
            
            checkpoints = result.stdout.strip().split('\n')
            if checkpoints and checkpoints[0]:
                latest = checkpoints[0]
                print(f"🎯 Found latest checkpoint: {latest}")
                return f"/app/tts_dojo/tony_korean_voice_dojo/training_folder/lightning_logs/version_1/checkpoints/{latest}"
            else:
                print("❌ No checkpoints found")
                return None
                
        except Exception as e:
            print(f"❌ Error finding checkpoints: {e}")
            return None
    
    def generate_with_training_voice(self, text: str):
        """Generate TTS using current training checkpoint"""
        try:
            if not self.latest_checkpoint:
                raise HTTPException(status_code=500, detail="No training checkpoint available")
            
            # Create output file
            output_file = VOICE_SAMPLES_DIR / f"training_voice_{hash(text)}.wav"
            
            # Use Docker to run Piper with the current checkpoint
            cmd = [
                'docker', 'exec', 'textymcspeechy-piper',
                'bash', '-c', 
                f'cd /app/piper && echo "{text}" | '
                f'python -m piper --model {self.latest_checkpoint} '
                f'--output_file /tmp/training_output.wav && '
                f'cat /tmp/training_output.wav'
            ]
            
            # Run the command and capture audio output
            result = subprocess.run(cmd, capture_output=True, check=True)
            
            # Write the audio data to file
            with open(output_file, 'wb') as f:
                f.write(result.stdout)
            
            return str(output_file)
            
        except subprocess.CalledProcessError as e:
            print(f"❌ Piper generation failed: {e}")
            print(f"❌ Error output: {e.stderr.decode() if e.stderr else 'No error output'}")
            raise HTTPException(status_code=500, detail=f"Training voice generation failed: {e}")
        except Exception as e:
            print(f"❌ Generation error: {e}")
            raise HTTPException(status_code=500, detail=f"Voice generation failed: {str(e)}")
    
    def generate_with_gtts(self, text: str):
        """Generate TTS using gTTS for comparison"""
        try:
            with tempfile.NamedTemporaryFile(suffix='.mp3', delete=False) as temp_mp3:
                tts = gTTS(text=text, lang='ko')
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

voice_api = TrainingVoiceAPI()

@app.get("/")
async def root():
    """Root endpoint with API information"""
    return {
        "message": "Training Voice Test API",
        "latest_checkpoint": voice_api.latest_checkpoint,
        "endpoints": {
            "generate": "/generate?voice=training&text=안녕하세요 - Generate with training checkpoint",
            "compare": "/generate?voice=gtts&text=안녕하세요 - Generate with gTTS",
            "interface": "/test - Voice testing interface"
        }
    }

@app.get("/generate")
async def generate_tts(
    voice: str = Query(..., description="Voice type (training or gtts)"),
    text: str = Query(..., description="Korean text to synthesize")
):
    """Generate TTS audio with selected voice"""
    
    if voice == "training":
        audio_file = voice_api.generate_with_training_voice(text)
    elif voice == "gtts":
        audio_file = voice_api.generate_with_gtts(text)
    else:
        raise HTTPException(status_code=400, detail="Voice must be 'training' or 'gtts'")
    
    return FileResponse(
        audio_file,
        media_type="audio/wav",
        filename=f"{voice}_{hash(text)}.wav"
    )

@app.get("/test", response_class=HTMLResponse)
async def test_interface():
    """Training voice testing interface"""
    checkpoint_status = "✅ Available" if voice_api.latest_checkpoint else "❌ Not Found"
    checkpoint_name = voice_api.latest_checkpoint.split('/')[-1] if voice_api.latest_checkpoint else "None"
    
    html_content = f"""
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Training Voice Test</title>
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
        .status {{
            background: white;
            padding: 20px;
            border-radius: 10px;
            margin-bottom: 20px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }}
        .test-section {{
            background: white;
            padding: 25px;
            border-radius: 10px;
            box-shadow: 0 2px 4px rgba(0,0,0,0.1);
        }}
        .form-group {{
            margin-bottom: 15px;
        }}
        label {{
            display: block;
            margin-bottom: 5px;
            font-weight: bold;
        }}
        input, select {{
            width: 100%;
            padding: 10px;
            border: 1px solid #ddd;
            border-radius: 5px;
            font-size: 16px;
        }}
        button {{
            background-color: #007bff;
            color: white;
            padding: 12px 24px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 16px;
            margin: 5px;
        }}
        button:hover {{
            background-color: #0056b3;
        }}
        .phrase-btn {{
            background-color: #28a745;
            padding: 8px 16px;
            font-size: 14px;
        }}
        .phrase-btn:hover {{
            background-color: #1e7e34;
        }}
        .result {{
            margin-top: 20px;
            padding: 15px;
            border-radius: 5px;
        }}
        .success {{
            background-color: #d4edda;
            border: 1px solid #c3e6cb;
        }}
        .error {{
            background-color: #f8d7da;
            border: 1px solid #f5c6cb;
        }}
        audio {{
            width: 100%;
            margin: 10px 0;
        }}
    </style>
</head>
<body>
    <div class="header">
        <h1>🎯 Training Voice Test</h1>
        <p>Test your current training progress vs gTTS</p>
    </div>
    
    <div class="status">
        <h3>📊 Training Status</h3>
        <p><strong>Checkpoint:</strong> {checkpoint_status}</p>
        <p><strong>Model:</strong> {checkpoint_name}</p>
        <p><strong>Container:</strong> textymcspeechy-piper</p>
    </div>
    
    <div class="test-section">
        <h3>🎤 Voice Testing</h3>
        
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
            <button class="phrase-btn" onclick="setText('저는 한국어를 배우고 있습니다.')">I am learning Korean</button>
        </div>
        
        <div style="margin-top: 20px;">
            <button onclick="generateTraining()">🎯 Test Training Voice</button>
            <button onclick="generateGTTS()">🤖 Test gTTS Voice</button>
            <button onclick="compareVoices()">🔄 Compare Both</button>
        </div>
        
        <div id="result"></div>
    </div>
    
    <script>
        function setText(text) {{
            document.getElementById('text-input').value = text;
        }}
        
        async function generateTraining() {{
            const text = document.getElementById('text-input').value;
            const resultDiv = document.getElementById('result');
            
            if (!text.trim()) {{
                resultDiv.innerHTML = '<div class="error">Please enter some Korean text</div>';
                return;
            }}
            
            resultDiv.innerHTML = '<div>🎯 Generating with training voice...</div>';
            
            try {{
                const response = await fetch(`/generate?voice=training&text=${{encodeURIComponent(text)}}`);
                
                if (response.ok) {{
                    const audioBlob = await response.blob();
                    const audioUrl = URL.createObjectURL(audioBlob);
                    
                    resultDiv.innerHTML = `
                        <div class="success result">
                            <strong>🎯 Training Voice Result</strong><br>
                            Text: ${{text}}<br>
                            <audio controls>
                                <source src="${{audioUrl}}" type="audio/wav">
                            </audio>
                        </div>
                    `;
                }} else {{
                    const error = await response.text();
                    resultDiv.innerHTML = `<div class="error result">❌ Training voice error: ${{error}}</div>`;
                }}
            }} catch (error) {{
                resultDiv.innerHTML = `<div class="error result">❌ Network error: ${{error.message}}</div>`;
            }}
        }}
        
        async function generateGTTS() {{
            const text = document.getElementById('text-input').value;
            const resultDiv = document.getElementById('result');
            
            if (!text.trim()) {{
                resultDiv.innerHTML = '<div class="error">Please enter some Korean text</div>';
                return;
            }}
            
            resultDiv.innerHTML = '<div>🤖 Generating with gTTS...</div>';
            
            try {{
                const response = await fetch(`/generate?voice=gtts&text=${{encodeURIComponent(text)}}`);
                
                if (response.ok) {{
                    const audioBlob = await response.blob();
                    const audioUrl = URL.createObjectURL(audioBlob);
                    
                    resultDiv.innerHTML = `
                        <div class="success result">
                            <strong>🤖 gTTS Voice Result</strong><br>
                            Text: ${{text}}<br>
                            <audio controls>
                                <source src="${{audioUrl}}" type="audio/wav">
                            </audio>
                        </div>
                    `;
                }} else {{
                    const error = await response.text();
                    resultDiv.innerHTML = `<div class="error result">❌ gTTS error: ${{error}}</div>`;
                }}
            }} catch (error) {{
                resultDiv.innerHTML = `<div class="error result">❌ Network error: ${{error.message}}</div>`;
            }}
        }}
        
        async function compareVoices() {{
            const text = document.getElementById('text-input').value;
            const resultDiv = document.getElementById('result');
            
            if (!text.trim()) {{
                resultDiv.innerHTML = '<div class="error">Please enter some Korean text</div>';
                return;
            }}
            
            resultDiv.innerHTML = '<div>🔄 Generating comparison...</div>';
            
            try {{
                const [trainingResponse, gttsResponse] = await Promise.all([
                    fetch(`/generate?voice=training&text=${{encodeURIComponent(text)}}`),
                    fetch(`/generate?voice=gtts&text=${{encodeURIComponent(text)}}`)
                ]);
                
                if (trainingResponse.ok && gttsResponse.ok) {{
                    const trainingBlob = await trainingResponse.blob();
                    const gttsBlob = await gttsResponse.blob();
                    
                    const trainingUrl = URL.createObjectURL(trainingBlob);
                    const gttsUrl = URL.createObjectURL(gttsBlob);
                    
                    resultDiv.innerHTML = `
                        <div class="success result">
                            <strong>🔄 Voice Comparison: ${{text}}</strong><br><br>
                            
                            <strong>🎯 Your Training Voice:</strong><br>
                            <audio controls>
                                <source src="${{trainingUrl}}" type="audio/wav">
                            </audio><br><br>
                            
                            <strong>🤖 gTTS Reference:</strong><br>
                            <audio controls>
                                <source src="${{gttsUrl}}" type="audio/wav">
                            </audio>
                        </div>
                    `;
                }} else {{
                    let errorMsg = "Comparison failed: ";
                    if (!trainingResponse.ok) errorMsg += "Training voice error. ";
                    if (!gttsResponse.ok) errorMsg += "gTTS error.";
                    resultDiv.innerHTML = `<div class="error result">❌ ${{errorMsg}}</div>`;
                }}
            }} catch (error) {{
                resultDiv.innerHTML = `<div class="error result">❌ Network error: ${{error.message}}</div>`;
            }}
        }}
    </script>
</body>
</html>
    """
    return html_content

if __name__ == "__main__":
    print("🎯 Starting Training Voice Test API...")
    print("🔍 Looking for latest checkpoint...")
    
    if voice_api.latest_checkpoint:
        print(f"✅ Found checkpoint: {voice_api.latest_checkpoint}")
    else:
        print("❌ No checkpoint found - make sure training is running")
    
    print("🌐 Training test interface: http://localhost:8211/test")
    uvicorn.run(app, host="0.0.0.0", port=8211)
