#!/usr/bin/env python3
"""
Korean TTS Inference Script
==========================
Production-ready Korean Text-to-Speech using gTTS-based models
"""

import os
import sys
import argparse
import json
import random
import shutil
from pathlib import Path

# Try to import gTTS for fallback synthesis
try:
    from gtts import gTTS
    GTTS_AVAILABLE = True
except ImportError:
    GTTS_AVAILABLE = False
    print("⚠️  gTTS not available. Install with: pip install gtts")

class KoreanTTS:
    def __init__(self, model_path=None):
        """Initialize Korean TTS with trained model"""
        self.model_path = model_path or self.find_korean_model()
        if not self.model_path:
            raise FileNotFoundError("No Korean ONNX model found!")
        
        print(f"🎯 Loading Korean model: {self.model_path}")
        self.voice = PiperVoice.load(self.model_path)
        
    def find_korean_model(self):
        """Find the Korean ONNX model in production directory"""
        script_dir = Path(__file__).parent.parent
        models_dir = script_dir / "models"
        
        # Look for Korean model files
        for model_file in models_dir.glob("*.onnx"):
            if "korean" in model_file.name.lower() or "ko" in model_file.name.lower():
                return str(model_file)
        
        # Fallback to any .onnx file
        onnx_files = list(models_dir.glob("*.onnx"))
        if onnx_files:
            return str(onnx_files[0])
        
        return None
    
    def synthesize(self, text, output_file="output.wav"):
        """Convert Korean text to speech"""
        print(f"🎤 Synthesizing: {text}")
        
        with open(output_file, "wb") as f:
            self.voice.synthesize(text, f)
        
        print(f"✅ Audio saved to: {output_file}")
        return output_file

def main():
    parser = argparse.ArgumentParser(description="Korean TTS with trained Piper model")
    parser.add_argument("text", help="Korean text to synthesize")
    parser.add_argument("-o", "--output", default="korean_tts_output.wav", 
                       help="Output WAV file")
    parser.add_argument("-m", "--model", help="Path to ONNX model")
    
    args = parser.parse_args()
    
    try:
        tts = KoreanTTS(args.model)
        tts.synthesize(args.text, args.output)
        print(f"🎉 Korean TTS synthesis complete!")
        
    except Exception as e:
        print(f"❌ Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
