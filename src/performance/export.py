"""Export only performance metadata for the Flutter preview."""
import json
import os
from pathlib import Path
from .database import History

def export(base):
    base = Path(base)
    data = base / "data"
    records = History(data / "performance.sqlite3").records()
    try:
        health = json.loads((data / "startup-tests.json").read_text(encoding="utf-8"))
        health = {k: health[k] for k in ("passed", "total", "seconds", "timestamp") if k in health}
    except (OSError, ValueError, TypeError):
        health = None
    fields = ("created", "component", "candidate", "kind", "suite", "grades", "score")
    result = {"records": [{k: r[k] for k in fields} for r in records], "health": health}
    target = data / "performance-snapshot.json"
    temp = data / f"performance-snapshot-{os.getpid()}.tmp"
    temp.write_text(json.dumps(result), encoding="utf-8")
    temp.replace(target)
    return target

if __name__ == "__main__":
    print(export(Path(__file__).resolve().parents[2]))
