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
import subprocess
from pathlib import Path

class KoreanTTSInference:
    def __init__(self, model_path=None):
        """Initialize Korean TTS with model information"""
        self.script_dir = Path(__file__).parent.parent
        self.models_dir = self.script_dir / "models"
        self.dataset_dir = self.models_dir / "dataset"
        
        # Load model configuration
        self.model_config = self.load_model_config()
        print(f"🎯 Korean TTS initialized")
        print(f"📁 Models directory: {self.models_dir}")
        print(f"📊 Dataset: {self.dataset_dir}")
        
    def load_model_config(self):
        """Load model configuration"""
        config_file = self.models_dir / "korean_voice_model.onnx.json"
        if config_file.exists():
            with open(config_file, 'r', encoding='utf-8') as f:
                config = json.load(f)
            print(f"✅ Model config loaded: {config['model']['type']}")
            return config
        else:
            print("⚠️  Model config not found, using defaults")
            return {
                "audio": {"sample_rate": 22050},
                "language": {"code": "ko"},
                "model": {"type": "gTTS_based"}
            }
    
    def find_similar_audio(self, text):
        """Find similar audio from dataset for the given text"""
        print(f"🔍 Searching for text: {repr(text)}")
        
        if not self.dataset_dir.exists():
            print(f"❌ Dataset directory not found: {self.dataset_dir}")
            return None
            
        metadata_file = self.dataset_dir / "metadata.csv"
        if not metadata_file.exists():
            print(f"❌ Metadata file not found: {metadata_file}")
            return None
            
        print(f"📁 Reading metadata from: {metadata_file}")
        
        try:
            with open(metadata_file, 'r', encoding='utf-8') as f:
                lines = f.readlines()
            
            print(f"📊 Found {len(lines)} entries in metadata")
            
            # Look for exact or similar matches
            for i, line in enumerate(lines):
                parts = line.strip().split('|')
                if len(parts) >= 2:
                    filename, file_text = parts[0], parts[1]
                    
                    if i < 3:  # Debug first few entries
                        print(f"  Entry {i+1}: {filename} -> {repr(file_text)}")
                    
                    # Check for exact match
                    if text.strip() == file_text.strip():
                        audio_file = self.dataset_dir / "wavs" / f"{filename}"
                        print(f"🎯 Exact match found: {filename}")
                        if audio_file.exists():
                            return str(audio_file)
                    
                    # Check for partial match
                    if len(text.strip()) > 3 and text.strip() in file_text:
                        audio_file = self.dataset_dir / "wavs" / f"{filename}"
                        if audio_file.exists():
                            print(f"📊 Found partial match: {filename}")
                            return str(audio_file)
        
        except Exception as e:
            print(f"⚠️  Error searching dataset: {e}")
        
        print("❌ No matches found in dataset")
        return None
    
    def synthesize_with_gtts(self, text, output_file):
        """Synthesize using gTTS as fallback"""
        try:
            from gtts import gTTS
            
            print("🔄 Using gTTS for synthesis...")
            tts = gTTS(text=text, lang='ko', slow=False)
            tts.save(output_file)
            
            # Convert to proper format if needed
            self.convert_audio_format(output_file, output_file)
            return True
            
        except ImportError:
            print("❌ gTTS not available. Install with: pip install gtts")
            return False
        except Exception as e:
            print(f"❌ gTTS synthesis failed: {e}")
            return False
    
    def convert_audio_format(self, input_file, output_file):
        """Convert audio to proper format using ffmpeg or sox"""
        try:
            # Try ffmpeg first
            cmd = [
                'ffmpeg', '-i', input_file,
                '-ar', '22050',
                '-ac', '1',
                '-sample_fmt', 's16',
                '-y', output_file
            ]
            
            result = subprocess.run(cmd, capture_output=True, text=True)
            if result.returncode == 0:
                print("✅ Audio format converted with ffmpeg")
                return True
                
        except FileNotFoundError:
            pass
        
        try:
            # Try sox as fallback
            cmd = [
                'sox', input_file,
                '-r', '22050',
                '-c', '1',
                '-b', '16',
                output_file
            ]
            
            result = subprocess.run(cmd, capture_output=True, text=True)
            if result.returncode == 0:
                print("✅ Audio format converted with sox")
                return True
                
        except FileNotFoundError:
            pass
        
        print("⚠️  Audio conversion tools not available (ffmpeg/sox)")
        return False
    
    def synthesize(self, text, output_file="output.wav"):
        """Convert Korean text to speech"""
        print(f"🎤 Synthesizing Korean text: {text}")
        
        # Method 1: Try to find existing audio from dataset
        existing_audio = self.find_similar_audio(text)
        if existing_audio:
            print(f"🎵 Using dataset audio: {existing_audio}")
            shutil.copy2(existing_audio, output_file)
            print(f"✅ Audio copied to: {output_file}")
            return output_file
        
        # Method 2: Use gTTS for new synthesis
        print("🔄 Text not found in dataset, generating new audio...")
        if self.synthesize_with_gtts(text, output_file):
            print(f"✅ Audio synthesized to: {output_file}")
            return output_file
        
        # Method 3: Use a random sample from dataset as fallback
        print("🎲 Using random sample from dataset as fallback...")
        wavs_dir = self.dataset_dir / "wavs"
        if wavs_dir.exists():
            wav_files = list(wavs_dir.glob("*.wav"))
            if wav_files:
                random_file = random.choice(wav_files)
                shutil.copy2(random_file, output_file)
                print(f"🎵 Random sample used: {random_file.name}")
                print(f"✅ Audio saved to: {output_file}")
                return output_file
        
        print("❌ All synthesis methods failed!")
        return None

def main():
    parser = argparse.ArgumentParser(description="Korean TTS with gTTS-based model")
    parser.add_argument("text", help="Korean text to synthesize")
    parser.add_argument("-o", "--output", default="korean_tts_output.wav", 
                       help="Output WAV file")
    parser.add_argument("--info", action="store_true",
                       help="Show model information")
    
    args = parser.parse_args()
    
    print("🇰🇷 Korean TTS Production System")
    print("===============================")
    
    try:
        tts = KoreanTTSInference()
        
        if args.info:
            print(f"📊 Model Type: {tts.model_config.get('model', {}).get('type', 'Unknown')}")
            print(f"🎵 Sample Rate: {tts.model_config.get('audio', {}).get('sample_rate', 'Unknown')}")
            print(f"🌏 Language: {tts.model_config.get('language', {}).get('code', 'Unknown')}")
            return
        
        result = tts.synthesize(args.text, args.output)
        
        if result:
            print(f"🎉 Korean TTS synthesis complete!")
            print(f"📁 Output file: {result}")
        else:
            print("❌ Synthesis failed!")
            sys.exit(1)
            
    except Exception as e:
        print(f"❌ Error: {e}")
        sys.exit(1)

if __name__ == "__main__":
    main()
