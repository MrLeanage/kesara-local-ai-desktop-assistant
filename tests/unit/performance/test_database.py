import tempfile
import unittest
from pathlib import Path
from src.performance.database import History

class HistoryTest(unittest.TestCase):
    def test_persistence_and_separation(self):
        with tempfile.TemporaryDirectory() as folder:
            path=Path(folder)/"history.db"
            history=History(path)
            for kind,grade in (("prediction",90),("measurement",70)):
                history.record("LLM","old","new",kind,"abc","fixture",{"Reasoning":grade},"test evidence")
            rows=History(path).records()
            self.assertEqual([r["kind"] for r in rows],["measurement","prediction"])
            self.assertEqual([r["grades"]["Reasoning"] for r in rows],[70,90])
            self.assertIsNone(rows[0]["score"])
    def test_invalid_kind(self):
        with tempfile.TemporaryDirectory() as folder:
            with self.assertRaises(ValueError):
                History(Path(folder)/"db").record("LLM","old","new","unknown","abc","fixture",{},"test")
