#!/usr/bin/env python3
"""
Quick Korean Voice Sample Generator
==================================
Test your specific recorded phrases
"""

import subprocess
import sys
from pathlib import Path

def test_your_voice():
    base_dir = Path(__file__).parent.parent
    dataset_dir = base_dir / "production" / "my-korean-platform" / "models" / "yourname_dataset"
    output_dir = base_dir / "voice_samples"
    output_dir.mkdir(exist_ok=True)
    
    print("🎤 Testing Your Korean Voice Recordings")
    print("=" * 45)
    
    if not dataset_dir.exists():
        print(f"❌ Dataset not found: {dataset_dir}")
        return
    
    # Test first 5 recordings
    test_files = [
        ("0001.wav", "안녕하세요."),
        ("0002.wav", "감사합니다."),
        ("0003.wav", "죄송합니다."),
        ("0004.wav", "안녕히 가세요."),
        ("0005.wav", "좋은 아침입니다.")
    ]
    
    print("📂 Available samples from your voice:")
    
    for filename, korean_text in test_files:
        source_file = dataset_dir / filename
        if source_file.exists():
            # Copy to samples directory for easy access
            output_file = output_dir / f"your_voice_{filename}"
            subprocess.run(['cp', str(source_file), str(output_file)], check=True)
            print(f"✅ {korean_text} -> {output_file}")
        else:
            print(f"❌ {filename} not found")
    
    print(f"\n📁 Voice samples saved to: {output_dir}")
    print("🎧 You can play these files to hear your Korean voice:")
    
    for filename, korean_text in test_files:
        output_file = output_dir / f"your_voice_{filename}"
        if output_file.exists():
            print(f"   {korean_text}: {output_file}")

if __name__ == "__main__":
    test_your_voice()
