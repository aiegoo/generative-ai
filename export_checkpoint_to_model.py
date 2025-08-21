#!/usr/bin/env python3
"""
Reproducible Checkpoint-to-Model Export Script
===============================================

This script exports a Piper training checkpoint to a working ONNX model
with complete configuration. It solves the phoneme_id_map and config issues.

Usage:
    python3 export_checkpoint_to_model.py <checkpoint_path> <output_name> [speaker_name]

Example:
    python3 export_checkpoint_to_model.py training_folder/lightning_logs/version_13/checkpoints/epoch=19-step=1600.ckpt tonylee_korean speaker_tonylee
"""

import json
import sys
import os
import subprocess
from pathlib import Path

def load_dataset_config(dataset_path):
    """Load the phoneme_id_map and other config from dataset config.json"""
    config_path = Path(dataset_path) / "config.json"
    if not config_path.exists():
        raise FileNotFoundError(f"Dataset config not found: {config_path}")
    
    with open(config_path, 'r', encoding='utf-8') as f:
        return json.load(f)

def extract_epoch_from_checkpoint(checkpoint_path):
    """Extract epoch number from checkpoint filename"""
    filename = Path(checkpoint_path).name
    if 'epoch=' in filename:
        epoch_str = filename.split('epoch=')[1].split('-')[0]
        return int(epoch_str)
    return 0

def export_onnx_model(checkpoint_path, output_name):
    """Export checkpoint to ONNX model using piper_train"""
    cmd = [
        'python3', '-m', 'piper_train.export_onnx',
        checkpoint_path,
        f'{output_name}.onnx'
    ]
    
    print(f"🔄 Exporting {checkpoint_path} to {output_name}.onnx...")
    result = subprocess.run(cmd, capture_output=True, text=True)
    
    if result.returncode != 0:
        print(f"❌ Export failed: {result.stderr}")
        return False
    
    print(f"✅ Model exported to {output_name}.onnx")
    return True

def create_model_config(dataset_config, checkpoint_path, output_name, speaker_name="Unknown"):
    """Create the .onnx.json config file with complete phoneme mapping"""
    
    # Extract epoch from checkpoint
    epoch = extract_epoch_from_checkpoint(checkpoint_path)
    
    # Get phoneme_id_map from dataset config
    phoneme_id_map = dataset_config.get('phoneme_id_map', {})
    
    # Create complete model config
    model_config = {
        "audio": {
            "sample_rate": dataset_config.get("audio", {}).get("sample_rate", 22050)
        },
        "dataset": speaker_name,
        "espeak": {
            "voice": dataset_config.get("espeak", {}).get("voice", "ko")
        },
        "inference": dataset_config.get("inference", {
            "noise_scale": 0.667,
            "length_scale": 1.0,
            "noise_w": 0.8
        }),
        "language": {
            "code": "ko_KR",
            "family": "ko",
            "region": "KR", 
            "name_native": "한국어",
            "name_english": "Korean",
            "country_english": "South Korea"
        },
        "model_type": "vits",
        "num_speakers": 1,
        "num_symbols": len(phoneme_id_map),
        "phoneme_id_map": phoneme_id_map,
        "speaker_id_map": {},
        "training": {
            "epochs_trained": epoch,
            "dataset_size": len(phoneme_id_map)  # Approximation
        }
    }
    
    # Write config file
    config_path = f"{output_name}.onnx.json"
    with open(config_path, 'w', encoding='utf-8') as f:
        json.dump(model_config, f, indent=2, ensure_ascii=False)
    
    print(f"✅ Config created: {config_path}")
    print(f"   - Phoneme mappings: {len(phoneme_id_map)}")
    print(f"   - Epoch: {epoch}")
    print(f"   - Language: Korean (ko)")
    
    return config_path

def test_model(model_name, test_text="안녕하세요, 테스트입니다."):
    """Test the exported model with Korean text"""
    cmd = [
        'bash', '-c', 
        f'echo "{test_text}" | piper --model {model_name}.onnx --output-file {model_name}_test.wav'
    ]
    
    print(f"🧪 Testing model with: '{test_text}'")
    result = subprocess.run(cmd, capture_output=True, text=True)
    
    if result.returncode == 0:
        print(f"✅ Test successful! Audio saved to {model_name}_test.wav")
        return True
    else:
        print(f"❌ Test failed: {result.stderr}")
        return False

def main():
    if len(sys.argv) < 3:
        print("Usage: python3 export_checkpoint_to_model.py <checkpoint_path> <output_name> [speaker_name]")
        print("Example: python3 export_checkpoint_to_model.py training_folder/lightning_logs/version_13/checkpoints/epoch=19-step=1600.ckpt tonylee_korean speaker_tonylee")
        sys.exit(1)
    
    checkpoint_path = sys.argv[1]
    output_name = sys.argv[2]
    speaker_name = sys.argv[3] if len(sys.argv) > 3 else "korean_speaker"
    
    print("=" * 60)
    print("🚀 Reproducible Checkpoint-to-Model Export")
    print("=" * 60)
    print(f"Checkpoint: {checkpoint_path}")
    print(f"Output: {output_name}")
    print(f"Speaker: {speaker_name}")
    print()
    
    # Verify checkpoint exists
    if not Path(checkpoint_path).exists():
        print(f"❌ Checkpoint not found: {checkpoint_path}")
        sys.exit(1)
    
    # Load dataset config for phoneme mapping
    try:
        dataset_config = load_dataset_config("target_voice_dataset")
        print(f"✅ Dataset config loaded from target_voice_dataset/config.json")
    except FileNotFoundError as e:
        print(f"❌ {e}")
        sys.exit(1)
    
    # Export ONNX model
    if not export_onnx_model(checkpoint_path, output_name):
        sys.exit(1)
    
    # Create config file
    config_path = create_model_config(dataset_config, checkpoint_path, output_name, speaker_name)
    
    # Test the model
    print()
    if test_model(output_name):
        print("🎉 Export and test completed successfully!")
        print(f"📁 Files created:")
        print(f"   - {output_name}.onnx")
        print(f"   - {output_name}.onnx.json") 
        print(f"   - {output_name}_test.wav")
    else:
        print("⚠️  Export completed but test failed. Check config manually.")

if __name__ == "__main__":
    main()
