# 🇰🇷 Unified Korean TTS Stack Reference

Date: 2025-08-17  
Scope: Dataset → Training → Models → Inference → API/UI → Deployment

Environment Assumption: Python 3.10+ via conda (e.g. existing env such as ai-cplus-dev or dedicated kor-tts-env). See Section 12 for setup.

---
## 1. Core Directory Layout
```
TextyMcSpeechy/
├── datasets/
│   ├── my_korean_voice/            # 50‑phrase base dataset (collect script)
│   │   ├── metadata.csv
│   │   └── wavs/*.wav
│   └── speaker_001_yourname/       # Personal voice dataset target (for fast training)
│       ├── metadata.csv
│       └── wavs/*.wav
├── train_korean_fast.sh            # Fast-track training pipeline (PyTorch stub + ONNX placeholder)
├── deploy_korean_production.sh     # (Planned) Deployment script hook
├── production/
│   └── my-korean-platform/
│       ├── models/
│       │   ├── korean_voice_model.onnx            # Placeholder ONNX (export stub)
│       │   ├── korean_voice_model.onnx.json       # Model config (sample_rate, language)
│       │   ├── korean_voice_model.json            # (Legacy / supplemental config)
│       │   └── dataset/
│       │       ├── metadata.csv                   # 50 phrase metadata (filename|text)
│       │       ├── speaker_info.json              # Speaker meta (id mapping)
│       │       └── wavs/*.wav                     # Copied/generated dataset audio
│       ├── inference/
│       │   ├── korean_tts_gtts.py                 # Runtime dataset+gTTS hybrid inference
│       │   └── korean_tts.py                      # (Alt / future impl placeholder)
│       ├── scripts/
│       │   ├── test_korean_tts_working.sh         # Comprehensive dataset + new text test
│       │   ├── test_korean_tts.sh                 # Basic legacy test (may be superseded)
│       │   ├── smoke_health_launch.sh             # Multi-service smoke (API, UI, TTS)
│       │   └── ... (service/orchestration scripts)
│       ├── launch_korean_tts_stack.sh             # Unified launcher (Audio API + Interface)
│       ├── serve_interface.py                     # Static HTML server (port 8208 default)
│       ├── start_interface.py                     # Static HTML server (alt, port 8212 default)
│       ├── scripts/run_audio_api.py               # FastAPI service (STT/TTS + /ui/integrated)
│       ├── frontend/templates/
│       │   └── integrated_voice_recording.html    # Dynamic port probing UI (8210/8208/8205)
│       ├── audio_cache/tts/ (runtime)             # Cached synthesized gTTS WAVs
│       ├── INTEGRATION_SUCCESS_REPORT.md          # Prior integration status
│       ├── KOREAN_TTS_DEPLOYMENT_COMPLETE.md      # Deployment success doc
│       └── ENHANCED_KOREAN_TTS_STATUS.md          # Enhanced TTS caching status
└── UNIFIED_KOREAN_TTS_STACK_REFERENCE.md          # (This document)
```

---
## 2. Component Overview
| Layer | Purpose | Key Files |
|-------|---------|-----------|
| Dataset Collection | Build 50 baseline phrases or personal voice | `collect_korean_dataset.sh` (root), `datasets/*/metadata.csv` |
| Training (Fast) | Prototype training + placeholder ONNX | `train_korean_fast.sh`, generated `korean_voice_model.onnx*` |
| Models | Store trained / placeholder assets + dataset | `production/my-korean-platform/models/` |
| Inference | Offline dataset lookup → gTTS fallback | `inference/korean_tts_gtts.py` |
| API Service | Unified STT/TTS + integrated UI route | `scripts/run_audio_api.py` |
| Static Interface | Lightweight HTML serving only | `serve_interface.py`, `start_interface.py` |
| Integrated UI | Browser test & recording interface | `frontend/templates/integrated_voice_recording.html` |
| Launch & Smoke | Orchestrate & verify stack health | `launch_korean_tts_stack.sh`, `scripts/smoke_health_launch.sh` |
| Testing | Validate offline hits + fallback path | `scripts/test_korean_tts_working.sh` |
| Caching | Persistent gTTS WAV storage | `audio_cache/tts/` (runtime) |

---
## 3. Ports & Execution Modes
| Port | Service | Launch Method |
|------|---------|---------------|
| 8205 / 8208 | Audio API (FastAPI) | `AUDIO_API_PORT=8208 python scripts/run_audio_api.py` |
| 8210 (current) | Production Audio API (report reference) | Via env export before launch |
| 8208 | Static interface (`serve_interface.py`) | `python serve_interface.py` |
| 8212 | Alt static interface (`start_interface.py`) | `python start_interface.py` |
| Dynamic (UI detect) | UI probes ports | JS: `[8210, 8208, 8205]` |

Canonical Recommendation: Standardize on AUDIO_API_PORT=8210 (API) and INTERFACE_PORT=8212 (static UI) to reduce drift. Keep legacy probe list until all docs updated.

---
## 4. Execution Cheat Sheet
Activate Environment First (example):
```bash
conda activate ai-cplus-dev  # or: conda create -n kor-tts-env python=3.11 -y
```
### Launch Full Stack (API + UI)
```bash
cd production/my-korean-platform
./launch_korean_tts_stack.sh \
  AUDIO_API_PORT=8210 INTERFACE_PORT=8212 OPEN_BROWSER=1
```

### Start FastAPI Only (with integrated /ui/integrated route)
```bash
AUDIO_API_PORT=8208 python scripts/run_audio_api.py
# Browse: http://localhost:8208/ui/integrated
```

### Start Static Interface Only
```bash
python serve_interface.py              # Port 8208
# OR
INTERFACE_PORT=8212 python start_interface.py
```

### Run Production Test Suite
```bash
cd production/my-korean-platform
./scripts/test_korean_tts_working.sh
```

### Inference Direct (Dataset → gTTS fallback)
```bash
python production/my-korean-platform/inference/korean_tts_gtts.py "안녕하세요." -o hello.wav
python production/my-korean-platform/inference/korean_tts_gtts.py "새로운 한국어 문장" -o new.wav
```

### Collect / Extend Personal Voice Dataset
```bash
# Non-interactive auto-record via API (limit example)
collect_korean_dataset.sh --method 2 --limit 10 --no-emoji
# Manual recording guidance
collect_korean_dataset.sh --method 3
```

### Fast-Track Training (personal voice)
```bash
./train_korean_fast.sh
# Outputs: production/my-korean-platform/models/korean_voice_model.onnx*
```

Absolute Path Variant (from anywhere):
```bash
cd /home/hsyyu/repo/TextyMcSpeechy/production/my-korean-platform
conda activate ai-cplus-dev
./train_korean_fast.sh
```

---
## 5. Data Flow Summary
1. User inputs Korean text (API or inference script).
2. Inference checks dataset metadata for exact/partial match.
3. If match → copy existing WAV (engine: korean-offline / dataset).
4. Else → gTTS synthesis → store in `audio_cache/tts/` (and return engine gtts / gtts-cache on reuse).
5. FastAPI exposes `/api/v1/tts` (same logic + JSON response includes `engine`, `cache_hit`).
6. UI probes `/api/v1/tts/ping` then POSTs to `/api/v1/tts`.

---
## 6. Key Endpoints (FastAPI Service)
| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/health` | GET | Service health summary |
| `/api/v1/tts` | POST | Text → Speech (dataset/gTTS/piper/coqui/placeholder) |
| `/api/v1/tts/ping` | GET | Lightweight liveness + engine order |
| `/api/v1/tts/stats` | GET | Cache statistics snapshot |
| `/api/v1/tts/cache/clear` | POST | Clear cached synthesized WAVs |
| `/api/v1/stt` | POST | Speech to text (faster-whisper) |
| `/ui/integrated` | GET | Integrated UI HTML (only via FastAPI run) |
| `/tts/<file>` | GET | Served synthesized/dataset audio files |

Endpoint Verification Checklist (POST /api/v1/tts example payload):
```json
{ "text": "안녕하세요.", "language": "ko" }
```
Expected JSON fields: engine, text, audio_url, language, speaker, latency_ms, cache_hit (if stats integrated).

---
## 7. Caching Logic (Option C)
Priority: `korean-offline` → `gtts-cache` → `gtts` → `piper` → `coqui-xtts` → `placeholder`
- Cache key: sanitized text + md5(10) → `cached_<safe>_<hash>.wav`
- Folder: `production/my-korean-platform/audio_cache/tts/`
- Stats: `/api/v1/tts/stats` returns hits, misses, hit rate.

---
## 8. Personal Voice Path
| Step | Action | Script |
|------|--------|--------|
| 1 | Record phrases (50 baseline or more) | `collect_korean_dataset.sh` |
| 2 | (Optional) Silence trim / QC | (future helper) |
| 3 | Fast-track training | `train_korean_fast.sh` |
| 4 | Deploy model artifacts | `deploy_korean_production.sh` (future) |
| 5 | Validate | `scripts/test_korean_tts_working.sh` |

---
## 9. Operational Tips
- Use `launch_korean_tts_stack.sh` for a one-shot start (cleans stale ports).
- For systemd, wrap the launcher and ensure working directory = `production/my-korean-platform`.
- Keep model JSON + placeholder ONNX versioned; replace ONNX after real export.
- Add `.dockerignore` entries for large wav/model artifacts when containerizing.

---
## 10. Immediate TODO Opportunities
| Area | Suggestion |
|------|------------|
| Model Export | Replace placeholder ONNX with real exporter (torch.onnx.export) |
| Silence Trim | Add preprocessing script for dataset WAV normalization & trim |
| Metrics | Prometheus endpoint for TTS/STT request counts & cache stats |
| Logging | Structured JSON logs (engine, latency_ms, cache_hit) |
| Validation | Latency regression test + waveform duration check |
| Personal Voice | Add script to auto-generate metadata from filenames |
| Deployment | Create `deploy_korean_production.sh` if not present / finalize |

Additional Env / Ops Ideas:
- Conda Env Lock: `conda env export --from-history > env_kor_tts_minimal.yml`
- Requirements Freeze: `pip freeze > production/my-korean-platform/requirements.lock`
- Systemd Unit: See Section 12 for template.

---
## 11. Quick Health Commands
```bash
# Check cache stats
curl -s localhost:8208/api/v1/tts/stats | jq

# Generate phrase twice (second should be cache)
curl -s -X POST localhost:8208/api/v1/tts -H 'Content-Type: application/json' -d '{"text":"안녕하세요.","language":"ko"}' | jq
curl -s -X POST localhost:8208/api/v1/tts -H 'Content-Type: application/json' -d '{"text":"안녕하세요.","language":"ko"}' | jq

# STT empty file test (expect 400)
: > empty.wav; curl -s -o /dev/null -w '%{http_code}\n' -F 'audio_file=@empty.wav' localhost:8208/api/v1/stt
```

If using canonical ports 8210/8212 adjust commands accordingly.

---
## 12. Environment & Deployment Orientation
### Conda Environment
Choose existing env (ai-cplus-dev) or create a dedicated one:
```bash
conda create -n kor-tts-env python=3.11 -y
conda activate kor-tts-env
pip install -r production/my-korean-platform/requirements.txt
```

Optional minimal export:
```bash
conda env export --from-history > env_kor_tts_minimal.yml
```

### Systemd (Optional) Example
`/etc/systemd/system/korean-tts.service`:
```
[Unit]
Description=Korean TTS FastAPI
After=network.target

[Service]
Type=simple
WorkingDirectory=/home/hsyyu/repo/TextyMcSpeechy/production/my-korean-platform
Environment=AUDIO_API_PORT=8210
Environment=INTERFACE_PORT=8212
ExecStart=/home/hsyyu/miniconda3/envs/ai-cplus-dev/bin/python scripts/run_audio_api.py
Restart=on-failure
User=hsyyu

[Install]
WantedBy=multi-user.target
```
Enable:
```bash
sudo systemctl daemon-reload
sudo systemctl enable --now korean-tts.service
```

### Orientation Quick Start (Absolute Paths)
```bash
cd /home/hsyyu/repo/TextyMcSpeechy/production/my-korean-platform
conda activate ai-cplus-dev
./launch_korean_tts_stack.sh AUDIO_API_PORT=8210 INTERFACE_PORT=8212
xdg-open http://localhost:8210/ui/integrated || true
```

### Troubleshooting Table
| Symptom | Check | Fix |
|---------|-------|-----|
| `/api/v1/tts/ping` 404 | Wrong port/API not running | Confirm `ps -ef | grep run_audio_api` |
| engine not `korean-offline` for known phrase | Dataset not mounted | Verify `models/dataset/wavs` and metadata.csv path |
| Repeated gTTS latency | Cache folder perms | Ensure `audio_cache/tts` writable |
| UI can't connect | Port mismatch | Update probe list or export canonical ports |
| Offline flag false in ping | Wrapper import path | Ensure `korean_tts_wrapper.py` in PYTHONPATH (production dir root) |

---
**Status:** Unified reference assembled.  
**Next:** Specify enhancements you want automated (export, silence trimming, systemd units) and I can implement.  

