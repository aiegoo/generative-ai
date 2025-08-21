# Korean Voice Recording Guide

## 🎯 Welcome to the Korean Voice Dataset Project!

Thank you for participating in our custom Korean voice model creation. This guide will help you record high-quality audio for training a personalized Korean TTS system.

---

## 🎤 Recording Setup

### Required Equipment
- **Computer/Laptop** with microphone input
- **Microphone**: Built-in laptop mic OK, external USB mic preferred
- **Quiet Environment**: Bedroom, office, or any quiet room
- **Recording Software**: Audacity (free) or any audio recorder

### Software Installation
**Audacity (Recommended - Free)**:
- Windows: Download from https://www.audacityteam.org/
- Mac: Download from App Store or audacityteam.org
- Linux: `sudo apt install audacity`

---

## ⚙️ Recording Settings

### Audio Format (IMPORTANT!)
- **Sample Rate**: 22050 Hz
- **Bit Depth**: 16-bit
- **Channels**: Mono (single channel)
- **Format**: WAV

### Audacity Settings
1. Go to **Edit → Preferences → Quality**
2. Set **Default Sample Rate**: 22050 Hz
3. Set **Default Sample Format**: 16-bit
4. Go to **Edit → Preferences → Recording**
5. Set **Channels**: 1 (Mono)

---

## 🎯 Recording Process

### Before You Start
1. **Find a quiet room** - minimal background noise
2. **Position microphone** 6-12 inches from your mouth
3. **Test recording** - record "테스트" and listen back
4. **Check levels** - speak normally, avoid clipping (red bars)

### Recording Steps
1. **Read the phrase** silently first
2. **Click Record** in Audacity
3. **Speak clearly** and naturally in Korean
4. **Stop recording** after the phrase
5. **Listen back** to check quality
6. **Export as WAV** with filename from metadata.csv

### File Naming
- Save each recording with the exact filename from metadata.csv
- Example: `0001.wav`, `0002.wav`, etc.
- Place all files in the `wavs/` folder

---

## 📝 Korean Phrases to Record

Record all 50 phrases from `metadata.csv`:

```
0001.wav → "안녕하세요."
0002.wav → "오늘 날씨가 참 좋습니다."
0003.wav → "저는 한국어를 배우고 있습니다."
... (continue with all 50)
```

### Pronunciation Tips
- **Speak naturally** - don't over-enunciate
- **Normal pace** - not too fast or slow
- **Clear pronunciation** - but maintain natural flow
- **Consistent volume** - same distance from microphone

---

## ⏱️ Recording Sessions

### Recommended Schedule
- **Session 1**: Record phrases 1-15 (about 20 minutes)
- **Session 2**: Record phrases 16-30 (about 20 minutes)
- **Session 3**: Record phrases 31-45 (about 20 minutes)
- **Session 4**: Record phrases 46-50 (about 10 minutes)

### Session Tips
- **Take breaks** between sessions to avoid vocal fatigue
- **Same environment** for all sessions
- **Same time of day** if possible (voice consistency)
- **Hydrate** - drink water, avoid caffeine/dairy before recording

---

## ✅ Quality Checklist

Before submitting, check each recording:
- [ ] Correct filename (matches metadata.csv)
- [ ] 22050 Hz, 16-bit, mono WAV format
- [ ] 5-10 seconds duration
- [ ] Clear pronunciation
- [ ] Minimal background noise
- [ ] Consistent volume level
- [ ] No clipping or distortion

---

## 📦 Submission

### What to Send Back
1. **All 50 WAV files** in the `wavs/` folder
2. **Updated speaker_info.json** with your details
3. **Any recording notes** or issues encountered

### How to Send
- **Zip the entire folder** and email
- **Cloud storage** (Google Drive, Dropbox) with shared link
- **USB drive** if meeting in person

---

## 🆘 Troubleshooting

### Common Issues

**"My recordings sound muffled"**
- Check microphone is not blocked
- Increase input volume in system settings
- Move closer to microphone (6-8 inches)

**"Background noise in recordings"**
- Find quieter room
- Turn off air conditioning/fans
- Record late at night or early morning
- Use noise reduction in Audacity

**"Volume too low/high"**
- Adjust input levels in system settings
- Maintain consistent distance from microphone
- Use Audacity's amplify effect if needed

**"Clipping/distortion"**
- Reduce input volume
- Move slightly further from microphone
- Speak at normal volume (don't shout)

### Audio Format Issues
If your files aren't in the right format:
1. Open in Audacity
2. Go to **Tracks → Resample** → 22050 Hz
3. Go to **Tracks → Mix → Mix and Render** (for mono)
4. **File → Export → Export as WAV**
5. Choose 16-bit PCM

---

## 🎯 Why This Matters

Your recordings will be used to:
- **Create a custom Korean TTS voice** that sounds like you
- **Improve Korean language learning** tools
- **Enable voice conversion** between team members
- **Build personalized language practice** applications

**Quality recordings = Better voice models!**

---

## 📞 Support

If you have questions or issues:
- **Email**: [your-email@domain.com]
- **Chat**: [preferred contact method]
- **Phone**: [if applicable]

**Estimated time**: 1-2 hours total (spread across multiple sessions)
**Deadline**: [set appropriate deadline]

Thank you for contributing to our Korean voice dataset! 🎉
