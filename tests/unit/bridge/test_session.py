import tempfile
import threading
import unittest
from pathlib import Path
from types import SimpleNamespace
from history import ChatHistory
from src.bridge.session import Session
from src.bridge.server import dispatch

class SessionTest(unittest.TestCase):
    def test_chat_and_history(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            done = threading.Event()
            def run(prompt, messages, cwd, emit, confirm, cancelled):
                emit("answer", "verified fixture")
            def emit(event):
                if event["event"] == "done":
                    done.set()
            session = Session(SimpleNamespace(PROJECTS=root, run_turn=run), ChatHistory(root/"history.db"), emit)
            cid = dispatch(session, {"command":"new"})
            dispatch(session, {"command":"send","prompt":"hello"})
            self.assertTrue(done.wait(3))
            self.assertEqual(session.history.messages(cid), [("you","hello"),("kesara","verified fixture")])
            self.assertEqual(dispatch(session, {"command":"select","id":cid})[0], ("you","hello"))
            self.assertEqual(len(dispatch(session, {"command":"history"})), 1)
            with self.assertRaises(ValueError):
                dispatch(session, {"command":"shell"})

    def test_approval_cancel(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            pending = threading.Event()
            events = []
            def emit(event):
                events.append(event)
                pending.set()
            session = Session(SimpleNamespace(PROJECTS=root), ChatHistory(root/"history.db"), emit)
            answers = []
            thread = threading.Thread(target=lambda: answers.append(session.confirm("WRITE fixture")))
            thread.start()
            self.assertTrue(pending.wait(3))
            token = events[0]["value"]["id"]
            with self.assertRaises(ValueError):
                session.approve("wrong", True)
            session.stop()
            thread.join(3)
            self.assertEqual(answers, [False])

    def test_missing_project_preserves_archive_and_requires_rebind(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            history = ChatHistory(root/"history.db")
            cid = history.create(str(root/"deleted"))
            history.add(cid,"you","Old conversation")
            session = Session(SimpleNamespace(PROJECTS=root),history,lambda _:None)
            self.assertEqual(session.select(cid),[("you","Old conversation")])
            self.assertFalse(session.project_info()["project_available"])
            with self.assertRaisesRegex(ValueError,"valid project"):
                session.send("hello")
            with self.assertRaises(ValueError):
                session.rebind(str(root/"missing"))
            self.assertEqual(session.rebind(str(root)),cid)
            self.assertTrue(session.project_info()["project_available"])
            self.assertEqual(history.messages(cid),[("you","Old conversation")])

    def test_empty_legacy_project_and_unknown_id(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            history = ChatHistory(root/"history.db")
            cid = history.create()
            session = Session(SimpleNamespace(PROJECTS=root),history,lambda _:None)
            self.assertEqual(session.select(cid),[])
            self.assertFalse(session.project_info()["project_available"])
            with self.assertRaisesRegex(ValueError,"does not exist"):
                session.select(cid+100)
            self.assertNotEqual(session.new(),cid)
            self.assertTrue(session.project_info()["project_available"])
