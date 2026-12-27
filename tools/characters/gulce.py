"""Gülce: voleybolcu, ekibin kaptanı. Özgün tasarım."""

import random
from math import asin, cos, degrees, pi, radians, sin, sqrt

import bpy
from mathutils import Vector

from .shapes import Ellipsoid, ball, bend, blob, limb, material, stroke, turned

# "r" karakterin sağı: sağa bakarken kameraya yakın taraf.
SIGN = {"l": 1, "r": -1}
HIP_Z, SOLE = 0.58, 0.12  # kalça yüksekliği; bilekten tabana mesafe


def _forward(angle):
    """Aşağı sarkan bir uzvun öne doğru angle derece dönmüş yönü."""
    return Vector((0, -sin(radians(angle)), -cos(radians(angle))))


def _leg(side, swing, bend_, toe=0):
    """swing: uyluk öne, bend_: diz bükümü, toe: parmak ucu aşağı (derece)."""
    sign = SIGN[side]
    knee = Vector((0.115 * sign, 0, HIP_Z)) + _forward(swing) * 0.225
    foot = knee + _forward(swing - bend_) * 0.24
    return {f"knee_{side}": knee, f"foot_{side}": foot, f"toe_{side}": toe}


def _arm(side, swing, bend_, out=14):
    sign = SIGN[side]

    def direction(angle, spread):
        d = _forward(angle) * cos(radians(spread))
        return d + Vector((sign * sin(radians(spread)), 0, 0))

    elbow = Vector((0.205 * sign, 0, 0.985)) + direction(swing, out) * 0.21
    return {f"elbow_{side}": elbow, f"hand_{side}": elbow + direction(swing + bend_, out * 0.8) * 0.19}


def _grounded(pose, hop=0.0):
    """Gövdeyi, alçaktaki ayak yere değecek (ya da hop kadar kalkacak) şekilde kaydırır."""
    low = min(pose["foot_l"][2], pose["foot_r"][2])
    lift = SOLE - low + hop
    for joint in ("knee_l", "foot_l", "knee_r", "foot_r"):
        pose[joint] = Vector(pose[joint]) + Vector((0, 0, lift))
    return pose | {"lift": lift}


def _idle(down, nod):
    """Eli belinde, hafifçe nefes alır."""
    return {
        "elbow_l": (0.40, 0.02, 0.81), "hand_l": (0.44, -0.07, 0.62),
        "elbow_r": (-0.44, 0.04, 0.83), "hand_r": (-0.24, -0.10, 0.68),
        "knee_l": (0.13, -0.02 - down, 0.36), "foot_l": (0.14, 0.0, 0.12),
        "knee_r": (-0.13, -0.02 - down, 0.36), "foot_r": (-0.14, 0.0, 0.12),
        "lift": -down, "nod": nod,
    }  # fmt: skip


def _run(index):
    phase = 2 * pi * index / 8
    pose = {"lean": 9, "nod": -6, "face": "open"}
    for side, shift in (("r", 0), ("l", pi)):
        swing, forward = sin(phase + shift), cos(phase + shift)
        # Diz, bacak öne gelirken bükülür; yere basarken neredeyse düzdür.
        pose |= _leg(side, 42 * swing + 6, 14 + 72 * max(0, forward), toe=22 * max(0, -swing) - 8 * max(0, swing))
        pose |= _arm(side, -48 * swing, 78)
    return _grounded(pose, hop=0.05 * abs(sin(phase)))


def _air(near, far, arms, **more):
    pose = _leg("r", *near) | _leg("l", *far)
    pose |= _arm("r", *arms[0]) | _arm("l", *arms[1])
    return _grounded(pose | more)


def _happy(crouch, hop, raise_):
    pose = {"face": "happy", "nod": -5}
    for side in "lr":
        pose |= _leg(side, crouch, crouch * 1.9, toe=min(hop * 160, 25))
        pose |= _arm(side, raise_, 10, 58)
    return _grounded(pose, hop)


POSES = {
    "idle": [_idle(0, 0), _idle(0.008, 0.7), _idle(0.014, 1.4), _idle(0.008, 0.7)],
    "run": [_run(i) for i in range(8)],
    "jump": [
        _air((58, 82, 10), (-14, 22, 30), ((-42, 50, 24), (150, 20, 30)), lean=4, nod=-8, face="open"),
        _air((66, 98, 14), (-6, 48, 30), ((-28, 55, 28), (130, 28, 34)), lean=6, nod=-5, face="open"),
    ],
    "fall": [
        _air((26, 42, 8), (-10, 40, 22), ((105, 22, 55), (95, 22, 55)), lean=5, nod=6, face="wow"),
        _air((20, 34, 8), (-4, 48, 22), ((122, 22, 55), (112, 22, 55)), lean=5, nod=6, face="wow"),
    ],
    "happy": [_happy(26, 0, 120), _happy(6, 0.07, 146), _happy(12, 0.17, 158), _happy(6, 0.07, 146)],
}

HEAD = Ellipsoid((0, -0.01, 1.42), (0.39, 0.37, 0.37))
TORSO = [
    (0.60, 0.20), (0.62, 0.225), (0.72, 0.225), (0.84, 0.215),
    (0.96, 0.215), (1.03, 0.19), (1.07, 0.13), (1.09, 0.07),
]
TORSO_DEPTH = 0.78


def _on_shirt(x, z):
    """Formanın önünde, yüzeye oturan nokta."""
    for (z0, r0), (z1, r1) in zip(TORSO, TORSO[1:]):
        if z0 <= z <= z1:
            r = r0 + (r1 - r0) * (z - z0) / (z1 - z0)
            return (x, -TORSO_DEPTH * sqrt(r * r - x * x) - 0.004, z)
    raise ValueError(z)


def _line(a, b, count=8):
    return [tuple(p + (q - p) * i / count for p, q in zip(a, b)) for i in range(count + 1)]


def _hair(mat):
    """Kafanın üstünü ve arkasını saran kısa, belirgin bukleler."""
    rng = random.Random(7)
    curls = []
    count = 105
    for i in range(count):
        up = degrees(asin(1 - 2 * (i + 0.5) / count))
        side = degrees((i * pi * (3 - sqrt(5))) % (2 * pi)) - 180
        front = abs(side)
        # Alın ve kulaklar açık, ense kısa
        lowest = 42 if front < 50 else 42 - (front - 50) * 0.9 if front < 88 else 12 if front < 108 else -24
        if up >= lowest:
            curls.append((HEAD.at(side, up, lift=rng.uniform(0.015, 0.06)), rng.uniform(0.08, 0.112)))
    # Alna ve kulakların önüne düşen bukleler
    loose = [(-44, 36, 0.07), (-24, 41, 0.085), (-4, 38, 0.075), (17, 42, 0.085), (38, 36, 0.07)]
    loose += [(s * side, up, r) for s in (-1, 1) for side, up, r in [(66, 20, 0.062), (112, -12, 0.075)]]
    curls += [(HEAD.at(side, up, lift=0.03), r) for side, up, r in loose]
    blob("sac", curls, mat, voxel=0.011)


def _face(skin, dark, hair, mood):
    """mood: smile, open (ağzı açık), wow (şaşkın), happy (gözleri kısık)."""
    white = material("goz_isigi", "#FFFFFF", 0.3)
    blush = material("yanak", "#F2A08C")
    mouth = material("agiz", "#8C3B3B")
    for side in (-22, 22):
        if mood == "happy":
            arc = [HEAD.at(side + d, 6 - 9 * (d / 8) ** 2, 0.004) for d in range(-8, 9, 2)]
            stroke("goz", arc, 0.014, dark)
        else:
            ball("goz", HEAD.at(side, 0), (0.052, 0.078, 0.02), dark, 0, HEAD.normal(side, 0))
            ball("isik", HEAD.at(side + 3.5, 5, 0.016), (0.018, 0.022, 0.01), white, 0, HEAD.normal(side, 5))
            outer = 1 if side > 0 else -1
            for up, reach in ((9, 10), (5, 11.5)):
                lash = [HEAD.at(side + outer * 6.5, up, 0.012), HEAD.at(side + outer * reach, up + 4, 0.012)]
                stroke("kirpik", lash, 0.007, dark)
        cheek = side * 1.85
        ball("yanak", HEAD.at(cheek, -17, -0.004), (0.055, 0.036, 0.01), blush, 0, HEAD.normal(cheek, -17))
        raised = 24 if mood == "wow" else 19
        brow = [HEAD.at(side + d, raised + 4 * cos(radians(d * 8)), 0.004) for d in range(-9, 10, 3)]
        stroke("kas", brow, 0.013, hair)
        ball("kulak", HEAD.at(side * 4.1, -5), (0.05, 0.075, 0.085), skin)
    ball("burun", HEAD.at(0, -8, 0.008), (0.03, 0.028, 0.024), skin, 0)
    if mood == "wow":
        ball("saskin", HEAD.at(0, -25), (0.036, 0.046, 0.012), mouth, 0, HEAD.normal(0, -25))
    elif mood in ("open", "happy"):
        size = (0.075, 0.05, 0.012) if mood == "happy" else (0.056, 0.036, 0.012)
        ball("gulus", HEAD.at(0, -24), size, mouth, 0, HEAD.normal(0, -24))
    else:
        smile = [HEAD.at(d, -25 + 7 * (d / 15) ** 2, 0.002) for d in range(-15, 16, 3)]
        stroke("gulumseme", smile, 0.012, mouth)


def build(pose):
    skin = material("ten", "#F0B68D")
    hair = material("sac", "#5A3423", 0.8)
    shirt = material("forma", "#89CFF0")
    navy = material("sort", "#24507A")
    white = material("beyaz", "#FFFFFF")
    pad = material("dizlik", "#F4F6FA", 0.8)
    coral = material("ayakkabi", "#FF7F50")
    dark = material("goz", "#2A1A18", 0.25)
    everything = bpy.context.scene.collection.all_objects

    # Baş: boyundan döner
    others = set(everything)
    ball("kafa", HEAD.center, HEAD.size, skin)
    _face(skin, dark, hair, pose.get("face", "smile"))
    _hair(hair)
    bend(set(everything) - others, (0, 0, 1.08), pose.get("nod", 0))

    # Gövde ve kollar; başla birlikte kalçadan eğilir
    limb("boyun", (0, 0, 1.02), (0, 0, 1.12), 0.085, 0.085, skin)
    turned("govde", TORSO, shirt, TORSO_DEPTH)
    turned("sort", [(0.52, 0.15), (0.54, 0.215), (0.60, 0.232), (0.65, 0.232), (0.67, 0.2)], navy, 0.8)
    # Kaptan: 7 numara ve altında çizgi
    stroke("numara", _line_on_shirt([(-0.055, 0.95), (0.055, 0.95), (-0.015, 0.79)]), 0.016, white)
    stroke("kaptan", _line_on_shirt([(-0.05, 0.735), (0.05, 0.735)]), 0.011, white)
    for side, sign in SIGN.items():
        shoulder = Vector((0.205 * sign, 0, 0.985))
        elbow, hand = Vector(pose[f"elbow_{side}"]), Vector(pose[f"hand_{side}"])
        limb("kol", shoulder, elbow, 0.062, 0.056, skin)
        limb("onkol", elbow, hand, 0.056, 0.05, skin)
        ball("el", hand + (hand - elbow).normalized() * 0.03, (0.066, 0.066, 0.066), skin)
        limb("yen", shoulder, shoulder.lerp(elbow, 0.45), 0.092, 0.092, shirt)
    lift = Vector((0, 0, pose.get("lift", 0)))
    bend(set(everything) - others, (0, 0, HIP_Z), pose.get("lean", 0), lift)

    for side, sign in SIGN.items():
        hip = Vector((0.115 * sign, 0, HIP_Z)) + lift
        knee, foot = Vector(pose[f"knee_{side}"]), Vector(pose[f"foot_{side}"])
        limb("bacak", hip, knee, 0.085, 0.07, skin)
        limb("baldir", knee, foot, 0.068, 0.056, skin)
        limb("paca", hip, hip.lerp(knee, 0.42), 0.115, 0.118, navy)
        limb("dizlik", knee.lerp(hip, 0.16), knee.lerp(foot, 0.16), 0.086, 0.084, pad)
        limb("corap", foot.lerp(knee, 0.3), foot, 0.066, 0.064, white)
        before = set(everything)
        ball("ayakkabi", foot + Vector((0, -0.055, -0.045)), (0.088, 0.16, 0.075), coral)
        ball("burunluk", foot + Vector((0, -0.15, -0.06)), (0.07, 0.07, 0.052), white, 0)
        bend(set(everything) - before, foot, pose.get(f"toe_{side}", 0))


def _line_on_shirt(corners):
    points = []
    for a, b in zip(corners, corners[1:]):
        points += [_on_shirt(x, z) for x, z in _line(a, b)]
    return points
