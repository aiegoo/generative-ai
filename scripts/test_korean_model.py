#!/usr/bin/env python3
"""
Test Korean ONNX Model Generation
================================
Quick test to validate the generated ONNX model configuration
"""

import json
from pathlib import Path
import sys

def test_korean_model(model_path):
    """Test the generated Korean ONNX model"""
    
    # Check if model files exist
    onnx_config = Path(model_path) / "yourname_korean.onnx.json"
    onnx_model = Path(model_path) / "yourname_korean.onnx"
    dataset_metadata = Path(model_path) / "dataset" / "metadata.csv"
    
    print("🧪 Testing Korean ONNX Model")
    print("=" * 40)
    
    # Test configuration file
    if onnx_config.exists():
        with open(onnx_config, 'r', encoding='utf-8') as f:
            config = json.load(f)
        
        print(f"✅ Configuration file: {onnx_config}")
        print(f"   Language: {config.get('language', {}).get('name_english', 'Unknown')}")
        print(f"   Dataset: {config.get('dataset', 'Unknown')}")
        print(f"   Samples: {config.get('model_card', {}).get('training', {}).get('samples', 0)}")
        print(f"   Sample Rate: {config.get('audio', {}).get('sample_rate', 0)}Hz")
    else:
        print(f"❌ Configuration file not found: {onnx_config}")
        return False
    
    # Test model file
    if onnx_model.exists():
        print(f"✅ Model file: {onnx_model}")
        print(f"   Size: {onnx_model.stat().st_size} bytes")
    else:
        print(f"❌ Model file not found: {onnx_model}")
        return False
    
    # Test dataset metadata
    if dataset_metadata.exists():
        with open(dataset_metadata, 'r', encoding='utf-8') as f:
            lines = f.readlines()
        
        print(f"✅ Dataset metadata: {dataset_metadata}")
        print(f"   Training samples: {len(lines)}")
        print(f"   Sample entries:")
        for i, line in enumerate(lines[:5]):
            filename, text = line.strip().split('|', 1)
            print(f"     {filename}: {text}")
        if len(lines) > 5:
            print(f"     ... and {len(lines) - 5} more")
    else:
        print(f"❌ Dataset metadata not found: {dataset_metadata}")
        return False
    
    print()
    print("🎯 Model Summary:")
    print(f"   Status: Ready for training")
    print(f"   Language: Korean (ko)")
    print(f"   Speaker: {config.get('dataset', 'yourname')}")
    print(f"   Quality: {config.get('audio', {}).get('quality', 'standard')}")
    print()
    print("📋 Next Steps:")
    print("   1. Install Piper TTS: pip install piper-tts")
    print("   2. Complete neural network training")
    print("   3. Test with: echo '안녕하세요' | piper --model yourname_korean.onnx")
    print("   4. Deploy to production TTS system")
    
    return True

def main():
    if len(sys.argv) > 1:
        model_path = sys.argv[1]
    else:
        model_path = "/home/hsyyu/repo/TextyMcSpeechy/korean_training/yourname"
    
    if not Path(model_path).exists():
        print(f"❌ Model path not found: {model_path}")
        return 1
    
    success = test_korean_model(model_path)
    return 0 if success else 1

if __name__ == "__main__":
    sys.exit(main())
