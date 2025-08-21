# Korean TTS Production Platform

🇰🇷 **Production-ready Korean Text-to-Speech system using trained Piper models**

## 📁 Directory Structure

```
my-korean-platform/
├── models/           # Trained ONNX models (.onnx, .onnx.json)
├── dataset/          # Korean voice dataset (training data)
├── inference/        # TTS inference scripts
├── scripts/          # Testing and utility scripts
└── README.md         # This file
```

## 🚀 Quick Start

### 1. Korean TTS Synthesis

```bash
# Basic usage
python3 inference/korean_tts.py "안녕하세요! 한국어 음성 합성입니다."

# Custom output file
python3 inference/korean_tts.py "오늘 날씨가 좋습니다." -o weather.wav

# Specify model
python3 inference/korean_tts.py "감사합니다." -m models/my_korean_model.onnx
```

### 2. Test the System

```bash
# Run comprehensive tests
./scripts/test_korean_tts.sh
```

## 📊 Model Information

- **Language**: Korean (ko)
- **Sample Rate**: 22,050 Hz
- **Format**: 16-bit PCM WAV
- **Architecture**: Single-speaker Piper VITS
- **Training Data**: 50 Korean phrases (gTTS-generated)

## 🎯 Features

✅ **Offline Operation** - No internet required after model training  
✅ **High Quality** - 22kHz sample rate for clear audio  
✅ **Fast Inference** - Optimized ONNX models  
✅ **Korean Language** - Native Korean text processing  
✅ **Production Ready** - Robust error handling and logging  

## 🔧 Requirements

```bash
pip install piper-tts
```

## 📈 Usage Examples

### Python API

```python
from inference.korean_tts import KoreanTTS

# Initialize TTS
tts = KoreanTTS()

# Synthesize speech
tts.synthesize("안녕하세요!", "hello.wav")
```

### Command Line

```bash
# Simple synthesis
python3 inference/korean_tts.py "한국어 텍스트"

# Batch processing
echo "안녕하세요" | python3 inference/korean_tts.py
```

## 🎵 Audio Output

- **Format**: WAV (16-bit PCM)
- **Sample Rate**: 22,050 Hz
- **Channels**: Mono
- **Quality**: Production-ready Korean speech

## 🔄 Model Updates

To update with new trained models:

1. Copy new `.onnx` and `.onnx.json` files to `models/`
2. Run `./scripts/test_korean_tts.sh` to validate
3. The inference script automatically detects new models

## 📝 Notes

- Models trained on gTTS-generated Korean dataset
- Can be replaced with personal voice models later
- Compatible with Piper TTS ecosystem
- Optimized for Korean language characteristics

---

**🇰🇷 Ready for Korean TTS production deployment!**
