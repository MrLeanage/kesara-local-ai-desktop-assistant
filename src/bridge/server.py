"""Private stdio JSON protocol; no listening socket or direct shell endpoint."""
import json
import sys
import threading
from pathlib import Path
from .session import Session

def dispatch(session, request):
    command = request.get("command")
    if command == "info":
        import model_router
        provider, model = model_router.chosen_model()
        return {"provider": provider, "model": model, **session.project_info()}
    if command == "model_status":
        from .model_settings import status
        return status()
    if command == "select_model":
        from .model_settings import select
        with session.lock:
            if session.worker is not None or session.voice_worker is not None:
                raise RuntimeError("Finish the active task before switching models")
            return select(request.get("provider"), request.get("consent"), request.get("fallback"))
    if command == "voice_start":
        return session.voice_start()
    if command == "voice_stop":
        return session.voice_stop()
    if command == "speak":
        return session.speak(request["text"])
    if command == "history":
        return session.history.list_conversations()
    if command == "new":
        return session.new(request.get("path"))
    if command == "rebind":
        return session.rebind(request["path"])
    if command == "select":
        return session.select(request["id"])
    if command == "send":
        return session.send(request["prompt"])
    if command == "approve":
        return session.approve(request["token"], request.get("allowed"))
    if command == "stop":
        return session.stop()
    raise ValueError("Unknown command")

def main():
    import kesara
    from .runtime import ensure_ollama
    ensure_ollama(kesara.BASE)
    from history import ChatHistory
    lock = threading.Lock()
    def emit(value):
        with lock:
            print(json.dumps(value, ensure_ascii=True), flush=True)
    session = Session(kesara, ChatHistory(kesara.BASE / "chat-history.sqlite3"), emit)
    try:
        for line in sys.stdin:
            request = {}
            try:
                request = json.loads(line)
                if not isinstance(request, dict):
                    raise ValueError("Expected an object")
                result = dispatch(session, request)
                emit({"id": request.get("id"), "result": result})
            except Exception as exc:
                emit({"id": request.get("id") if isinstance(request, dict) else None, "error": str(exc)})
    finally:
        session.stop()

if __name__ == "__main__":
    main()
