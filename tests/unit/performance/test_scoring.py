import unittest
from src.performance.scoring import overall, WEIGHTS

class ScoringTest(unittest.TestCase):
    def test_complete(self):
        self.assertEqual(overall(dict.fromkeys(WEIGHTS,80)),80)
    def test_incomplete(self):
        self.assertIsNone(overall({"Reasoning":80}))
    def test_invalid(self):
        for grades in ({"unknown":5},{"Reasoning":101},{"Reasoning":True},{"Reasoning":float("nan")}):
            with self.assertRaises(ValueError):
                overall(grades)
