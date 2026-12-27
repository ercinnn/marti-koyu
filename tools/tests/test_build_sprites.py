import json
import sys
from pathlib import Path

import pytest
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from build_sprites import OUTPUT, SOURCE, expected, main  # noqa: E402
from sprite_spec import ANIMATIONS, FRAME, SIZE  # noqa: E402


def frame(color=(255, 0, 0, 255), size=SIZE, box=(200, 100, 300, 480)):
    image = Image.new("RGBA", (size, size))
    image.paste(color, box)
    return image


@pytest.fixture
def art(tmp_path):
    folder = tmp_path / "art" / "ada"
    folder.mkdir(parents=True)
    for name in expected("ada"):
        frame().save(folder / name)
    return folder


def run(art, capsys):
    output = art.parents[1] / "out"
    code = main(["ada"], art.parent, output)
    return code, capsys.readouterr().out, output


def test_twenty_frames_per_character():
    assert len(list(expected("ada"))) == 20


def test_builds_sheet_and_info(art, capsys):
    frame((0, 0, 255, 255)).save(art / "ada_run_08.png")
    code, _, output = run(art, capsys)
    assert code == 0
    info = json.loads((output / "ada.json").read_text(encoding="utf-8"))
    assert info["frame"] == FRAME
    assert {k: v["count"] for k, v in info["animations"].items()} == {
        k: v[0] for k, v in ANIMATIONS.items()
    }
    sheet = Image.open(output / "ada.webp")
    assert sheet.size == (8 * FRAME, 5 * FRAME)

    def color(column, row):
        return sheet.getpixel((column * FRAME + 125, row * FRAME + 150))

    assert color(0, 0)[0] > 200 and color(0, 0)[2] < 50
    assert color(7, 1)[2] > 200 and color(7, 1)[0] < 50
    assert color(7, 0)[3] == 0


@pytest.mark.parametrize(
    "break_it, message",
    [
        (lambda f: (f / "ada_jump_02.png").unlink(), "eksik kare: ada_jump_02.png"),
        (lambda f: frame().save(f / "ada_jmp_1.png"), "beklenmeyen dosya adı: ada_jmp_1.png"),
        (lambda f: frame(size=600).save(f / "ada_idle_01.png"), "boyut 512x512"),
        (lambda f: frame().convert("RGB").save(f / "ada_idle_01.png"), "şeffaf"),
        (lambda f: Image.new("RGBA", (SIZE, SIZE)).save(f / "ada_idle_01.png"), "kare boş"),
        (lambda f: frame(box=(0, 9, 300, 480)).save(f / "ada_idle_01.png"), "kenarına taşıyor"),
        (lambda f: (f / "ada_idle_01.png").write_text("x"), "açılamadı"),
    ],
)
def test_bad_frames_stop_the_build(art, capsys, break_it, message):
    break_it(art)
    code, text, output = run(art, capsys)
    assert code == 1
    assert message in text
    assert not output.exists()


def test_game_has_a_sheet_for_every_character():
    characters = {p.name for p in SOURCE.iterdir() if p.is_dir()}
    assert characters == {p.stem for p in OUTPUT.glob("*.webp")}
