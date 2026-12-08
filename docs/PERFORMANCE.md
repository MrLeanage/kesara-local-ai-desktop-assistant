# Performance dashboard

Open Performance in the desktop workspace. Refresh reads local SQLite history.
No synthetic grades are seeded. Partial results never receive a weighted total.
Predictions and measurements are independent records; compare only matching
suite versions, workloads, environments and model configurations. The dashboard
shows the latest prediction and measurement independently, not a matched A/B
comparison. Live benchmark scenarios, automated comparison and NVIDIA provider
integration are follow-up work. Do not treat a unit test pass as an AI grade.

Run deterministic tests with:
`python -m unittest discover -s tests/unit/performance -v`

The local database is excluded from Git. Only sanitized benchmark evidence should
be shared; never include prompts, credentials or personal project content.
