# Flutter migration status

The private child-process bridge now connects the Flutter workspace to the
existing Python agent, including chat, streamed responses, one-time approval,
cancellation, persistent transcripts, project selection, manual voice dictation
and optional spoken replies. Dictation is reviewed before sending. Voice uses
the existing Python dependencies and may require setup via requirements-lock.txt.
Ollama starts when the bundled runtime is available.

Remaining parity: persistent approval policies, provider and microphone settings,
memory editor, name activation, camera gestures, continuous voice conversations,
native floating companion, live performance refresh, low-priority startup checks,
packaging and launcher cutover. The existing Tkinter UI remains available.

No 100% coverage claim: Windows validation, integration tests and coverage
measurement are required before replacing the production launcher.
