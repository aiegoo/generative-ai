#!/usr/bin/env python3
"""
Simple Training Progress Monitor
===============================
Shows training progress and lets you test gTTS while training continues
"""

from fastapi import FastAPI, HTTPException, Query
from fastapi.responses import FileResponse, HTMLResponse
import subprocess
import tempfile
from pathlib import Path
import uvicorn
from gtts import gTTS
import time

app = FastAPI(title="Training Progress Monitor", description="Monitor Korean TTS Training Progress")

# Configuration
BASE_DIR = Path(__file__).parent
VOICE_SAMPLES_DIR = BASE_DIR / "progress_samples"
VOICE_SAMPLES_DIR.mkdir(exist_ok=True)

class TrainingProgressAPI:
    def __init__(self):
        self.get_training_status()
        
    def get_training_status(self):
        """Get current training progress"""
        try:
            # Check checkpoints
            result = subprocess.run([
                'docker', 'exec', 'textymcspeechy-piper', 
                'ls', '-t', '/app/tts_dojo/tony_korean_voice_dojo/training_folder/lightning_logs/version_1/checkpoints/'
            ], capture_output=True, text=True, check=True)
            
            checkpoints = result.stdout.strip().split('\n')
            if checkpoints and checkpoints[0]:
                self.latest_checkpoint = checkpoints[0]
                # Extract epoch number
                if 'epoch=' in self.latest_checkpoint:
                    self.current_epoch = int(self.latest_checkpoint.split('epoch=')[1].split('-')[0])
                else:
                    self.current_epoch = "Unknown"
            else:
                self.latest_checkpoint = None
                self.current_epoch = "No checkpoints"
                
            # Check if training is running
            ps_result = subprocess.run([
                'docker', 'exec', 'textymcspeechy-piper', 
                'ps', 'aux'
            ], capture_output=True, text=True, check=True)
            
            self.training_running = 'piper_train' in ps_result.stdout
            
        except Exception as e:
            print(f"❌ Error checking training status: {e}")
            self.latest_checkpoint = None
            self.current_epoch = "Error"
            self.training_running = False
    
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

progress_api = TrainingProgressAPI()

@app.get("/")
async def root():
    """Root endpoint with training status"""
    progress_api.get_training_status()
    return {
        "message": "Korean TTS Training Progress Monitor",
        "current_epoch": progress_api.current_epoch,
        "latest_checkpoint": progress_api.latest_checkpoint,
        "training_running": progress_api.training_running,
        "endpoints": {
            "status": "/status - Training status",
            "generate": "/generate?text=안녕하세요 - Generate with gTTS",
            "monitor": "/monitor - Training monitor interface"
        }
    }

@app.get("/status")
async def training_status():
    """Get current training status"""
    progress_api.get_training_status()
    return {
        "current_epoch": progress_api.current_epoch,
        "latest_checkpoint": progress_api.latest_checkpoint,
        "training_running": progress_api.training_running,
        "recommendations": {
            "stop_at_100": "Basic voice quality",
            "stop_at_200": "Good voice quality", 
            "stop_at_500": "High voice quality",
            "current_status": f"Epoch {progress_api.current_epoch}" if isinstance(progress_api.current_epoch, int) else "Training status unknown"
        }
    }

@app.get("/generate")
async def generate_tts(
    text: str = Query(..., description="Korean text to synthesize with gTTS")
):
    """Generate TTS audio with gTTS for comparison"""
    audio_file = progress_api.generate_with_gtts(text)
    return FileResponse(
        audio_file,
        media_type="audio/wav",
        filename=f"gtts_{hash(text)}.wav"
    )

@app.get("/monitor", response_class=HTMLResponse)
async def monitor_interface():
    """Training progress monitoring interface"""
    progress_api.get_training_status()
    
    epoch_status = f"Epoch {progress_api.current_epoch}" if isinstance(progress_api.current_epoch, int) else progress_api.current_epoch
    training_status = "🟢 Running" if progress_api.training_running else "🔴 Stopped"
    checkpoint_name = progress_api.latest_checkpoint if progress_api.latest_checkpoint else "None"
    
    # Recommendations based on epoch
    if isinstance(progress_api.current_epoch, int):
        if progress_api.current_epoch < 100:
            recommendation = "🚀 Training in progress - voice still developing"
            action = "Continue training (basic voice at ~100 epochs)"
        elif progress_api.current_epoch < 200:
            recommendation = "✅ Good progress - voice should be usable"
            action = "Consider testing at epoch 200 for good quality"
        elif progress_api.current_epoch < 500:
            recommendation = "🎯 Excellent progress - high quality voice"
            action = "Voice should be very good - can stop anytime"
        else:
            recommendation = "🏆 Outstanding progress - professional quality"
            action = "Diminishing returns - recommend stopping"
    else:
        recommendation = "❓ Cannot determine training progress"
        action = "Check training logs"
    
    html_content = f"""
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Korean TTS Training Monitor</title>
    <meta http-equiv="refresh" content="30">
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
        .status-card {{
            background: white;
            padding: 25px;
            border-radius: 10px;
            margin-bottom: 20px;
            box-shadow: 0 4px 6px rgba(0,0,0,0.1);
        }}
        .progress-info {{
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 20px;
            margin-bottom: 20px;
        }}
        .info-item {{
            background: #f8f9fa;
            padding: 15px;
            border-radius: 8px;
            border-left: 4px solid #007bff;
        }}
        .recommendation {{
            background: #e7f3ff;
            border: 1px solid #b3d9ff;
            padding: 20px;
            border-radius: 10px;
            margin: 20px 0;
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
        input {{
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
        .stop-btn {{
            background-color: #dc3545;
        }}
        .stop-btn:hover {{
            background-color: #c82333;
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
        .auto-refresh {{
            text-align: center;
            color: #6c757d;
            font-size: 14px;
            margin-top: 20px;
        }}
    </style>
</head>
<body>
    <div class="header">
        <h1>🎯 Korean TTS Training Monitor</h1>
        <p>Monitor your voice training progress in real-time</p>
    </div>
    
    <div class="status-card">
        <h3>📊 Current Training Status</h3>
        <div class="progress-info">
            <div class="info-item">
                <strong>Progress:</strong> {epoch_status}
            </div>
            <div class="info-item">
                <strong>Status:</strong> {training_status}
            </div>
            <div class="info-item">
                <strong>Checkpoint:</strong> {checkpoint_name}
            </div>
            <div class="info-item">
                <strong>Container:</strong> textymcspeechy-piper
            </div>
        </div>
        
        <div class="recommendation">
            <h4>💡 Recommendation</h4>
            <p><strong>{recommendation}</strong></p>
            <p>📋 Action: {action}</p>
        </div>
    </div>
    
    <div class="test-section">
        <h3>🎤 Test Reference Voice (gTTS)</h3>
        <p>While training continues, test how Korean TTS should sound:</p>
        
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
            <button onclick="generateGTTS()">🤖 Generate gTTS Korean</button>
            <button onclick="refreshStatus()">🔄 Refresh Status</button>
            <button class="stop-btn" onclick="showStopInstructions()">⏹️ Stop Training</button>
        </div>
        
        <div id="result"></div>
        <div id="stop-instructions" style="display: none;" class="recommendation">
            <h4>⏹️ How to Stop Training</h4>
            <p><strong>Option 1 (Recommended):</strong></p>
            <code>docker exec textymcspeechy-piper pkill -f piper_train</code>
            <p><strong>Option 2 (Full stop):</strong></p>
            <code>docker stop textymcspeechy-piper</code>
            <p><em>Your checkpoints will be saved and you can export them later!</em></p>
        </div>
    </div>
    
    <div class="auto-refresh">
        🔄 This page automatically refreshes every 30 seconds
    </div>
    
    <script>
        function setText(text) {{
            document.getElementById('text-input').value = text;
        }}
        
        async function generateGTTS() {{
            const text = document.getElementById('text-input').value;
            const resultDiv = document.getElementById('result');
            
            if (!text.trim()) {{
                resultDiv.innerHTML = '<div class="error">Please enter some Korean text</div>';
                return;
            }}
            
            resultDiv.innerHTML = '<div>🤖 Generating gTTS reference...</div>';
            
            try {{
                const response = await fetch(`/generate?text=${{encodeURIComponent(text)}}`);
                
                if (response.ok) {{
                    const audioBlob = await response.blob();
                    const audioUrl = URL.createObjectURL(audioBlob);
                    
                    resultDiv.innerHTML = `
                        <div class="success result">
                            <strong>🤖 gTTS Korean Reference</strong><br>
                            Text: ${{text}}<br>
                            <audio controls>
                                <source src="${{audioUrl}}" type="audio/wav">
                            </audio>
                            <p><em>This is how your trained voice should sound like</em></p>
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
        
        function refreshStatus() {{
            window.location.reload();
        }}
        
        function showStopInstructions() {{
            const instructions = document.getElementById('stop-instructions');
            instructions.style.display = instructions.style.display === 'none' ? 'block' : 'none';
        }}
    </script>
</body>
</html>
    """
    return html_content

if __name__ == "__main__":
    print("🎯 Starting Training Progress Monitor...")
    print(f"📊 Current epoch: {progress_api.current_epoch}")
    print(f"🔄 Training running: {progress_api.training_running}")
    print("🌐 Monitor interface: http://localhost:8212/monitor")
    uvicorn.run(app, host="0.0.0.0", port=8212)
