#!/usr/bin/env python3
"""
Direct Checkpoint Korean TTS Synthesis
=====================================
Use trained checkpoint directly for Korean text synthesis
"""

import sys
import os
import torch
import numpy as np
import json
import tempfile
import subprocess
from pathlib import Path

# Add Piper paths
sys.path.append('/app/piper/src/python')

try:
    from piper_train.vits.lightning import VitsModel
    from piper_train.vits.dataset import VitsDataset
    import scipy.io.wavfile
    print("✅ Piper modules imported successfully")
except ImportError as e:
    print(f"❌ Import error: {e}")
    sys.exit(1)

class DirectCheckpointSynthesizer:
    def __init__(self, checkpoint_path, dataset_path):
        self.checkpoint_path = checkpoint_path
        self.dataset_path = dataset_path
        self.model = None
        self.dataset = None
        
    def load_model(self):
        """Load the trained model from checkpoint"""
        try:
            print(f"🔄 Loading checkpoint: {self.checkpoint_path}")
            
            # Load dataset for configuration
            print(f"📂 Loading dataset: {self.dataset_path}")
            self.dataset = VitsDataset([self.dataset_path], 
                                     validation_split=0.0, 
                                     seed=1234)
            
            # Load model with dataset
            self.model = VitsModel.load_from_checkpoint(
                self.checkpoint_path, 
                dataset=self.dataset
            )
            self.model.eval()
            
            print("✅ Model loaded successfully!")
            print(f"📊 Model parameters: {sum(p.numel() for p in self.model.parameters()):,}")
            
            return True
            
        except Exception as e:
            print(f"❌ Failed to load model: {e}")
            return False
    
    def synthesize_text(self, text, output_path="/tmp/synthesis.wav"):
        """Synthesize Korean text to audio"""
        try:
            print(f"🎤 Synthesizing: '{text}'")
            
            if not self.model or not self.dataset:
                print("❌ Model not loaded")
                return False
            
            # Prepare text for synthesis
            text_normalized = text.strip()
            
            # Use the model's synthesize method
            with torch.no_grad():
                # Get phonemes (this should work with the trained model)
                phoneme_ids = self.dataset.text_to_phoneme_ids(text_normalized)
                
                if not phoneme_ids:
                    print(f"❌ Failed to convert text to phonemes")
                    return False
                
                print(f"📝 Phonemes: {len(phoneme_ids)} tokens")
                
                # Convert to tensor
                phoneme_ids_tensor = torch.LongTensor(phoneme_ids).unsqueeze(0)
                
                # Synthesize
                audio_array = self.model.synthesize(phoneme_ids_tensor)
                
                if audio_array is not None and len(audio_array) > 0:
                    # Save as WAV file
                    sample_rate = 22050  # Standard Piper sample rate
                    
                    # Ensure audio is in correct format
                    if isinstance(audio_array, torch.Tensor):
                        audio_array = audio_array.cpu().numpy()
                    
                    # Normalize audio
                    audio_array = audio_array.astype(np.float32)
                    if np.max(np.abs(audio_array)) > 0:
                        audio_array = audio_array / np.max(np.abs(audio_array)) * 0.9
                    
                    # Convert to int16 for WAV
                    audio_int16 = (audio_array * 32767).astype(np.int16)
                    
                    # Save WAV file
                    scipy.io.wavfile.write(output_path, sample_rate, audio_int16)
                    
                    print(f"✅ Audio saved: {output_path}")
                    print(f"📊 Duration: {len(audio_array) / sample_rate:.2f} seconds")
                    
                    return True
                else:
                    print("❌ Synthesis returned empty audio")
                    return False
                    
        except Exception as e:
            print(f"❌ Synthesis failed: {e}")
            import traceback
            traceback.print_exc()
            return False

def main():
    """Main synthesis function"""
    
    # Configuration
    checkpoint_path = "/app/tts_dojo/tony_korean_voice_dojo/training_folder/lightning_logs/version_1/checkpoints/epoch=129-step=6500.ckpt"
    dataset_path = "/app/tts_dojo/tony_korean_voice_dojo/training_folder/dataset.jsonl"
    
    # Test phrases
    test_phrases = [
        "안녕하세요.",           # Hello
        "감사합니다.",           # Thank you
        "죄송합니다.",           # Sorry
        "안녕히 가세요.",        # Goodbye
        "좋은 아침입니다."       # Good morning
    ]
    
    print("🎯 Direct Checkpoint Korean TTS Synthesis")
    print("=" * 50)
    
    # Initialize synthesizer
    synthesizer = DirectCheckpointSynthesizer(checkpoint_path, dataset_path)
    
    # Load model
    if not synthesizer.load_model():
        print("❌ Failed to initialize synthesizer")
        return False
    
    # Test synthesis
    success_count = 0
    
    for i, text in enumerate(test_phrases, 1):
        output_path = f"/app/tts_dojo/tony_korean_voice_dojo/direct_synthesis_{i}.wav"
        
        print(f"\n🔊 Test {i}/{len(test_phrases)}")
        if synthesizer.synthesize_text(text, output_path):
            success_count += 1
        else:
            print(f"❌ Failed to synthesize: {text}")
    
    print(f"\n📊 Results: {success_count}/{len(test_phrases)} successful")
    
    if success_count > 0:
        print("🎉 SUCCESS! Direct checkpoint synthesis working!")
        print("💡 You can now use this method for production synthesis")
        return True
    else:
        print("❌ All synthesis attempts failed")
        return False

if __name__ == "__main__":
    main()
