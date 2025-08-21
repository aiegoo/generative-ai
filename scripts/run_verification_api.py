#!/usr/bin/env python3
"""
Korean Voice Recording Verification Tool
========================================
Audio quality verification interface with checkmarks and personalized folders
"""

import os
import sys
import json
import uuid
from datetime import datetime
from pathlib import Path
from typing import Optional, List, Dict
import uvicorn
from fastapi import FastAPI, File, UploadFile, HTTPException, Request, Form
from fastapi.responses import FileResponse, JSONResponse, HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.middleware.cors import CORSMiddleware
import aiofiles

# Configuration
AUDIO_API_PORT = int(os.getenv("AUDIO_API_PORT", "8210"))
BASE_DATASETS_DIR = Path("datasets")
MAX_FILE_SIZE = 50 * 1024 * 1024  # 50MB

# Ensure base directory exists
BASE_DATASETS_DIR.mkdir(parents=True, exist_ok=True)

app = FastAPI(
    title="Korean Voice Recording Verification API",
    description="Audio recording verification with quality checks and personalized folders",
    version="2.0.0"
)

# Enable CORS for web interface
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

def get_speaker_dir(speaker_name: str) -> Path:
    """Get or create speaker directory"""
    # Sanitize speaker name for filesystem
    safe_name = "".join(c for c in speaker_name if c.isalnum() or c in ('-', '_')).strip()
    if not safe_name:
        safe_name = "unknown_speaker"
    
    speaker_dir = BASE_DATASETS_DIR / f"speaker_{safe_name}"
    speaker_dir.mkdir(parents=True, exist_ok=True)
    
    # Create subdirectories
    (speaker_dir / "wavs").mkdir(exist_ok=True)
    (speaker_dir / "verified").mkdir(exist_ok=True)
    
    return speaker_dir

@app.get("/", response_class=HTMLResponse)
async def serve_verification_interface():
    """Serve the voice verification interface"""
    html_content = """
    <!DOCTYPE html>
    <html lang="ko">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Korean Voice Verification</title>
        <style>
            body {
                font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
                max-width: 1200px;
                margin: 0 auto;
                padding: 20px;
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                color: white;
                min-height: 100vh;
            }
            .container {
                background: rgba(255, 255, 255, 0.1);
                border-radius: 15px;
                padding: 30px;
                backdrop-filter: blur(10px);
            }
            .title {
                text-align: center;
                margin-bottom: 30px;
                font-size: 2rem;
            }
            .speaker-setup {
                background: rgba(255, 255, 255, 0.2);
                border-radius: 10px;
                padding: 20px;
                margin: 20px 0;
            }
            .verification-grid {
                display: grid;
                grid-template-columns: repeat(auto-fill, minmax(350px, 1fr));
                gap: 15px;
                margin-top: 20px;
            }
            .recording-item {
                background: rgba(255, 255, 255, 0.15);
                border-radius: 10px;
                padding: 15px;
                display: flex;
                flex-direction: column;
                gap: 10px;
            }
            .recording-header {
                display: flex;
                justify-content: space-between;
                align-items: center;
            }
            .filename {
                font-family: monospace;
                background: rgba(0,0,0,0.3);
                padding: 4px 8px;
                border-radius: 4px;
                font-weight: bold;
            }
            .verification-checkbox {
                width: 20px;
                height: 20px;
                accent-color: #4CAF50;
            }
            .korean-text {
                font-size: 1.1rem;
                color: #FFE066;
                font-weight: bold;
                margin: 5px 0;
            }
            .audio-controls {
                display: flex;
                gap: 10px;
                align-items: center;
            }
            .play-btn {
                background: #4CAF50;
                color: white;
                border: none;
                padding: 8px 15px;
                border-radius: 5px;
                cursor: pointer;
                font-size: 0.9rem;
            }
            .play-btn:hover {
                background: #45a049;
            }
            .volume-slider {
                flex: 1;
                height: 5px;
                background: rgba(255,255,255,0.3);
                border-radius: 5px;
                outline: none;
            }
            .progress-section {
                background: rgba(255, 255, 255, 0.2);
                border-radius: 10px;
                padding: 20px;
                margin: 20px 0;
                text-align: center;
            }
            .progress-bar {
                width: 100%;
                height: 20px;
                background: rgba(255,255,255,0.3);
                border-radius: 10px;
                overflow: hidden;
                margin: 10px 0;
            }
            .progress-fill {
                height: 100%;
                background: linear-gradient(90deg, #4CAF50, #45a049);
                transition: width 0.3s ease;
            }
            .btn {
                background: #2196F3;
                color: white;
                border: none;
                padding: 12px 25px;
                border-radius: 8px;
                cursor: pointer;
                font-size: 1rem;
                font-weight: bold;
                margin: 5px;
                transition: all 0.3s ease;
            }
            .btn:hover:not(:disabled) {
                transform: translateY(-2px);
                box-shadow: 0 5px 15px rgba(33, 150, 243, 0.4);
            }
            .btn:disabled {
                background: #666;
                cursor: not-allowed;
                transform: none;
                box-shadow: none;
            }
            .btn-success {
                background: #4CAF50;
            }
            .btn-success:hover:not(:disabled) {
                box-shadow: 0 5px 15px rgba(76, 175, 80, 0.4);
            }
            .form-group {
                margin: 15px 0;
            }
            .form-group label {
                display: block;
                margin-bottom: 5px;
                font-weight: bold;
            }
            .form-group input {
                width: 100%;
                padding: 10px;
                border: none;
                border-radius: 5px;
                font-size: 1rem;
                background: rgba(255,255,255,0.9);
                color: #333;
            }
            .status {
                text-align: center;
                margin: 15px 0;
                font-weight: bold;
                font-size: 1.1rem;
            }
            .verified {
                border-left: 4px solid #4CAF50;
            }
            .unverified {
                border-left: 4px solid #f44336;
            }
        </style>
    </head>
    <body>
        <div class="container">
            <h1 class="title">✅ Korean Voice Verification</h1>
            
            <div class="speaker-setup">
                <h3>👤 Speaker Information</h3>
                <div class="form-group">
                    <label for="speakerName">Speaker Name:</label>
                    <input type="text" id="speakerName" placeholder="Enter your name (e.g., John_Kim)" />
                </div>
                <div class="form-group">
                    <label for="datasetFolder">Current Dataset Folder:</label>
                    <input type="text" id="datasetFolder" readonly placeholder="Will be set based on speaker name" />
                </div>
                <button class="btn" onclick="setupSpeaker()">🔧 Setup Speaker Folder</button>
                <button class="btn" onclick="loadRecordings()">📁 Load Recordings</button>
            </div>
            
            <div class="progress-section">
                <h3>📊 Verification Progress</h3>
                <div class="progress-bar">
                    <div class="progress-fill" id="progressFill" style="width: 0%"></div>
                </div>
                <div id="progressText">0 / 0 recordings verified (0%)</div>
                <button class="btn btn-success" id="exportBtn" onclick="exportVerified()" disabled>
                    📦 Export Verified Recordings
                </button>
            </div>
            
            <div class="status" id="status">Enter speaker name and load recordings to begin verification</div>
            
            <div class="verification-grid" id="verificationGrid">
                <!-- Recordings will be loaded here -->
            </div>
        </div>

        <script>
            let recordings = [];
            let verifiedCount = 0;
            let currentSpeaker = '';
            let apiBaseUrl = 'http://localhost:8210';

            function setupSpeaker() {
                const speakerName = document.getElementById('speakerName').value.trim();
                if (!speakerName) {
                    alert('Please enter a speaker name');
                    return;
                }
                
                currentSpeaker = speakerName;
                const folderName = `datasets/speaker_${speakerName}`;
                document.getElementById('datasetFolder').value = folderName;
                document.getElementById('status').textContent = `Speaker folder set: ${folderName}`;
            }

            async function loadRecordings() {
                if (!currentSpeaker) {
                    alert('Please setup speaker first');
                    return;
                }
                
                try {
                    const response = await fetch(`${apiBaseUrl}/api/v2/recordings/${currentSpeaker}`);
                    if (!response.ok) {
                        throw new Error('Failed to load recordings');
                    }
                    
                    const data = await response.json();
                    recordings = data.recordings;
                    renderRecordings();
                    updateProgress();
                    
                } catch (error) {
                    console.error('Error loading recordings:', error);
                    document.getElementById('status').textContent = 'Error loading recordings. Make sure API server is running.';
                }
            }

            function renderRecordings() {
                const grid = document.getElementById('verificationGrid');
                grid.innerHTML = '';
                
                recordings.forEach((recording, index) => {
                    const item = document.createElement('div');
                    item.className = `recording-item ${recording.verified ? 'verified' : 'unverified'}`;
                    item.innerHTML = `
                        <div class="recording-header">
                            <span class="filename">${recording.filename}</span>
                            <input type="checkbox" class="verification-checkbox" 
                                   ${recording.verified ? 'checked' : ''} 
                                   onchange="toggleVerification(${index})">
                        </div>
                        <div class="korean-text">${recording.korean_text || 'No text available'}</div>
                        <div class="audio-controls">
                            <button class="play-btn" onclick="playRecording('${recording.filename}')">▶️ Play</button>
                            <input type="range" class="volume-slider" min="0" max="100" value="50" 
                                   onchange="setVolume(this.value)">
                        </div>
                        <audio id="audio-${index}" preload="none">
                            <source src="${apiBaseUrl}/api/v2/audio/${currentSpeaker}/${recording.filename}" type="audio/wav">
                        </audio>
                    `;
                    grid.appendChild(item);
                });
            }

            function toggleVerification(index) {
                recordings[index].verified = !recordings[index].verified;
                updateProgress();
                saveVerificationState();
                
                // Update visual feedback
                const item = document.querySelector(`#verificationGrid .recording-item:nth-child(${index + 1})`);
                item.className = `recording-item ${recordings[index].verified ? 'verified' : 'unverified'}`;
            }

            function updateProgress() {
                verifiedCount = recordings.filter(r => r.verified).length;
                const totalCount = recordings.length;
                const percentage = totalCount > 0 ? Math.round((verifiedCount / totalCount) * 100) : 0;
                
                document.getElementById('progressFill').style.width = `${percentage}%`;
                document.getElementById('progressText').textContent = 
                    `${verifiedCount} / ${totalCount} recordings verified (${percentage}%)`;
                
                document.getElementById('exportBtn').disabled = verifiedCount === 0;
            }

            function playRecording(filename) {
                const audio = new Audio(`${apiBaseUrl}/api/v2/audio/${currentSpeaker}/${filename}`);
                audio.volume = document.querySelector('.volume-slider').value / 100;
                audio.play().catch(error => {
                    console.error('Error playing audio:', error);
                    document.getElementById('status').textContent = 'Error playing audio file';
                });
            }

            function setVolume(value) {
                // Set volume for all audio elements
                document.querySelectorAll('audio').forEach(audio => {
                    audio.volume = value / 100;
                });
            }

            async function saveVerificationState() {
                if (!currentSpeaker) return;
                
                try {
                    const response = await fetch(`${apiBaseUrl}/api/v2/verification/${currentSpeaker}`, {
                        method: 'POST',
                        headers: {
                            'Content-Type': 'application/json',
                        },
                        body: JSON.stringify({
                            recordings: recordings,
                            verification_date: new Date().toISOString()
                        })
                    });
                    
                    if (response.ok) {
                        document.getElementById('status').textContent = 'Verification state saved';
                    }
                } catch (error) {
                    console.error('Error saving verification:', error);
                }
            }

            async function exportVerified() {
                if (!currentSpeaker) {
                    alert('Please setup speaker first');
                    return;
                }
                
                try {
                    const response = await fetch(`${apiBaseUrl}/api/v2/export/${currentSpeaker}`, {
                        method: 'POST'
                    });
                    
                    if (response.ok) {
                        const result = await response.json();
                        alert(`Exported ${result.exported_count} verified recordings to verified folder`);
                        document.getElementById('status').textContent = 
                            `Successfully exported ${result.exported_count} verified recordings`;
                    } else {
                        throw new Error('Export failed');
                    }
                } catch (error) {
                    console.error('Error exporting:', error);
                    alert('Export failed. Check console for details.');
                }
            }

            // Auto-save verification state every 30 seconds
            setInterval(saveVerificationState, 30000);
        </script>
    </body>
    </html>
    """
    return HTMLResponse(content=html_content)

@app.get("/api/v2/recordings/{speaker_name}")
async def list_speaker_recordings(speaker_name: str):
    """List all recordings for a specific speaker"""
    try:
        speaker_dir = get_speaker_dir(speaker_name)
        wavs_dir = speaker_dir / "wavs"
        
        if not wavs_dir.exists():
            return {"recordings": [], "speaker": speaker_name, "message": "No recordings found"}
        
        recordings = []
        
        # Load metadata if exists
        metadata_file = speaker_dir / "metadata.json"
        metadata_map = {}
        if metadata_file.exists():
            async with aiofiles.open(metadata_file, "r", encoding="utf-8") as f:
                content = await f.read()
                if content.strip():
                    metadata_list = json.loads(content)
                    metadata_map = {item["filename"]: item for item in metadata_list}
        
        # Load verification state if exists
        verification_file = speaker_dir / "verification.json"
        verification_map = {}
        if verification_file.exists():
            async with aiofiles.open(verification_file, "r", encoding="utf-8") as f:
                content = await f.read()
                if content.strip():
                    verification_data = json.loads(content)
                    verification_map = {item["filename"]: item.get("verified", False) 
                                      for item in verification_data.get("recordings", [])}
        
        # Get all WAV files
        for wav_file in sorted(wavs_dir.glob("*.wav")):
            metadata = metadata_map.get(wav_file.name, {})
            recording = {
                "filename": wav_file.name,
                "path": str(wav_file),
                "size": wav_file.stat().st_size,
                "created": datetime.fromtimestamp(wav_file.stat().st_ctime).isoformat(),
                "korean_text": metadata.get("korean_text", ""),
                "verified": verification_map.get(wav_file.name, False)
            }
            recordings.append(recording)
        
        return {
            "recordings": recordings,
            "speaker": speaker_name,
            "speaker_dir": str(speaker_dir),
            "total_count": len(recordings),
            "verified_count": sum(1 for r in recordings if r["verified"])
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to list recordings: {str(e)}")

@app.get("/api/v2/audio/{speaker_name}/{filename}")
async def serve_audio(speaker_name: str, filename: str):
    """Serve audio file for playback"""
    try:
        speaker_dir = get_speaker_dir(speaker_name)
        file_path = speaker_dir / "wavs" / filename
        
        if not file_path.exists():
            raise HTTPException(status_code=404, detail="Audio file not found")
        
        return FileResponse(
            path=str(file_path),
            filename=filename,
            media_type="audio/wav"
        )
        
    except FileNotFoundError:
        raise HTTPException(status_code=404, detail="Audio file not found")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to serve audio: {str(e)}")

@app.post("/api/v2/verification/{speaker_name}")
async def save_verification_state(speaker_name: str, request: Request):
    """Save verification state for speaker"""
    try:
        data = await request.json()
        speaker_dir = get_speaker_dir(speaker_name)
        verification_file = speaker_dir / "verification.json"
        
        async with aiofiles.open(verification_file, "w", encoding="utf-8") as f:
            await f.write(json.dumps(data, indent=2, ensure_ascii=False))
        
        return {"success": True, "message": "Verification state saved"}
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to save verification: {str(e)}")

@app.post("/api/v2/export/{speaker_name}")
async def export_verified_recordings(speaker_name: str):
    """Export verified recordings to verified folder"""
    try:
        speaker_dir = get_speaker_dir(speaker_name)
        wavs_dir = speaker_dir / "wavs"
        verified_dir = speaker_dir / "verified"
        verification_file = speaker_dir / "verification.json"
        
        if not verification_file.exists():
            raise HTTPException(status_code=404, detail="No verification data found")
        
        # Load verification data
        async with aiofiles.open(verification_file, "r", encoding="utf-8") as f:
            content = await f.read()
            verification_data = json.loads(content)
        
        exported_count = 0
        verified_metadata = []
        
        for recording in verification_data.get("recordings", []):
            if recording.get("verified", False):
                filename = recording["filename"]
                source_path = wavs_dir / filename
                dest_path = verified_dir / filename
                
                if source_path.exists():
                    # Copy file to verified folder
                    import shutil
                    shutil.copy2(source_path, dest_path)
                    exported_count += 1
                    
                    # Add to verified metadata
                    verified_metadata.append({
                        "filename": filename,
                        "korean_text": recording.get("korean_text", ""),
                        "verified_date": datetime.now().isoformat(),
                        "original_path": str(source_path)
                    })
        
        # Save verified metadata
        verified_metadata_file = verified_dir / "verified_metadata.json"
        async with aiofiles.open(verified_metadata_file, "w", encoding="utf-8") as f:
            await f.write(json.dumps(verified_metadata, indent=2, ensure_ascii=False))
        
        return {
            "success": True,
            "exported_count": exported_count,
            "verified_dir": str(verified_dir),
            "message": f"Exported {exported_count} verified recordings"
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Export failed: {str(e)}")

@app.get("/api/v2/speakers")
async def list_speakers():
    """List all available speakers"""
    try:
        speakers = []
        for speaker_dir in BASE_DATASETS_DIR.glob("speaker_*"):
            if speaker_dir.is_dir():
                speaker_name = speaker_dir.name.replace("speaker_", "")
                wavs_dir = speaker_dir / "wavs"
                verified_dir = speaker_dir / "verified"
                
                recording_count = len(list(wavs_dir.glob("*.wav"))) if wavs_dir.exists() else 0
                verified_count = len(list(verified_dir.glob("*.wav"))) if verified_dir.exists() else 0
                
                speakers.append({
                    "name": speaker_name,
                    "dir": str(speaker_dir),
                    "recording_count": recording_count,
                    "verified_count": verified_count,
                    "created": datetime.fromtimestamp(speaker_dir.stat().st_ctime).isoformat()
                })
        
        return {"speakers": speakers, "total_speakers": len(speakers)}
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to list speakers: {str(e)}")

if __name__ == "__main__":
    print(f"🚀 Starting Korean Voice Verification API on port {AUDIO_API_PORT}")
    print(f"📁 Base datasets directory: {BASE_DATASETS_DIR}")
    print(f"🌐 Verification URL: http://localhost:{AUDIO_API_PORT}")
    print(f"📊 API docs: http://localhost:{AUDIO_API_PORT}/docs")
    
    uvicorn.run(
        app,
        host="0.0.0.0",
        port=AUDIO_API_PORT,
        reload=True
    )
