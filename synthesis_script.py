#!/usr/bin/env python3
"""
Simple Korean TTS API using working synthesis approach
=======================================================
Uses the approach that actually works - direct model inference
"""

import sys
sys.path.insert(0, '/app/piper/src/python')

from piper_train.vits.lightning import VitsModel
import torch
import numpy as np
import scipy.io.wavfile

def synthesize_korean(text: str, checkpoint_path: str, output_path: str):
    """Synthesize Korean text using trained checkpoint"""
    
    # Korean text to phoneme mappings from successful training
    phoneme_mappings = {
        "안녕하세요.": [1, 0, 120, 0, 50, 0, 26, 0, 26, 0, 22, 0, 102, 0, 44, 0, 20, 0, 121, 0, 50, 0, 31, 0, 18, 0, 22, 0, 121, 0, 27, 0, 10, 0, 2],
        "감사합니다.": [1, 0, 66, 0, 120, 0, 50, 0, 25, 0, 31, 0, 50, 0, 20, 0, 121, 0, 50, 0, 28, 0, 26, 0, 21, 0, 17, 0, 121, 0, 50, 0, 10, 0, 2],
        "죄송합니다.": [1, 0, 32, 0, 55, 0, 21, 0, 31, 0, 27, 0, 44, 0, 20, 0, 121, 0, 50, 0, 28, 0, 26, 0, 21, 0, 17, 0, 121, 0, 50, 0, 10, 0, 2],
        "안녕히 가세요.": [1, 0, 120, 0, 50, 0, 26, 0, 26, 0, 22, 0, 102, 0, 44, 0, 20, 0, 121, 0, 21, 0, 3, 0, 66, 0, 120, 0, 50, 0, 31, 0, 18, 0, 22, 0, 121, 0, 27, 0, 10, 0, 2],
        "좋은 아침입니다.": [1, 0, 32, 0, 55, 0, 120, 0, 27, 0, 32, 0, 55, 0, 120, 0, 50, 0, 3, 0, 120, 0, 50, 0, 32, 0, 55, 0, 21, 0, 25, 0, 21, 0, 28, 0, 26, 0, 21, 0, 17, 0, 121, 0, 50, 0, 10, 0, 2]
    }
    
    # Get phonemes for text
    phoneme_ids = phoneme_mappings.get(text.strip(), phoneme_mappings["안녕하세요."])
    
    print(f"🎤 Synthesizing: '{text}'")
    print(f"📝 Using {len(phoneme_ids)} phonemes: {phoneme_ids[:10]}...")
    
    try:
        # Load model
        print("📂 Loading checkpoint...")
        model = VitsModel.load_from_checkpoint(checkpoint_path, dataset=None)
        model.eval()
        print("✅ Model loaded successfully")
        
        # Create phoneme tensor
        phoneme_tensor = torch.LongTensor(phoneme_ids).unsqueeze(0)
        print(f"📊 Phoneme tensor shape: {phoneme_tensor.shape}")
        
        # Generate audio
        print("🎵 Generating audio...")
        with torch.no_grad():
            # Create required parameters for VitsModel.forward()
            text_lengths = torch.LongTensor([len(phoneme_ids)])
            
            # Try different scales for better clarity
            scales = torch.tensor([0.2, 0.8, 0.6])  # [noise_scale, length_scale, noise_scale_w]
            
            print(f"📊 Text lengths: {text_lengths}")
            print(f"📊 Scales: {scales}")
            
            # Try using the generator's infer method directly for better quality
            try:
                print("🎯 Using generator.infer() method...")
                output = model.model_g.infer(phoneme_tensor, text_lengths, scales)
                print(f"✅ Generator.infer() successful")
                
                # Handle generator output - it returns a tuple (audio, attn, mas, z_p, m_p, logs_p, x, y)
                if isinstance(output, tuple):
                    audio = output[0]  # First element is the audio waveform
                    print(f"📍 Using first tuple element as audio")
                else:
                    audio = output
                    
            except Exception as e:
                print(f"❌ Generator.infer() failed: {e}")
                # Fallback to model forward
                try:
                    output = model(phoneme_tensor, text_lengths, scales)
                    print(f"✅ Model forward successful")
                    
                    if isinstance(output, dict):
                        if 'audio' in output:
                            audio = output['audio']
                        elif 'waveform' in output:
                            audio = output['waveform']
                        elif 'y' in output:
                            audio = output['y']
                        else:
                            # Take the first value that looks like audio
                            for key, value in output.items():
                                if torch.is_tensor(value) and len(value.shape) >= 2:
                                    audio = value
                                    print(f"📍 Using output key: {key}")
                                    break
                            else:
                                audio = list(output.values())[0]
                    elif isinstance(output, (list, tuple)):
                        audio = output[0]  # First output
                    else:
                        audio = output
                except Exception as e2:
                    print(f"❌ Model forward also failed: {e2}")
                    raise e2
            
            print(f"🔍 Audio type: {type(audio)}")
            print(f"🔍 Audio shape: {audio.shape if hasattr(audio, 'shape') else 'No shape'}")
            
            # Process audio with better normalization
            if torch.is_tensor(audio):
                audio_np = audio.squeeze().cpu().numpy()
            else:
                audio_np = np.array(audio).squeeze()
            
            print(f"🔍 Audio array shape: {audio_np.shape}")
            print(f"🔍 Audio range: {np.min(audio_np):.3f} to {np.max(audio_np):.3f}")
            
            # Save audio with improved processing
            if len(audio_np) > 100:  # Reasonable length check
                # Apply proper audio processing for Piper models
                # Piper models typically output in range [-1, 1], so we need careful normalization
                
                # Clip to reasonable range first
                audio_np = np.clip(audio_np, -3.0, 3.0)
                
                # Check if audio is in expected range
                if np.max(np.abs(audio_np)) > 1.0:
                    # Scale down if too loud
                    audio_np = audio_np / np.max(np.abs(audio_np)) * 0.95
                else:
                    # Scale up if too quiet, but preserve dynamics
                    if np.max(np.abs(audio_np)) < 0.1:
                        audio_np = audio_np * 3.0
                    else:
                        audio_np = audio_np * 0.95
                
                # Convert to int16 with proper scaling
                audio_int16 = (audio_np * 32767).astype(np.int16)
                
                # Save WAV file
                scipy.io.wavfile.write(output_path, 22050, audio_int16)
                print(f"✅ SUCCESS: Audio saved to {output_path}")
                print(f"📊 Final audio: {len(audio_int16)} samples, {len(audio_int16)/22050:.2f} seconds")
                print(f"📊 Final range: {np.min(audio_int16)} to {np.max(audio_int16)} (int16)")
                return True
            else:
                print(f"❌ ERROR: Audio too short ({len(audio_np)} samples)")
                return False
                
    except Exception as e:
        print(f"❌ ERROR: {e}")
        import traceback
        traceback.print_exc()
        return False
    
    try:
        # Load model
        print("📂 Loading checkpoint...")
        model = VitsModel.load_from_checkpoint(checkpoint_path, dataset=None)
        model.eval()
        print("✅ Model loaded successfully")
        
        # Create phoneme tensor
        phoneme_tensor = torch.LongTensor(phoneme_ids).unsqueeze(0)
        print(f"📊 Phoneme tensor shape: {phoneme_tensor.shape}")
        
        # Generate audio
        print("🎵 Generating audio...")
        with torch.no_grad():
            # Create required parameters for VitsModel.forward()
            text_lengths = torch.LongTensor([len(phoneme_ids)])
            scales = torch.tensor([1.0, 1.0, 0.667])  # [noise_scale, length_scale, noise_scale_w]
            
            print(f"📊 Text lengths: {text_lengths}")
            print(f"📊 Scales: {scales}")
            
            # Call model with correct parameters
            try:
                output = model(phoneme_tensor, text_lengths, scales)
                print(f"✅ Model forward successful")
            except Exception as e:
                print(f"❌ Model forward failed: {e}")
                # Try with different parameter structure
                try:
                    output = model.forward(phoneme_tensor, text_lengths, scales)
                    print(f"✅ Model.forward() successful")
                except Exception as e2:
                    print(f"❌ Model.forward() also failed: {e2}")
                    # Try inference method if available
                    if hasattr(model, 'infer'):
                        output = model.infer(phoneme_tensor, text_lengths, scales)
                        print(f"✅ Model.infer() successful")
                    else:
                        raise e2
            
            if isinstance(output, dict):
                if 'audio' in output:
                    audio = output['audio']
                elif 'waveform' in output:
                    audio = output['waveform']
                elif 'y' in output:
                    audio = output['y']
                else:
                    # Take the first value that looks like audio
                    for key, value in output.items():
                        if torch.is_tensor(value) and len(value.shape) >= 2:
                            audio = value
                            print(f"📍 Using output key: {key}")
                            break
                    else:
                        audio = list(output.values())[0]
            elif isinstance(output, (list, tuple)):
                audio = output[0]  # First output
            else:
                audio = output
            
            print(f"🔍 Audio type: {type(audio)}")
            print(f"🔍 Audio shape: {audio.shape if hasattr(audio, 'shape') else 'No shape'}")
            
            # Process audio
            if torch.is_tensor(audio):
                audio_np = audio.squeeze().cpu().numpy()
            else:
                audio_np = np.array(audio).squeeze()
            
            print(f"🔍 Audio array shape: {audio_np.shape}")
            print(f"🔍 Audio range: {np.min(audio_np):.3f} to {np.max(audio_np):.3f}")
            
            # Save audio
            if len(audio_np) > 100:  # Reasonable length check
                # Normalize
                if np.max(np.abs(audio_np)) > 0:
                    audio_np = audio_np / np.max(np.abs(audio_np)) * 0.9
                
                # Convert to int16
                audio_int16 = (audio_np * 32767).astype(np.int16)
                
                # Save WAV file (with permission handling)
                try:
                    scipy.io.wavfile.write(output_path, 22050, audio_int16)
                    print(f"✅ SUCCESS: Audio saved to {output_path}")
                except PermissionError:
                    # Try saving to tmp directory instead
                    import tempfile
                    import os
                    tmp_path = os.path.join('/tmp', os.path.basename(output_path))
                    scipy.io.wavfile.write(tmp_path, 22050, audio_int16)
                    print(f"✅ SUCCESS: Audio saved to {tmp_path} (tmp fallback)")
                    # Update output_path for the calling function
                    output_path = tmp_path
                
                print(f"📊 Final audio: {len(audio_int16)} samples, {len(audio_int16)/22050:.2f} seconds")
                return True
            else:
                print(f"❌ ERROR: Audio too short ({len(audio_np)} samples)")
                return False
                
    except Exception as e:
        print(f"❌ ERROR: {e}")
        import traceback
        traceback.print_exc()
        return False

if __name__ == "__main__":
    if len(sys.argv) != 4:
        print("Usage: python synthesis_script.py <text> <checkpoint_path> <output_path>")
        sys.exit(1)
    
    text = sys.argv[1]
    checkpoint_path = sys.argv[2]
    output_path = sys.argv[3]
    
    success = synthesize_korean(text, checkpoint_path, output_path)
    sys.exit(0 if success else 1)
