#!/usr/bin/env python3
"""
Audio Transcription Tool
========================
Transcribe the generated Korean audio to verify what was actually said
"""

import speech_recognition as sr
import sys
from pathlib import Path

def transcribe_audio(audio_file):
    """Transcribe audio file to text"""
    
    # Initialize recognizer
    r = sr.Recognizer()
    
    try:
        # Load audio file
        print(f"🎧 Loading audio file: {audio_file}")
        
        with sr.AudioFile(str(audio_file)) as source:
            # Record the audio data
            audio_data = r.record(source)
            print(f"✅ Audio loaded successfully")
            
            # Try different recognition engines
            print("\n🔍 Attempting transcription with different engines:")
            
            # Try Google (supports Korean)
            try:
                result = r.recognize_google(audio_data, language='ko-KR')
                print(f"📝 Google (Korean): '{result}'")
                return result
            except Exception as e:
                print(f"❌ Google Korean failed: {e}")
            
            # Try Google (English fallback)
            try:
                result = r.recognize_google(audio_data, language='en-US')
                print(f"📝 Google (English): '{result}'")
                return result
            except Exception as e:
                print(f"❌ Google English failed: {e}")
            
            # Try Sphinx (offline)
            try:
                result = r.recognize_sphinx(audio_data)
                print(f"📝 Sphinx (offline): '{result}'")
                return result
            except Exception as e:
                print(f"❌ Sphinx failed: {e}")
                
        print("❌ All transcription methods failed")
        return None
        
    except Exception as e:
        print(f"❌ Error loading audio: {e}")
        return None

def analyze_audio_properties(audio_file):
    """Analyze basic audio properties"""
    try:
        from pydub import AudioSegment
        
        audio = AudioSegment.from_wav(str(audio_file))
        
        print(f"\n📊 Audio Properties:")
        print(f"   Duration: {len(audio)/1000:.2f} seconds")
        print(f"   Sample Rate: {audio.frame_rate} Hz")
        print(f"   Channels: {audio.channels}")
        print(f"   Sample Width: {audio.sample_width} bytes")
        print(f"   Frame Count: {audio.frame_count()}")
        print(f"   Max Amplitude: {audio.max}")
        
        # Check if audio has actual content (not silence)
        if audio.max > 100:  # Some reasonable threshold
            print(f"✅ Audio contains signal (max amplitude: {audio.max})")
        else:
            print(f"⚠️ Audio might be mostly silence (max amplitude: {audio.max})")
            
    except Exception as e:
        print(f"❌ Error analyzing audio: {e}")

if __name__ == "__main__":
    if len(sys.argv) != 2:
        print("Usage: python transcribe_audio.py <audio_file.wav>")
        sys.exit(1)
    
    audio_file = Path(sys.argv[1])
    
    if not audio_file.exists():
        print(f"❌ Audio file not found: {audio_file}")
        sys.exit(1)
    
    print(f"🎤 Transcribing Korean TTS Audio")
    print(f"📁 File: {audio_file}")
    print(f"📏 Size: {audio_file.stat().st_size:,} bytes")
    
    # Analyze audio properties
    analyze_audio_properties(audio_file)
    
    # Transcribe audio
    result = transcribe_audio(audio_file)
    
    if result:
        print(f"\n🎯 TRANSCRIPTION RESULT: '{result}'")
    else:
        print(f"\n❌ Could not transcribe audio")
        print("This might be because:")
        print("  • The audio quality is too low")
        print("  • The voice is too synthetic for recognition")
        print("  • The Korean pronunciation doesn't match standard patterns")
        print("  • The audio is mostly silence or noise")
