import json
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from validate_levels import LEVELS, check_file, check_map, main  # noqa: E402


def level(*bottom):
    """Alt satırları verilen, üstü boş 12 satırlık harita."""
    width = len(bottom[0])
    return ["." * width] * (12 - len(bottom)) + list(bottom)


GOOD = level(".S..o...C...F..", "###############")


def test_good_level():
    assert check_map(GOOD) == []


@pytest.mark.parametrize(
    "rows, message",
    [
        (GOOD[1:], "12 satır"),
        (GOOD[:-1] + ["###"], "eşit uzunlukta"),
        (level(".S..o...C...F.?", "###############"), "bilinmeyen karakter"),
        (level("....o...C...F..", "###############"), "tam bir S"),
        (level(".S..o...C.F.F..", "###############"), "tam bir F"),
        (level(".S......C...F..", "###############"), "en az bir o"),
        (level(".S..o.......F..", "###############"), "en az bir C"),
        (level(".S..o...C...F..", "########.######"), "zemine basmalı"),
        (None, "metin listesi"),
    ],
)
def test_format_errors(rows, message):
    assert any(message in e for e in check_map(rows)), check_map(rows)


@pytest.mark.parametrize("gap, passes", [(1, True), (3, True), (4, False), (6, False)])
def test_gap_limit(gap, passes):
    rows = level(".S.o.C" + "." * gap + "..F.", "######" + "." * gap + "####")
    assert (check_map(rows) == []) is passes


@pytest.mark.parametrize("height, passes", [(1, True), (2, True), (3, False)])
def test_step_limit(height, passes):
    top = 11 - height
    rows = []
    for r in range(12):
        left = ".S.o.C.." if r == 10 else "########" if r == 11 else "." * 8
        right = "..F." if r == top - 1 else "####" if r >= top else "...."
        rows.append(left + right)
    errors = check_map(rows)
    assert (errors == []) is passes, errors


def test_shell_three_tiles_up_is_unreachable():
    """PLAN.md'deki ilk 1-1 örneğinin hatası."""
    rows = level(
        "............o...........",
        "...........###..........",
        "......o.............o...",
        ".S........C...........F.",
        "########..##############",
    )
    errors = check_map(rows)
    assert len(errors) == 3
    assert all("kabuğa ulaşılamıyor (sütun 13, satır 8)" in e for e in errors)


def test_helper_platform_exists_only_on_easy():
    errors = check_map(level(".S.o.C.......F.", "######..kk..###"))
    assert errors and not any(e.startswith("Kolay") for e in errors)


def test_extra_hazard_exists_only_on_hard():
    errors = check_map(level(".S.o.C.zzzzz.F.", "###############"))
    assert errors and all(e.startswith("Zor") for e in errors)


def test_single_hazard_can_be_jumped():
    assert check_map(level(".S.o.C...x...F.", "###############")) == []


def test_pit_without_exit():
    rows = level(
        ".S.o.C......F..",
        "#######..######",
        "#######..######",
        "#######..######",
        "###############",
    )
    errors = check_map(rows)
    assert len(errors) == 3
    assert all("çıkış yok" in e for e in errors)


def test_id_must_match_file_name(tmp_path):
    data = {"id": "1-2", "name": "a", "world": "b", "character": "c", "hint": "d", "map": GOOD}
    path = tmp_path / "1-1.json"
    path.write_text(json.dumps(data), encoding="utf-8")
    assert check_file(path) == ["id dosya adıyla aynı olmalı: 1-1"]
    path.write_text("{", encoding="utf-8")
    assert main([str(path)]) == 1


def test_all_game_levels():
    paths = sorted(LEVELS.glob("*.json"))
    assert paths
    assert {p.name: check_file(p) for p in paths} == {p.name: [] for p in paths}
