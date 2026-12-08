# Full Flutter migration gate

The headless bridge reuses Kesara's existing run_turn and ChatHistory.
It uses child-process stdio, not a public network service. Every proposed
action is explicitly approved or denied; no remembered grants are applied
in this initial bridge. Cancellation prevents subsequent actions but cannot
forcibly stop an already executing legacy command. Conversation transcripts
are persisted; model tool state is not reconstructed on reopening.

Before replacing Start Kesara.cmd, validate chat streaming, history, project
selection, cancellation, action approvals, voice dictation and review,
speech playback, wake word, camera gestures, native companion windows,
settings, performance events, startup checks and packaging on Windows.
Do not remove Tkinter or switch the launcher before parity and test gates.
Coverage target: 100% for deterministic Python and Dart modules, with
separate Windows end-to-end tests and performance comparison.

Run bridge tests from the repository root:
    python -m unittest discover -s tests/unit/bridge -v

This is the initial backend extraction, not full UI replacement.
