"""Headless session using the existing approval-based agent."""
import threading
from pathlib import Path
import uuid

class Session:
    def __init__(self, core, history, emit):
        self.core = core
        self.history = history
        self.emit = emit
        self.cwd = core.PROJECTS.resolve()
        self.conversation = None
        self.saved_project = str(self.cwd)
        self.messages = []
        self.cancelled = threading.Event()
        self.lock = threading.RLock()
        self.worker = None
        self.pending = None
        self.voice_worker = None
        self.voice_cancel = threading.Event()
        self.speaker = None
        self.speech_worker = None

    def notify(self, kind, value):
        self.emit({"event": kind, "value": value})

    def select(self, conversation):
        with self.lock:
            if self.worker is not None:
                raise RuntimeError("A task is running")
            if not self.history.exists(conversation):
                raise ValueError("Conversation does not exist")
            project = self.history.project(conversation)
            self.saved_project = project
            self.cwd = Path(project).resolve() if project and Path(project).is_dir() else None
            self.conversation = conversation
            self.messages = []
            return self.history.messages(conversation)

    def new(self, path=None):
        with self.lock:
            if self.worker is not None:
                raise RuntimeError("A task is running")
            folder = Path(path).resolve() if path else (self.cwd or self.core.PROJECTS.resolve())
            if not folder.is_dir():
                raise ValueError("Project folder unavailable")
            self.cwd = folder
            self.saved_project = str(folder)
            self.conversation = self.history.create(str(folder))
            self.messages = []
            return self.conversation

    def project_info(self):
        with self.lock:
            return {"project": self.saved_project, "project_available": self.cwd is not None and self.cwd.is_dir()}

    def rebind(self, path):
        with self.lock:
            if self.worker is not None:
                raise RuntimeError("A task is running")
            if self.conversation is None:
                return self.new(path)
            if not isinstance(path, str) or not path.strip():
                raise ValueError("Choose a valid project folder")
            folder = Path(path).resolve()
            if not folder.is_dir():
                raise ValueError("Project folder unavailable")
            self.history.set_project(self.conversation, folder)
            self.cwd = folder
            self.saved_project = str(folder)
            self.messages = []
            return self.conversation

    def send(self, prompt):
        if not isinstance(prompt, str) or not prompt.strip():
            raise ValueError("Enter a message")
        with self.lock:
            if self.worker is not None:
                raise RuntimeError("A task is running")
            if self.cwd is None or not self.cwd.is_dir():
                raise ValueError("Choose a valid project folder before sending messages")
            if self.conversation is None:
                self.new()
            self.history.add(self.conversation, "you", prompt)
            self.cancelled.clear()
            self.worker = threading.Thread(target=self._run, args=(prompt,), daemon=True)
            self.worker.start()

    def _run(self, prompt):
        def emit(kind, value):
            if kind in ("answer", "assistant"):
                self.history.add(self.conversation, "kesara", str(value))
            self.notify(kind, value)
        try:
            self.core.run_turn(prompt, self.messages, self.cwd, emit, self.confirm, self.cancelled)
        except Exception as exc:
            self.notify("error", str(exc))
        finally:
            with self.lock:
                self.worker = None
                self.pending = None
                self.notify("done", None)

    def confirm(self, description):
        with self.lock:
            if self.cancelled.is_set():
                return False
            token = uuid.uuid4().hex
            event = threading.Event()
            request = {"id": token, "event": event, "allowed": False}
            self.pending = request
            self.notify("approval", {"id": token, "description": description})
        event.wait(120)
        with self.lock:
            if self.pending is request:
                self.pending = None
            return request["allowed"] and not self.cancelled.is_set()

    def approve(self, token, allowed):
        with self.lock:
            if self.pending is None or self.pending["id"] != token or self.pending["event"].is_set():
                raise ValueError("Approval is no longer pending")
            self.pending["allowed"] = allowed is True
            self.pending["event"].set()

    def stop(self):
        with self.lock:
            self.cancelled.set()
            if self.pending:
                self.pending["event"].set()

    def voice_start(self):
        with self.lock:
            if self.worker or self.voice_worker or self.speech_worker:
                raise RuntimeError("Kesara is busy")
            self.voice_cancel.clear()
            self.voice_worker = threading.Thread(target=self._capture, daemon=True)
            self.voice_worker.start()

    def _capture(self):
        try:
            import voice
            voice.ensure_speech_model(lambda message: self.notify('status', message))
            voice.record(self.voice_cancel, self.notify, device=voice.preferred_microphone())
        except Exception as exc:
            self.notify("error", "Voice unavailable: " + str(exc))
        finally:
            with self.lock:
                self.voice_worker = None
                self.notify("voice_done", None)

    def voice_stop(self):
        self.voice_cancel.set()

    def speak(self, text):
        if not isinstance(text, str) or len(text) > 30000:
            raise ValueError("Invalid speech text")
        with self.lock:
            if self.speech_worker or self.voice_worker:
                raise RuntimeError("Audio is busy")
            self.speech_worker = threading.Thread(target=self._speak, args=(text,), daemon=True)
            self.speech_worker.start()

    def _speak(self, text):
        try:
            from voice import Speaker
            if self.speaker is None:
                self.speaker = Speaker()
            self.speaker.speak(text)
        except Exception as exc:
            self.notify("error", "Speech unavailable: " + str(exc))
        finally:
            with self.lock:
                self.speech_worker = None
                self.notify("speech_done", None)
