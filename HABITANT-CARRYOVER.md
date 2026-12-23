# Mandatory Habitant release gates

Before retiring regular Termux, migrate and verify native ARM64 Secure Folder equivalents using dynamic PREFIX/HOME, without PRoot or Debian.

- [ ] Native whisper.cpp, base-q5_1 model, FFmpeg, ai-transcribe TXT/SRT/VTT, on-demand execution.
- [ ] Authenticated Audio MCP list/transcribe, restricted media workspace and hardened file handling, shared Ngrok tunnel, remote Claude test.
- [ ] Native Playwright MCP, proxy, Ngrok, tmux launcher/status, uBlock Origin Lite, persistent browser profiles/logins.
- [ ] ANGLE OpenGL/Zink/Turnip Adreno 840 hardware WebGL/WebGPU and sustained MuseVideo stability.
- [ ] Watchdog with three failures, graceful shutdown, 60-second wait, no overlapping browsers, pause control and tested recovery.
- [ ] 429/Retry-After monitoring; implement persistent SQLite queue, adaptive cooldown enforcement and generation reconciliation (still pending).
- [ ] Verify ChatGPT, MuseVideo, Meta AI, uploads/downloads, audio, restarts and resource use.

## Live audio and musical analysis (mandatory carryover)

- [ ] On-demand browser audio capture through PulseAudio sink monitor; verify actual Chromium routing and capture. Regular Termux exposes OpenSL_ES_sink.monitor; live ai-listen script was supplied but installation and transcription have not been confirmed.
- [ ] Microphone capture only with explicit user consent and Android permissions; currently no microphone source exposed in regular Termux PulseAudio.
- [ ] Native ai-listen browser/mic/status/stop/text controls, bounded chunk queue and session duration, reliable child-process cleanup, private temporary files, no always-on recording. Reuse existing Whisper model and verify transcription latency, dropped chunks and resource use.
- [ ] Local audio analysis: pitch/frequency and note estimates, monophonic melody contour, tempo/beat estimates, rhythm, loudness and spectral characteristics; document limitations for polyphonic music and mixed audio. No claim that Claude directly hears sound.
- [ ] Authenticated Audio MCP tools for consented start/stop/status and bounded transcript/audio-feature retrieval; disclose capture scope, keep raw audio local by default, no background capture after stop, test remote Claude interpretation and audio/video timing.
- [ ] Verify complete workflow in native ARM64 Secure Folder, with no additional always-running AI service or duplicate model download. Existing file transcription must continue working.

All live audio and musical analysis gates remain pending verification; this checklist records requirements, not completed implementations.

Never commit credentials. Regular Termux must remain until all gates pass.
