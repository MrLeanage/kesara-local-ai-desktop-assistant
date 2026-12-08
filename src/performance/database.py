"""Local append-only performance records; no prompts or credentials stored."""
import sqlite3
import json
from contextlib import closing
from datetime import datetime, timezone
from pathlib import Path
from .scoring import overall, SUITE

class History:
    def __init__(self, path):
        self.path = Path(path)
        self.path.parent.mkdir(parents=True, exist_ok=True)
        with closing(self.connect()) as db, db:
            db.execute("""CREATE TABLE IF NOT EXISTS records (
                id INTEGER PRIMARY KEY, created TEXT NOT NULL, component TEXT NOT NULL,
                previous TEXT NOT NULL, candidate TEXT NOT NULL, kind TEXT NOT NULL,
                suite TEXT NOT NULL, commit_sha TEXT NOT NULL, environment TEXT NOT NULL,
                grades TEXT NOT NULL, score REAL, evidence TEXT NOT NULL)""")

    def connect(self):
        db = sqlite3.connect(self.path, timeout=5)
        db.row_factory = sqlite3.Row
        return db

    def record(self, component, previous, candidate, kind, commit_sha, environment, grades, evidence):
        if kind not in ("prediction", "baseline", "measurement", "rollback", "accepted", "rejected"):
            raise ValueError("Invalid record type")
        if not all(isinstance(v,str) and v.strip() for v in (component, candidate, commit_sha, environment, evidence)):
            raise ValueError("Missing provenance")
        score = overall(grades)
        with closing(self.connect()) as db, db:
            return db.execute("INSERT INTO records (created,component,previous,candidate,kind,suite,commit_sha,environment,grades,score,evidence) VALUES (?,?,?,?,?,?,?,?,?,?,?)",
                (datetime.now(timezone.utc).isoformat(),component,previous,candidate,kind,SUITE,commit_sha,environment,json.dumps(grades),score,evidence)).lastrowid

    def records(self):
        with closing(self.connect()) as db:
            return [dict(row) | {"grades":json.loads(row["grades"])} for row in db.execute("SELECT * FROM records ORDER BY id DESC")]
