#!/usr/bin/env python3
"""
Audio Analysis Tool
===================
Analyze the spectral content of generated Korean audio
"""

import numpy as np
import scipy.io.wavfile
from scipy import signal
import matplotlib.pyplot as plt
from pathlib import Path
import sys

def analyze_audio_spectrum(audio_file):
    """Analyze the frequency spectrum of the audio"""
    
    # Load audio file
    sample_rate, audio_data = scipy.io.wavfile.read(str(audio_file))
    
    print(f"🎵 Audio Analysis for: {audio_file.name}")
    print(f"📊 Sample Rate: {sample_rate} Hz")
    print(f"📊 Duration: {len(audio_data) / sample_rate:.2f} seconds")
    print(f"📊 Samples: {len(audio_data):,}")
    print(f"📊 Data Range: {np.min(audio_data)} to {np.max(audio_data)}")
    print(f"📊 RMS Level: {np.sqrt(np.mean(audio_data**2)):.1f}")
    
    # Check for silence
    rms = np.sqrt(np.mean(audio_data**2))
    if rms < 100:
        print("⚠️ Audio appears to be mostly silence")
        return False
    
    # Compute spectrogram
    f, t, Sxx = signal.spectrogram(audio_data, sample_rate, nperseg=1024)
    
    # Find dominant frequencies
    power_spectrum = np.mean(Sxx, axis=1)
    dominant_freqs = f[np.argsort(power_spectrum)[-10:]]
    
    print(f"🎼 Top Frequency Components (Hz):")
    for freq in reversed(dominant_freqs):
        if freq > 50:  # Ignore very low frequencies
            print(f"   {freq:.0f} Hz")
    
    # Check for speech-like characteristics
    speech_freqs = np.sum(power_spectrum[(f >= 200) & (f <= 4000)])
    total_power = np.sum(power_spectrum)
    speech_ratio = speech_freqs / total_power if total_power > 0 else 0
    
    print(f"🗣️ Speech-like content: {speech_ratio:.1%}")
    
    if speech_ratio > 0.5:
        print("✅ Audio appears to contain speech-like content")
        
        # Look for formant-like structure
        formant_candidates = []
        for i in range(1, len(power_spectrum)-1):
            if (power_spectrum[i] > power_spectrum[i-1] and 
                power_spectrum[i] > power_spectrum[i+1] and
                200 <= f[i] <= 3000):
                formant_candidates.append(f[i])
        
        if formant_candidates:
            print(f"🎯 Potential formants (Hz): {[f'{f:.0f}' for f in formant_candidates[:5]]}")
        
        return True
    else:
        print("❌ Audio does not appear to contain speech")
        return False

def check_audio_envelope(audio_file):
    """Check the amplitude envelope for speech-like patterns"""
    
    sample_rate, audio_data = scipy.io.wavfile.read(str(audio_file))
    
    # Compute envelope
    analytic_signal = signal.hilbert(audio_data.astype(float))
    amplitude_envelope = np.abs(analytic_signal)
    
    # Smooth the envelope
    window_size = int(sample_rate * 0.01)  # 10ms window
    smoothed_envelope = np.convolve(amplitude_envelope, np.ones(window_size)/window_size, mode='same')
    
    # Look for speech-like modulation
    envelope_changes = np.diff(smoothed_envelope)
    significant_changes = np.sum(np.abs(envelope_changes) > np.std(envelope_changes))
    
    modulation_rate = significant_changes / len(audio_data) * sample_rate
    
    print(f"📈 Envelope Analysis:")
    print(f"   Modulation events per second: {modulation_rate:.1f}")
    
    if 5 <= modulation_rate <= 50:
        print("✅ Modulation rate consistent with speech")
        return True
    else:
        print("⚠️ Unusual modulation rate for speech")
        return False

def simple_audio_summary(audio_file):
    """Provide a simple summary of what's in the audio"""
    
    sample_rate, audio_data = scipy.io.wavfile.read(str(audio_file))
    
    # Convert to float and normalize
    audio_float = audio_data.astype(float) / np.max(np.abs(audio_data))
    
    # Basic characteristics
    duration = len(audio_data) / sample_rate
    rms = np.sqrt(np.mean(audio_float**2))
    
    # Split into segments and analyze
    segment_size = int(sample_rate * 0.1)  # 100ms segments
    segments = []
    
    for i in range(0, len(audio_float), segment_size):
        segment = audio_float[i:i+segment_size]
        if len(segment) > segment_size // 2:  # At least half full
            seg_rms = np.sqrt(np.mean(segment**2))
            segments.append(seg_rms)
    
    # Analyze segment pattern
    active_segments = sum(1 for rms in segments if rms > 0.01)
    
    print(f"\n📝 Audio Summary:")
    print(f"   Duration: {duration:.2f} seconds")
    print(f"   Overall RMS: {rms:.3f}")
    print(f"   Active segments: {active_segments}/{len(segments)}")
    
    if active_segments > len(segments) * 0.3:
        print("✅ Audio contains substantial content")
        
        # Try to guess content type
        if rms > 0.1:
            print("🔊 Loud/strong signal - likely contains speech")
        elif rms > 0.05:
            print("🔉 Moderate signal - might be speech")
        else:
            print("🔈 Weak signal - might be whispered speech or noise")
    else:
        print("❌ Audio is mostly silence")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python analyze_audio.py <audio_file.wav>")
        sys.exit(1)
    
    audio_file = Path(sys.argv[1])
    
    if not audio_file.exists():
        print(f"❌ Audio file not found: {audio_file}")
        sys.exit(1)
    
    print(f"🔬 Analyzing Korean TTS Audio\n")
    
    # Run all analyses
    simple_audio_summary(audio_file)
    print()
    has_speech = analyze_audio_spectrum(audio_file)
    print()
    has_modulation = check_audio_envelope(audio_file)
    
    print(f"\n🎯 CONCLUSION:")
    if has_speech and has_modulation:
        print("✅ Audio appears to contain synthesized speech!")
        print("🎤 Your Korean TTS model is generating audio successfully!")
    elif has_speech or has_modulation:
        print("⚠️ Audio contains some speech-like characteristics")
        print("🔧 The model might be working but needs fine-tuning")
    else:
        print("❌ Audio does not appear to contain recognizable speech")
        print("🐛 The model might need debugging or more training")
