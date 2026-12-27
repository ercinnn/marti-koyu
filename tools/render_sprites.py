"""Karakter karelerini şeffaf 512x512 PNG olarak çizer. Blender içinde çalışır.

blender --background --factory-startup --python-exit-code 1 \\
    --python tools/render_sprites.py -- gulce [idle ...]
"""

import importlib
import sys
from math import radians
from pathlib import Path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools"))

from sprite_spec import ANIMATIONS, GROUND, SIZE, VIEW  # noqa: E402

TURN = 48  # 90 tam yandan, 0 tam önden; yüz görünsün diye biraz kameraya dönük


def set_up_scene():
    scene = bpy.context.scene
    scene.render.engine = "CYCLES"
    scene.cycles.device = "CPU"
    scene.cycles.samples = 48
    scene.cycles.use_denoising = True
    scene.cycles.transparent_max_bounces = 32
    scene.render.resolution_x = scene.render.resolution_y = SIZE
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"

    world = bpy.data.worlds.new("isik")
    world.use_nodes = True
    background = world.node_tree.nodes["Background"]
    background.inputs["Color"].default_value = (0.9, 0.95, 1, 1)
    background.inputs["Strength"].default_value = 0.75
    scene.world = world

    sun = bpy.data.objects.new("gunes", bpy.data.lights.new("gunes", "SUN"))
    sun.data.energy = 2.0
    sun.data.angle = radians(25)
    sun.data.color = (1, 0.96, 0.9)
    sun.rotation_euler = (radians(48), 0, radians(28))
    scene.collection.objects.link(sun)

    camera = bpy.data.objects.new("kamera", bpy.data.cameras.new("kamera"))
    camera.data.type = "ORTHO"
    camera.data.ortho_scale = VIEW
    camera.location = (0, -10, VIEW / 2 - GROUND)
    camera.rotation_euler = (radians(90), 0, 0)
    scene.collection.objects.link(camera)
    scene.camera = camera


def draw(character, animation, index, pose):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    set_up_scene()
    character.build(pose)
    turn = bpy.data.objects.new("donus", None)
    bpy.context.scene.collection.objects.link(turn)
    for obj in bpy.context.scene.objects:
        if obj != turn and obj.parent is None and obj.type not in {"CAMERA", "LIGHT"}:
            obj.parent = turn
    turn.rotation_euler = Vector((0, 0, radians(TURN)))

    name = character.__name__.split(".")[-1]
    path = ROOT / "art_source" / name / f"{name}_{animation}_{index:02}.png"
    bpy.context.scene.render.filepath = str(path)
    bpy.ops.render.render(write_still=True)
    return path


def main(arguments):
    name, *wanted = arguments
    character = importlib.import_module(f"characters.{name}")
    for animation in wanted or ANIMATIONS:
        poses = character.POSES[animation]
        assert len(poses) == ANIMATIONS[animation][0], animation
        for index, pose in enumerate(poses, start=1):
            print("KARE", draw(character, animation, index, pose))
            if animation == "idle" and index == 1:
                bpy.context.preferences.filepaths.save_version = 0
                blend = ROOT / "blender" / f"{name}.blend"
                bpy.ops.wm.save_as_mainfile(filepath=str(blend), compress=True)


main(sys.argv[sys.argv.index("--") + 1 :])
