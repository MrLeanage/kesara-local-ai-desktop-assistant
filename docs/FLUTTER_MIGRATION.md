# Flutter workspace migration

Phase 1 is an optional read-only Flutter desktop preview. It does not replace
the production launcher or floating Tk companion. No network server or
new Python dependencies are introduced. Python exports an explicit, local
snapshot of performance metadata, excluding evidence and environment fields.
Refresh reloads the snapshot; rerun the exporter to update it.

From the repository root in PowerShell:

    python -m src.performance.export
    $env:KESARA_PERFORMANCE_SNAPSHOT = (Resolve-Path data/performance-snapshot.json).Path
    cd ui
    flutter create --platforms=windows --project-name kesara_workspace .
    flutter pub get
    flutter analyze
    flutter test
    flutter run -d windows

The Windows runner is not checked in yet. Generate it with the Flutter SDK
and review the generated changes before committing. Keep the existing
launcher available for rollback.

Phase 2: authenticated local IPC, streaming chat, action approval, cancellation,
voice and task events. Phase 3: native transparent companion and packaging.
Measure cold start, idle CPU/RAM, active inference latency, UI frame timing,
and functional parity against Tk before switching the default launcher.
Never expose a shell or file operation directly to the UI without existing
approval controls. No API credentials in the Flutter client. Live model
benchmarks remain separate from startup health checks.

This initial source has not been compiled or tested on Windows.
