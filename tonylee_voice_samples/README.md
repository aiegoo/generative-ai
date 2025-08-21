# Tony Lee Korean Voice Samples

Generated from Tony Lee's voice model trained with TextyMcSpeechy Piper training system.

## Training Information
- **Voice Model**: Tony Lee Korean TTS
- **Training Data**: 50 Korean phrases from `my_korean_voice_2025` dataset
- **Training Method**: Piper TTS with CPU acceleration
- **Model Quality**: Medium quality, batch_size=1, stable training

## Sample Files

### Latest Model (Epoch 22) - **RECOMMENDED**
- **`tonylee_v22_final_test.wav`** - Korean test phrase: "안녕하세요, 모델 테스트입니다." (Hello, this is a model test)
- **`greeting.wav`** - Simple greeting: "안녕하세요" (Hello)
- **`english_test.wav`** - English test: "Hello, this is Tony Lee speaking Korean"

### Extended Samples
- **`tonylee_test_audio.wav`** - Long Korean phrase: "안녕하세요, 저는 토니 리입니다. 한국어 텍스트를 음성으로 변환하는 테스트입니다." (Hello, I am Tony Lee. This is a test converting Korean text to speech)
- **`tonylee_long_test.wav`** - Extended test sample with varied content

### Earlier Training Progress
- **`tonylee_korean_v19_test.wav`** - Sample from epoch 19 (for comparison with final model)

## Model Performance
- **Training Epochs**: 22 completed (from planned 100 epochs)
- **Loss Progression**: Started at ~105, reduced to ~20-25 range by epoch 22
- **Voice Quality**: Clear Korean pronunciation with Tony Lee's voice characteristics
- **Language Support**: Primary Korean, functional English

## Usage
These samples demonstrate the voice quality achievable with:
- 50 training phrases
- 22 training epochs (~2 hours training time)
- CPU-based training (stable, no GPU errors)
- Proper phoneme mapping and model export

## Technical Details
- **Sample Rate**: 22050 Hz
- **Format**: WAV files
- **Model Size**: 61MB (.onnx)
- **Export Method**: Reproducible checkpoint-to-model script
- **Config**: Complete phoneme_id_map included

Generated on: August 21, 2025
Training System: TextyMcSpeechy Piper in Docker container
