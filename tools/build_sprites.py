"""Blender'dan çıkan kareleri denetler ve oyunun kullandığı sayfaya dizer.

Kullanım: python tools/build_sprites.py [karakter ...]

Her karakter için app/assets/images içine bir WebP sayfası ve kare bilgilerini
içeren bir JSON yazar. Eksik veya hatalı kare varsa hiçbir şey yazmaz.
"""

import json
import sys
from pathlib import Path

from PIL import Image

from sprite_spec import ANIMATIONS, FRAME, GROUND, SIZE, VIEW

ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "art_source"
OUTPUT = ROOT / "app" / "assets" / "images"


def expected(name):
    for animation, (count, _, _) in ANIMATIONS.items():
        for index in range(1, count + 1):
            yield f"{name}_{animation}_{index:02}.png"


def check_frame(path):
    """Karedeki sorun ya da None."""
    try:
        with Image.open(path) as image:
            image.load()
            if image.size != (SIZE, SIZE):
                return f"boyut {SIZE}x{SIZE} olmalı, {image.width}x{image.height}"
            if image.mode != "RGBA":
                return "zemin şeffaf olmalı"
            box = image.getchannel("A").getbbox()
    except OSError as error:
        return f"açılamadı: {error}"
    if box is None:
        return "kare boş"
    if box[0] == 0 or box[1] == 0 or box[2] == SIZE or box[3] == SIZE:
        return "çizim karenin kenarına taşıyor"
    return None


def check(name, folder):
    names = list(expected(name))
    found = {p.name for p in folder.glob("*.png")} if folder.is_dir() else set()
    errors = [f"eksik kare: {n}" for n in names if n not in found]
    errors += [f"beklenmeyen dosya adı: {n}" for n in sorted(found - set(names))]
    for n in names:
        if n in found and (problem := check_frame(folder / n)):
            errors.append(f"{n}: {problem}")
    return errors


def build(name, folder, output):
    columns = max(count for count, _, _ in ANIMATIONS.values())
    sheet = Image.new("RGBA", (columns * FRAME, len(ANIMATIONS) * FRAME))
    info = {"frame": FRAME, "ground": round((1 - GROUND / VIEW) * FRAME, 2), "animations": {}}
    for row, (animation, (count, fps, loop)) in enumerate(ANIMATIONS.items()):
        info["animations"][animation] = {"row": row, "count": count, "fps": fps, "loop": loop}
        for index in range(count):
            with Image.open(folder / f"{name}_{animation}_{index + 1:02}.png") as frame:
                small = frame.resize((FRAME, FRAME), Image.LANCZOS)
            sheet.paste(small, (index * FRAME, row * FRAME))
    output.mkdir(parents=True, exist_ok=True)
    sheet.save(output / f"{name}.webp", quality=92, method=6)
    text = json.dumps(info, indent=2) + "\n"
    (output / f"{name}.json").write_text(text, encoding="utf-8", newline="\n")


def main(arguments, source=SOURCE, output=OUTPUT):
    names = arguments or sorted(p.name for p in source.iterdir() if p.is_dir())
    if not names:
        print(f"Karakter bulunamadı: {source}")
        return 1
    problems = {name: check(name, source / name) for name in names}
    for name, errors in problems.items():
        print(f"{'HATA' if errors else 'TAMAM'}  {name}")
        for error in errors:
            print(f"       {error}")
    if any(problems.values()):
        return 1
    for name in names:
        build(name, source / name, output)
    return 0


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main(sys.argv[1:]))
