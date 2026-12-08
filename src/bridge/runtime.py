"""Start the existing local Ollama runtime when available."""
import os
import subprocess
import time
import urllib.request

def alive():
    try:
        with urllib.request.urlopen("http://127.0.0.1:11434/api/version", timeout=1) as response:
            return response.status == 200
    except OSError:
        return False

def ensure_ollama(base):
    if alive():
        return True
    executable = base / "runtime" / "ollama.exe"
    if not executable.is_file():
        return False
    env = dict(os.environ, OLLAMA_HOST="127.0.0.1:11434",
               OLLAMA_MODELS=str(base / "models"), OLLAMA_NO_CLOUD="1",
               OLLAMA_NUM_PARALLEL="1")
    with (base / "server.log").open("a") as log:
        subprocess.Popen([str(executable), "serve"], env=env, stdout=log, stderr=log,
                         creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    for _ in range(20):
        if alive():
            return True
        time.sleep(.25)
    return False
