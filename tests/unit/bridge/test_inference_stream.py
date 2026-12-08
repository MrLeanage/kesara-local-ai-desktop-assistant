import json
import tempfile
import threading
import unittest
from pathlib import Path
from unittest.mock import patch
import kesara

class Response(list):
    def __enter__(self):
        return self
    def __exit__(self, *args):
        return False

class InferenceStreamTest(unittest.TestCase):
    def test_completed_stream(self):
        raw = '{"action":"answer","text":"Hello"}'
        response = Response([json.dumps({"message":{"content":raw},"done":True}).encode()])
        with tempfile.TemporaryDirectory() as folder, patch.object(kesara,"BASE",Path(folder)), patch.object(kesara.urllib.request,"urlopen",return_value=response):
            self.assertEqual(kesara.request_ollama([],lambda _:None),raw)

    def test_incomplete_stream(self):
        with patch.object(kesara.urllib.request,"urlopen",return_value=Response([])):
            with self.assertRaisesRegex(RuntimeError,"ended before"):
                kesara.request_ollama([],lambda _:None)

    def test_cancelled_stream(self):
        cancelled=threading.Event()
        cancelled.set()
        with patch.object(kesara.urllib.request,"urlopen",return_value=Response([b'{}'])):
            with self.assertRaises(InterruptedError):
                kesara.request_ollama([],lambda _:None,cancelled=cancelled)
