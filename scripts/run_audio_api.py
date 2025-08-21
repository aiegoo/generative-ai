#!/usr/bin/env python3
"""
Korean TTS Audio API Server
==========================
FastAPI service providing TTS, STT, and file upload/download capabilities
"""

import os
import sys
import json
import uuid
import shutil
from datetime import datetime
from pathlib import Path
from typing import Optional, List
import uvicorn
from fastapi import FastAPI, File, UploadFile, HTTPException, Request
from fastapi.responses import FileResponse, JSONResponse, HTMLResponse
from fastapi.staticfiles import StaticFiles
from fastapi.middleware.cors import CORSMiddleware
import aiofiles

# Configuration
AUDIO_API_PORT = int(os.getenv("AUDIO_API_PORT", "8210"))
UPLOAD_DIR = Path("datasets/speaker_001_yourname/wavs")
RECORDINGS_DIR = Path("recordings")
MAX_FILE_SIZE = 50 * 1024 * 1024  # 50MB

# Ensure directories exist
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)
RECORDINGS_DIR.mkdir(parents=True, exist_ok=True)

app = FastAPI(
    title="Korean TTS Audio API",
    description="Audio recording, upload, and TTS API for Korean voice dataset collection",
    version="1.0.0"
)

# Enable CORS for web interface
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Serve static files (integrated voice recording interface)
if Path("integrated_voice_recording.html").exists():
    @app.get("/", response_class=HTMLResponse)
    async def serve_interface():
        """Serve the integrated voice recording interface"""
        async with aiofiles.open("integrated_voice_recording.html", "r", encoding="utf-8") as f:
            content = await f.read()
        return HTMLResponse(content=content)

@app.get("/api/v1/health")
async def health_check():
    """Health check endpoint"""
    return {"status": "healthy", "timestamp": datetime.now().isoformat()}

@app.get("/api/v1/tts/ping")
async def tts_ping():
    """TTS service ping endpoint"""
    return {"status": "ready", "service": "korean-tts"}

@app.post("/api/v1/upload/recording")
async def upload_recording(
    file: UploadFile = File(...),
    phrase_number: Optional[str] = None,
    korean_text: Optional[str] = None,
    speaker_name: Optional[str] = None
):
    """
    Upload a voice recording file with optional speaker name
    
    Args:
        file: Audio file (WAV, WebM, MP3)
        phrase_number: Optional phrase number (e.g., "0001")
        korean_text: Optional Korean text that was recorded
        speaker_name: Optional speaker name for personalized folders
    """
    try:
        # Validate file size
        contents = await file.read()
        if len(contents) > MAX_FILE_SIZE:
            raise HTTPException(status_code=413, detail="File too large")
        
        # Determine upload directory
        if speaker_name:
            # Sanitize speaker name for filesystem
            safe_name = "".join(c for c in speaker_name if c.isalnum() or c in ('-', '_')).strip()
            if not safe_name:
                safe_name = "unknown_speaker"
            upload_dir = Path(f"datasets/speaker_{safe_name}/wavs")
        else:
            upload_dir = UPLOAD_DIR
        
        upload_dir.mkdir(parents=True, exist_ok=True)
        
        # Generate filename
        if phrase_number:
            filename = f"{phrase_number.zfill(4)}.wav"
        else:
            # Generate unique filename with timestamp
            timestamp = datetime.now().strftime("%Y%m%d_%H%M%S")
            filename = f"recording_{timestamp}_{uuid.uuid4().hex[:8]}.wav"
        
        # Save to upload directory
        file_path = upload_dir / filename
        
        async with aiofiles.open(file_path, "wb") as f:
            await f.write(contents)
        
        # Create metadata entry
        metadata = {
            "filename": filename,
            "korean_text": korean_text,
            "speaker_name": speaker_name,
            "upload_time": datetime.now().isoformat(),
            "file_size": len(contents),
            "original_filename": file.filename
        }
        
        # Save metadata
        metadata_file = upload_dir.parent / "metadata.json"
        existing_metadata = []
        
        if metadata_file.exists():
            async with aiofiles.open(metadata_file, "r", encoding="utf-8") as f:
                content = await f.read()
                if content.strip():
                    existing_metadata = json.loads(content)
        
        existing_metadata.append(metadata)
        
        async with aiofiles.open(metadata_file, "w", encoding="utf-8") as f:
            await f.write(json.dumps(existing_metadata, indent=2, ensure_ascii=False))
        
        return {
            "success": True,
            "filename": filename,
            "file_path": str(file_path),
            "upload_dir": str(upload_dir),
            "metadata": metadata
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Upload failed: {str(e)}")

@app.get("/api/v1/recordings")
async def list_recordings():
    """List all uploaded recordings"""
    try:
        recordings = []
        
        # Get all WAV files in upload directory
        for wav_file in UPLOAD_DIR.glob("*.wav"):
            recordings.append({
                "filename": wav_file.name,
                "path": str(wav_file),
                "size": wav_file.stat().st_size,
                "created": datetime.fromtimestamp(wav_file.stat().st_ctime).isoformat()
            })
        
        # Sort by filename
        recordings.sort(key=lambda x: x["filename"])
        
        return {
            "recordings": recordings,
            "count": len(recordings),
            "upload_dir": str(UPLOAD_DIR)
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to list recordings: {str(e)}")

@app.get("/api/v1/download/{filename}")
async def download_recording(filename: str):
    """Download a specific recording file"""
    try:
        file_path = UPLOAD_DIR / filename
        
        if not file_path.exists():
            raise HTTPException(status_code=404, detail="File not found")
        
        return FileResponse(
            path=str(file_path),
            filename=filename,
            media_type="audio/wav"
        )
        
    except FileNotFoundError:
        raise HTTPException(status_code=404, detail="File not found")
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Download failed: {str(e)}")

@app.delete("/api/v1/recordings/{filename}")
async def delete_recording(filename: str):
    """Delete a specific recording file"""
    try:
        file_path = UPLOAD_DIR / filename
        
        if not file_path.exists():
            raise HTTPException(status_code=404, detail="File not found")
        
        file_path.unlink()
        
        return {"success": True, "message": f"File {filename} deleted"}
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Delete failed: {str(e)}")

@app.post("/api/v1/tts")
async def text_to_speech(request: Request):
    """
    Text-to-Speech endpoint (placeholder implementation)
    """
    try:
        data = await request.json()
        text = data.get("text", "")
        
        # Placeholder response - would integrate with actual TTS engine
        return {
            "success": True,
            "text": text,
            "audio_url": "/api/v1/placeholder_audio.wav",
            "engine": "placeholder",
            "cache_hit": False
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"TTS failed: {str(e)}")

@app.post("/api/v1/stt")
async def speech_to_text(audio_file: UploadFile = File(...)):
    """
    Speech-to-Text endpoint (placeholder implementation)
    """
    try:
        contents = await audio_file.read()
        
        # Placeholder response - would integrate with actual STT engine
        return {
            "success": True,
            "text": "placeholder transcription",
            "confidence": 0.95,
            "engine": "placeholder"
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"STT failed: {str(e)}")

@app.get("/api/v1/status")
async def get_status():
    """Get API status and statistics"""
    try:
        # Count recordings
        recording_count = len(list(UPLOAD_DIR.glob("*.wav")))
        
        # Get total size
        total_size = sum(f.stat().st_size for f in UPLOAD_DIR.glob("*.wav"))
        
        return {
            "status": "running",
            "upload_dir": str(UPLOAD_DIR),
            "recording_count": recording_count,
            "total_size_bytes": total_size,
            "total_size_mb": round(total_size / (1024 * 1024), 2),
            "max_file_size_mb": MAX_FILE_SIZE // (1024 * 1024),
            "port": AUDIO_API_PORT
        }
        
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Status check failed: {str(e)}")

if __name__ == "__main__":
    print(f"🚀 Starting Korean TTS Audio API on port {AUDIO_API_PORT}")
    print(f"📁 Upload directory: {UPLOAD_DIR}")
    print(f"🌐 Interface URL: http://localhost:{AUDIO_API_PORT}")
    print(f"📊 API docs: http://localhost:{AUDIO_API_PORT}/docs")
    
    uvicorn.run(
        app,
        host="0.0.0.0",
        port=AUDIO_API_PORT,
        reload=True
    )
