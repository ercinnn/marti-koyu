"""Bölüm dosyalarını denetler.

Kullanım: python tools/validate_levels.py [dosya.json ...]

Ulaşılabilirlik, oyundaki fizikle küçük bir benzetim yapılarak bulunur. Zıplama
toleransı hesaba katılmaz; yani denetleyici oyundan biraz daha katıdır.
"""

import json
import math
import re
import sys
from collections import defaultdict, deque
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEVELS = ROOT / "app" / "assets" / "levels"
PHYSICS_FILE = ROOT / "app" / "lib" / "game" / "physics.dart"

ROWS = 12
KNOWN = set(".#oCSFxkz")
MAX_GAP = 3  # kare; daha genişi mümkün olsa da çocuk için zor
DIFFICULTIES = {"Kolay": ("#k", "x"), "Orta": ("#", "x"), "Zor": ("#", "xz")}

DT = 1 / 60
GRID = 16  # aranan konumların aralığı (birim)
HOLDS = [i / 10 for i in range(1, 10)] + [9.0]  # yön düğmesine basma süreleri


def read_physics():
    """Sayıları oyunun kendi dosyasından okur; iki yerde tutulmaz."""
    text = PHYSICS_FILE.read_text(encoding="utf-8")
    return {n: float(v) for n, v in re.findall(r"static const (\w+) = ([\d.]+);", text)}


P = read_physics()
TILE, WIDTH, HEIGHT = P["tile"], P["playerWidth"], P["playerHeight"]
ITEM_INSET = P["itemInset"] + 4  # kabuğa kıl payı değmek yetmesin


class World:
    """Tek bir zorluk için bölüm. Kareler (sütun, satır) olarak tutulur."""

    def __init__(self, rows, solid_chars, hazard_chars):
        self.cells = defaultdict(set)
        for r, row in enumerate(rows):
            for c, char in enumerate(row):
                self.cells[char].add((c, r))
        self.solid = set().union(*(self.cells[ch] for ch in solid_chars))
        self.hazard = set().union(*(self.cells[ch] for ch in hazard_chars))
        self.items = self.cells["o"] | self.cells["C"] | self.cells["F"]
        self.max_x = len(rows[0]) * TILE - WIDTH

    @staticmethod
    def covered(x, y):
        eps = 1e-6
        for c in range(math.floor((x + eps) / TILE), math.floor((x + WIDTH - eps) / TILE) + 1):
            for r in range(math.floor((y + eps) / TILE), math.floor((y + HEIGHT - eps) / TILE) + 1):
                yield c, r

    def touched(self, x, y):
        return {
            (c, r)
            for c, r in self.covered(x, y)
            if (c, r) in self.items
            and x + WIDTH > c * TILE + ITEM_INSET
            and x < (c + 1) * TILE - ITEM_INSET
            and y + HEIGHT > r * TILE + ITEM_INSET
            and y < (r + 1) * TILE - ITEM_INSET
        }

    def support(self, x, row):
        """Karakterin üstünde durduğu dolu sütunlar."""
        first, last = math.floor(x / TILE), math.floor((x + WIDTH - 1e-6) / TILE)
        return [c for c in range(first, last + 1) if (c, row) in self.solid]

    def can_stand(self, node):
        x, row = node[0] * GRID, node[1]
        if not 0 <= x <= self.max_x or not self.support(x, row):
            return False
        cells = set(self.covered(x, row * TILE - HEIGHT))
        return not cells & (self.solid | self.hazard)

    def fly(self, node, direction, hold, jump):
        """Yere inene kadar benzetir: (iniş konumları, değilenler) ya da None."""
        x, y = node[0] * GRID, node[1] * TILE - HEIGHT
        speed = -P["jumpSpeed"] if jump else 0.0
        touched, time = set(), 0.0
        while y < ROWS * TILE:
            if time < hold:
                x += direction * P["walkSpeed"] * DT
                for c, r in self.covered(x, y):
                    if (c, r) in self.solid:
                        x = c * TILE - WIDTH if direction > 0 else (c + 1) * TILE
                        break
                x = min(max(x, 0), self.max_x)
            time += DT
            dy = speed * DT + P["gravity"] * DT * DT / 2
            y += dy
            speed = min(speed + P["gravity"] * DT, P["maxFallSpeed"])
            hit = next((cell for cell in self.covered(x, y) if cell in self.solid), None)
            if hit:
                y = hit[1] * TILE - HEIGHT if dy > 0 else (hit[1] + 1) * TILE
                speed = 0.0
            if any(cell in self.hazard for cell in self.covered(x, y)):
                return None
            touched |= self.touched(x, y)
            if hit and dy > 0:
                spots = {(math.floor(x / GRID), hit[1]), (math.ceil(x / GRID), hit[1])}
                return [s for s in spots if self.can_stand(s)], touched
        return None

    def gap(self, a, b):
        """İki duruş arasında kalan sütun sayısı."""
        from_, to = self.support(a[0] * GRID, a[1]), self.support(b[0] * GRID, b[1])
        return max(min(to) - max(from_), min(from_) - max(to)) - 1

    def moves(self, node):
        """(sonraki konum, yolda değilenler) çiftleri."""
        edge = False
        for step in (-1, 1):
            beside = (node[0] + step, node[1])
            if self.can_stand(beside):
                yield beside, self.touched(beside[0] * GRID, beside[1] * TILE - HEIGHT)
            else:
                edge = True
        flights = [(0, 0, True)] + [(d, h, True) for d in (-1, 1) for h in HOLDS]
        if edge:
            flights += [(d, h, False) for d in (-1, 1) for h in HOLDS]
        for flight in flights:
            result = self.fly(node, *flight)
            if result:
                for spot in result[0]:
                    if self.gap(node, spot) <= MAX_GAP:
                        yield spot, result[1]

    def explore(self, start):
        """(değilen kareler, bitişe dönülemeyen konumlar)"""
        finish = next(iter(self.cells["F"]))
        reached = self.touched(start[0] * GRID, start[1] * TILE - HEIGHT)
        seen, queue, back, goals = {start}, deque([start]), defaultdict(set), set()
        while queue:
            node = queue.popleft()
            for spot, touched in self.moves(node):
                reached |= touched
                back[spot].add(node)
                if finish in touched:
                    goals.add(node)
                if spot not in seen:
                    seen.add(spot)
                    queue.append(spot)
        ok, queue = set(goals), deque(goals)
        while queue:
            for node in back[queue.popleft()] - ok:
                ok.add(node)
                queue.append(node)
        return reached, seen - ok


def place(cell):
    return f"sütun {cell[0] + 1}, satır {cell[1] + 1}"


def check_map(rows):
    """Haritadaki sorunların listesi; boşsa bölüm uygundur."""
    if not isinstance(rows, list) or not all(isinstance(r, str) for r in rows):
        return ["map bir metin listesi olmalı"]
    if len(rows) != ROWS:
        return [f"{ROWS} satır olmalı, {len(rows)} satır var"]
    if not rows[0] or len({len(r) for r in rows}) != 1:
        return ["satırlar eşit uzunlukta olmalı"]

    text = "".join(rows)
    errors = [f"bilinmeyen karakter: {ch!r}" for ch in sorted(set(text) - KNOWN)]
    errors += [f"tam bir {ch} olmalı, {text.count(ch)} var" for ch in "SF" if text.count(ch) != 1]
    errors += [f"en az bir {ch} olmalı" for ch in "oC" if ch not in text]
    if errors:
        return errors

    for name, (solid, hazard) in DIFFICULTIES.items():
        world = World(rows, solid, hazard)
        floating = [
            cell
            for ch in "SCF"
            for cell in sorted(world.cells[ch])
            if (cell[0], cell[1] + 1) not in world.solid
        ]
        if floating:
            errors += [f"{name}: S, C ve F zemine basmalı ({place(c)})" for c in floating]
            continue
        column, row = next(iter(world.cells["S"]))
        start = (round((column * TILE + (TILE - WIDTH) / 2) / GRID), row + 1)
        reached, stuck = world.explore(start)
        names = {"o": "kabuğa", "C": "kontrol noktasına", "F": "bitişe"}
        for ch, label in names.items():
            for cell in sorted(world.cells[ch] - reached):
                errors.append(f"{name}: {label} ulaşılamıyor ({place(cell)})")
        if stuck and world.cells["F"] <= reached:
            x, support = min(stuck)
            cell = (int(x * GRID // TILE), support - 1)
            errors.append(f"{name}: buradan bitişe çıkış yok ({place(cell)})")
    return errors


def check_file(path):
    try:
        level = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, ValueError) as error:
        return [f"okunamadı: {error}"]
    if not isinstance(level, dict):
        return ["dosya bir JSON nesnesi olmalı"]
    errors = [
        f"{key} eksik veya boş"
        for key in ("id", "name", "world", "character", "hint")
        if not isinstance(level.get(key), str) or not level[key]
    ]
    if len(str(level.get("hint", ""))) > 60:
        errors.append("hint en fazla 60 harf olmalı")
    if level.get("id") != path.stem:
        errors.append(f"id dosya adıyla aynı olmalı: {path.stem}")
    return errors + check_map(level.get("map"))


def main(arguments):
    paths = [Path(a) for a in arguments] or sorted(LEVELS.glob("*.json"))
    if not paths:
        print(f"Bölüm bulunamadı: {LEVELS}")
        return 1
    failed = False
    for path in paths:
        errors = check_file(path)
        failed |= bool(errors)
        print(f"{'HATA' if errors else 'TAMAM'}  {path.name}")
        for error in errors:
            print(f"       {error}")
    return int(failed)


if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.exit(main(sys.argv[1:]))
