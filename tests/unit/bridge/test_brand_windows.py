import runpy
import tempfile
import unittest
from pathlib import Path

brand = runpy.run_path(str(Path(__file__).resolve().parents[3] / "scripts/brand-windows.py"))["brand"]

class BrandingTest(unittest.TestCase):
    def test_idempotent(self):
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            runner = root / "ui/windows/runner"
            (runner / "resources").mkdir(parents=True)
            (root / "kesara.ico").write_bytes(b"icon fixture")
            main = runner / "main.cpp"
            main.write_text('window.Create(L"kesara_workspace", origin, size);', encoding="utf-8")
            brand(root)
            brand(root)
            self.assertIn('L"Kesara"', main.read_text(encoding="utf-8"))
            self.assertEqual((runner / "resources/app_icon.ico").read_bytes(), b"icon fixture")
            main.write_text("unknown", encoding="utf-8")
            with self.assertRaises(RuntimeError):
                brand(root)
