# Holographic presence and Windows branding

The Flutter workspace renders a procedural humanoid hologram using CustomPainter.
It responds to task activity, listening and speaking, with microphone-level
waveform data. Mouth motion is stylized, not phoneme-accurate lip sync.
Idle animation is disabled; reduced-motion settings remain respected.
The Windows launcher applies the repository's existing kesara.ico and changes
the native window title to Kesara, for existing and new generated runners.
The launcher checks voice imports and attempts pinned dependency installation
only when missing; failures are reported without intentionally blocking text chat.
Model download and microphone access still require local validation.
