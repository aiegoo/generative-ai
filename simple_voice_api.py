#!/usr/bin/env python3

from fastapi import FastAPI, HTTPException
from fastapi.responses import FileResponse
from fastapi.middleware.cors import CORSMiddleware
import uvicorn
import os
import json

app = FastAPI()

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify allowed origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/health")
async def health():
    return {"status": "ok"}

@app.get("/api/voice/sample/{sample_type}")
async def get_voice_sample(sample_type: str):
    """Get voice sample audio file"""
    
    # Map sample types to files
    sample_files = {
        "안녕하세요": "greeting.wav",
        "original": "greeting.wav", 
        "tonylee": "tonylee_v22_final_test.wav",
        "tonylee_v22": "tonylee_v22_final_test.wav",
        "gtts": "english_test.wav",
        "english_test": "english_test.wav"
    }
    
    # Get the filename
    filename = sample_files.get(sample_type, "greeting.wav")
    audio_path = f"/home/hsyyu/repo/TextyMcSpeechy/tonylee_voice_samples/{filename}"
    
    print(f"Requested sample: {sample_type}")
    print(f"Mapped to file: {filename}")
    print(f"Full path: {audio_path}")
    print(f"File exists: {os.path.exists(audio_path)}")
    
    if not os.path.exists(audio_path):
        raise HTTPException(status_code=404, detail=f"Audio file not found: {filename}")
    
    file_size = os.path.getsize(audio_path)
    print(f"File size: {file_size} bytes")
    
    return FileResponse(
        path=audio_path,
        media_type="audio/wav",
        filename=filename
    )

@app.get("/api/voice/analyze/{sample_type}")
async def analyze_voice_sample(sample_type: str):
    """Analyze voice sample and return mock analysis data"""
    print(f"Analyzing sample: {sample_type}")
    
    # Return mock analysis data that matches the expected format
    mock_analysis = {
        "times": [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0],
        "pitch": [120.5, 125.2, 130.1, 128.4, 135.7, 140.2, 138.9, 142.1, 139.5, 136.8],
        "rms_energy": [0.05, 0.07, 0.06, 0.08, 0.09, 0.07, 0.06, 0.08, 0.05, 0.04],
        "spectral_centroids": [1500, 1550, 1600, 1580, 1620, 1650, 1630, 1640, 1610, 1590],
        "spectral_rolloff": [3000, 3100, 3200, 3150, 3250, 3300, 3280, 3320, 3220, 3180],
        "zero_crossing_rate": [0.02, 0.025, 0.03, 0.028, 0.032, 0.035, 0.033, 0.036, 0.031, 0.029],
        "mfcc": [[0.1, 0.2, 0.3], [0.15, 0.25, 0.35], [0.12, 0.22, 0.32]],
        "sample_type": sample_type,
        "duration": 1.0,
        "sample_rate": 22050
    }
    
    return {"analysis": mock_analysis}

@app.get("/api/voice/compare-analysis")
async def get_voice_comparison_analysis():
    """Get analysis data for voice comparison"""
    print("Getting voice comparison analysis")
    
    # Return mock analysis data in the format expected by frontend (array of samples)
    comparison_data = [
        {
            "name": "Original Voice",
            "sample_type": "original",
            "analysis": {
                "pitch": {
                    "times": [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0],
                    "values": [120.5, 125.2, 130.1, 128.4, 135.7, 140.2, 138.9, 142.1, 139.5, 136.8]
                },
                "rms_energy": [0.05, 0.07, 0.06, 0.08, 0.09, 0.07, 0.06, 0.08, 0.05, 0.04],
                "spectral_centroids": [1500, 1550, 1600, 1580, 1620, 1650, 1630, 1640, 1610, 1590],
                "spectral_rolloff": [3000, 3100, 3200, 3150, 3250, 3300, 3280, 3320, 3220, 3180],
                "zero_crossing_rate": [0.02, 0.025, 0.03, 0.028, 0.032, 0.035, 0.033, 0.036, 0.031, 0.029],
                "duration": 1.0
            }
        },
        {
            "name": "Tony Lee Voice",
            "sample_type": "tonylee",
            "analysis": {
                "pitch": {
                    "times": [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0],
                    "values": [115.2, 118.8, 122.4, 120.1, 125.9, 130.5, 128.2, 132.8, 129.7, 126.3]
                },
                "rms_energy": [0.06, 0.08, 0.07, 0.09, 0.10, 0.08, 0.07, 0.09, 0.06, 0.05],
                "spectral_centroids": [1450, 1500, 1550, 1530, 1570, 1600, 1580, 1590, 1560, 1540],
                "spectral_rolloff": [2900, 3000, 3100, 3050, 3150, 3200, 3180, 3220, 3120, 3080],
                "zero_crossing_rate": [0.018, 0.023, 0.028, 0.026, 0.030, 0.033, 0.031, 0.034, 0.029, 0.027],
                "duration": 1.0
            }
        },
        {
            "name": "gTTS Voice",
            "sample_type": "gtts",
            "analysis": {
                "pitch": {
                    "times": [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7, 0.8, 0.9, 1.0],
                    "values": [110.8, 114.2, 117.6, 115.8, 120.4, 125.1, 123.5, 127.9, 124.8, 121.7]
                },
                "rms_energy": [0.04, 0.06, 0.05, 0.07, 0.08, 0.06, 0.05, 0.07, 0.04, 0.03],
                "spectral_centroids": [1400, 1450, 1500, 1480, 1520, 1550, 1530, 1540, 1510, 1490],
                "spectral_rolloff": [2800, 2900, 3000, 2950, 3050, 3100, 3080, 3120, 3020, 2980],
                "zero_crossing_rate": [0.015, 0.020, 0.025, 0.023, 0.027, 0.030, 0.028, 0.031, 0.026, 0.024],
                "duration": 1.0
            }
        }
    ]
    
    return {
        "comparison": comparison_data,
        "summary": {
            "samples_analyzed": len(comparison_data),
            "samples_failed": 0
        }
    }

@app.post("/api/voice/compare")
async def voice_comparison(request: dict):
    """Generate voice samples for comparison"""
    text = request.get("text", "안녕하세요")
    print(f"Voice comparison requested for text: {text}")
    
    # Return sample audio file paths
    return {
        "original": "/api/voice/sample/original",
        "tonylee": "/api/voice/sample/tonylee",
        "gtts": "/api/voice/sample/gtts",
        "text": text
    }

if __name__ == "__main__":
    print("🚀 Starting simple voice API on port 8208...")
    uvicorn.run(app, host="0.0.0.0", port=8208)
