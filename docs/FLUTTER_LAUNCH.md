# One-command Flutter preview launcher

From the repository root in PowerShell:

    & ".\Start Kesara Flutter.cmd"

Requires an existing Kesara Python virtual environment, Flutter on PATH,
and a working Windows desktop C++ toolchain. On first run, the launcher
generates Windows runner files if absent, resolves dependencies, runs the
bridge and performance unit tests, exports local benchmark data, runs
Flutter analysis and widget tests with coverage, then launches the preview.
A failed command stops the sequence. Existing Windows runner files are not
regenerated on subsequent runs.

For quicker preview launches after validation:

    & ".\Start Kesara Flutter.cmd" -SkipChecks

This bypasses validation, not dependency preparation. It is intended only
for development iteration. The production Tkinter launcher remains intact.
The preview does not yet have full Flutter chat, voice, or companion parity.
The launcher is not yet validated on Windows; coverage output is not proof
of 100% coverage.

The launcher creates a missing .venv using installed Python 3.13. The preview bridge and performance tests use the standard library; full voice dependencies still require the existing setup instructions.

## Existing process preflight
The launcher closes existing Flutter windows from this checkout before setup and again before building. It waits up to five seconds for graceful shutdown. If a window refuses to close, save work and close it manually, or pass `-ForceRestart` to permit termination of the matched process. Other checkouts and unrelated Python/Ollama processes are not terminated. A lock held by another program still requires investigation.
