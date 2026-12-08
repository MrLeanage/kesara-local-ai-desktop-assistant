import unittest
from pathlib import Path
from unittest.mock import patch
from src.bridge import model_preflight as m

class ModelPreflightTest(unittest.TestCase):
    @patch.object(m, "ensure_ollama")
    def test_cloud_untouched(self, server):
        m.prepare(Path("."), "groq", "example")
        server.assert_not_called()

    @patch.object(m, "installed_models", return_value={"qwen2.5-coder:3b"})
    @patch.object(m, "ensure_ollama", return_value=True)
    @patch.object(m.subprocess, "run")
    def test_present(self, run, server, models):
        m.prepare(Path("."), "ollama", "qwen2.5-coder:3b")
        run.assert_not_called()

    @patch.object(m, "installed_models", side_effect=[set(), {"qwen2.5-coder:3b"}])
    @patch.object(m, "ensure_ollama", return_value=True)
    @patch.object(m.shutil, "which", return_value="ollama")
    @patch.object(m.subprocess, "run")
    def test_missing(self, run, which, server, models):
        m.prepare(Path("."), "ollama", "qwen2.5-coder:3b")
        self.assertEqual(run.call_args.args[0][-2:], ["pull", "qwen2.5-coder:3b"])
        self.assertEqual(run.call_args.kwargs["env"]["OLLAMA_HOST"], "127.0.0.1:11434")

    @patch.object(m, "ensure_ollama", return_value=False)
    def test_unavailable(self, server):
        with self.assertRaises(RuntimeError):
            m.prepare(Path("."), "ollama", "qwen2.5-coder:3b")
