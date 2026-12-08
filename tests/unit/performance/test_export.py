import json
import tempfile
import unittest
from pathlib import Path
from src.performance.export import export
from src.performance.database import History

class ExportTest(unittest.TestCase):
    def test_excludes_evidence(self):
        with tempfile.TemporaryDirectory() as folder:
            base = Path(folder)
            History(base / "data/performance.sqlite3").record(
                "LLM", "old", "new", "prediction", "abc", "local",
                {"Reasoning":80}, "private evidence")
            snapshot = json.loads(export(base).read_text())
            self.assertEqual(snapshot["records"][0]["grades"], {"Reasoning":80})
            self.assertNotIn("evidence", snapshot["records"][0])
            self.assertIsNone(snapshot["health"])
