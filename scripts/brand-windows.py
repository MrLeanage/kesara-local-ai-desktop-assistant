"""Apply the existing Kesara icon and native Windows title, idempotently."""
from pathlib import Path
import shutil

def brand(root):
    runner = root / "ui/windows/runner"
    icon = root / "kesara.ico"
    main = runner / "main.cpp"
    original = main.read_text(encoding="utf-8")
    updated = original.replace('L"kesara_workspace"', 'L"Kesara"')
    if 'L"Kesara"' not in updated:
        raise RuntimeError("Windows runner title not recognized; inspect main.cpp")
    if updated != original:
        main.write_text(updated, encoding="utf-8")
    target = runner / "resources/app_icon.ico"
    if not target.exists() or target.read_bytes() != icon.read_bytes():
        shutil.copyfile(icon, target)

if __name__ == "__main__":
    brand(Path(__file__).resolve().parents[1])
