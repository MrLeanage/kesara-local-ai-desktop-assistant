"""Verify the configured local model against the server actually serving Kesara."""
import json
import os
import shutil
import subprocess
import urllib.request
from pathlib import Path
from .runtime import ensure_ollama

HOST = "http://127.0.0.1:11434"

def installed_models():
    with urllib.request.urlopen(HOST + "/api/tags", timeout=5) as response:
        return {item["name"] for item in json.load(response)["models"]}

def prepare(base, provider, model):
    if provider != "ollama":
        return
    if not ensure_ollama(base):
        raise RuntimeError("Local Ollama server unavailable. Check runtime and server.log.")
    if model in installed_models():
        return
    bundled = base / "runtime" / "ollama.exe"
    executable = str(bundled) if bundled.is_file() else shutil.which("ollama")
    if not executable:
        raise RuntimeError("Ollama CLI missing; cannot install configured model.")
    print("Downloading missing local model: " + model, flush=True)
    env = dict(os.environ, OLLAMA_HOST="127.0.0.1:11434")
    subprocess.run([executable, "pull", model], env=env, check=True, timeout=3600)
    if model not in installed_models():
        raise RuntimeError("Configured model still missing from the active Ollama server.")

if __name__ == "__main__":
    import model_router
    prepare(Path(__file__).resolve().parents[2], *model_router.chosen_model())
