"""Karakterlerin ortak yapı taşları. Yalnızca Blender içinde çalışır.

Karakterler -Y yönüne bakar, ayakları z = 0 düzlemindedir.
"""

from math import cos, pi, radians, sin

import bpy
from mathutils import Matrix, Vector

OUTLINE = 0.022


def _linear(hex_color):
    channels = [int(hex_color[i : i + 2], 16) / 255 for i in (1, 3, 5)]
    return [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in channels] + [1]


def material(name, color, roughness=0.65):
    mat = bpy.data.materials.get(name)
    if mat:
        return mat
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    shader = mat.node_tree.nodes["Principled BSDF"]
    shader.inputs["Base Color"].default_value = _linear(color)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Specular IOR Level"].default_value = 0.25
    return mat


def _outline_material():
    """Dışa büyütülmüş kabuğun yalnızca arkada kalan yüzünü çizer: kontur çizgisi."""
    mat = bpy.data.materials.get("kontur")
    if mat:
        return mat
    mat = bpy.data.materials.new("kontur")
    mat.use_nodes = True
    nodes, links = mat.node_tree.nodes, mat.node_tree.links
    nodes.clear()
    ink = nodes.new("ShaderNodeEmission")
    ink.inputs["Color"].default_value = _linear("#2B2A4A")
    clear = nodes.new("ShaderNodeBsdfTransparent")
    facing = nodes.new("ShaderNodeNewGeometry")
    path = nodes.new("ShaderNodeLightPath")
    visible = nodes.new("ShaderNodeMath")
    visible.operation = "SUBTRACT"
    visible.use_clamp = True
    links.new(path.outputs["Is Camera Ray"], visible.inputs[0])
    links.new(facing.outputs["Backfacing"], visible.inputs[1])
    mix = nodes.new("ShaderNodeMixShader")
    links.new(visible.outputs[0], mix.inputs["Fac"])
    links.new(clear.outputs[0], mix.inputs[1])
    links.new(ink.outputs[0], mix.inputs[2])
    out = nodes.new("ShaderNodeOutputMaterial")
    links.new(mix.outputs[0], out.inputs["Surface"])
    return mat


def finish(obj, mat, outline=OUTLINE):
    obj.data.materials.clear()
    obj.data.materials.append(mat)
    for polygon in obj.data.polygons:
        polygon.use_smooth = True
    if outline:
        obj.data.materials.append(_outline_material())
        shell = obj.modifiers.new("kontur", "SOLIDIFY")
        shell.thickness = outline
        shell.offset = 1
        shell.use_flip_normals = True
        shell.use_rim = False
        shell.material_offset = 1
    return obj


def _mesh(name, vertices, faces):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    return obj


def turned(name, profile, mat, depth=1.0, outline=OUTLINE, sides=40):
    """z ekseni çevresinde döndürülmüş gövde; profile: (z, yarıçap), alttan üste."""
    vertices, faces = [], []
    for z, r in profile:
        for i in range(sides):
            a = 2 * pi * i / sides
            vertices.append((r * cos(a), r * sin(a) * depth, z))
    for ring in range(len(profile) - 1):
        for i in range(sides):
            j = (i + 1) % sides
            faces.append(
                (ring * sides + i, ring * sides + j, (ring + 1) * sides + j, (ring + 1) * sides + i)
            )
    faces.append(tuple(reversed(range(sides))))
    faces.append(tuple(range((len(profile) - 1) * sides, len(profile) * sides)))
    return finish(_mesh(name, vertices, faces), mat, outline)


def limb(name, start, end, r_start, r_end, mat, outline=OUTLINE):
    """İki ucu yuvarlak, incelebilen silindir."""
    start, end = Vector(start), Vector(end)
    length = (end - start).length
    steps = [pi / 2 * i / 8 for i in range(9)]
    profile = [(-r_start * cos(a), max(r_start * sin(a), 1e-4)) for a in steps]
    profile += [(length + r_end * sin(a), max(r_end * cos(a), 1e-4)) for a in steps]
    obj = turned(name, profile, mat, outline=outline, sides=28)
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = Vector((0, 0, 1)).rotation_difference(end - start)
    obj.location = start
    return obj


def ball(name, center, size, mat, outline=OUTLINE, normal=None):
    """Elipsoit; normal verilirse yerel z ekseni o yöne bakar."""
    bpy.ops.mesh.primitive_uv_sphere_add(segments=40, ring_count=24, radius=1, location=center)
    obj = bpy.context.object
    obj.name = name
    for vertex in obj.data.vertices:
        vertex.co = Vector(a * b for a, b in zip(vertex.co, size))
    if normal is not None:
        obj.rotation_mode = "QUATERNION"
        obj.rotation_quaternion = Vector(normal).to_track_quat("Z", "Y")
    return finish(obj, mat, outline)


def stroke(name, points, radius, mat):
    """Yüzeye çizilmiş çizgi: ağız, kaş, forma numarası."""
    curve = bpy.data.curves.new(name, "CURVE")
    curve.dimensions = "3D"
    curve.bevel_depth = radius
    curve.bevel_resolution = 4
    curve.use_fill_caps = True
    line = curve.splines.new("POLY")
    line.points.add(len(points) - 1)
    for point, co in zip(line.points, points):
        point.co = (*co, 1)
    curve.materials.append(mat)
    obj = bpy.data.objects.new(name, curve)
    bpy.context.collection.objects.link(obj)
    for end in (points[0], points[-1]):
        ball(name + "_uc", end, (radius,) * 3, mat, outline=0)
    return obj


def blob(name, balls, mat, voxel=0.02):
    """Topları tek bir yumuşak kütlede birleştirir; balls: (merkez, yarıçap)."""
    parts = []
    for center, radius in balls:
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=3, radius=radius, location=center)
        parts.append(bpy.context.object)
    bpy.ops.object.select_all(action="DESELECT")
    for part in parts:
        part.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    obj = bpy.context.object
    obj.name = name
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    remesh = obj.modifiers.new("birlestir", "REMESH")
    remesh.mode = "VOXEL"
    remesh.voxel_size = voxel
    soften = obj.modifiers.new("yumusat", "SMOOTH")
    soften.iterations = 1
    for name_ in ("birlestir", "yumusat"):
        bpy.ops.object.modifier_apply(modifier=name_)
    return finish(obj, mat)


def bend(objects, pivot, degrees_, shift=(0, 0, 0)):
    """Parçaları pivot çevresinde öne eğer, sonra kaydırır; dönüşümü verir."""
    pivot = Matrix.Translation(Vector(pivot))
    # Karakter -Y'ye bakar; öne eğilmek x ekseninde artı yönde dönmektir.
    matrix = Matrix.Translation(Vector(shift)) @ pivot @ Matrix.Rotation(radians(degrees_), 4, "X") @ pivot.inverted()
    joint = bpy.data.objects.new("eklem", None)
    bpy.context.collection.objects.link(joint)
    joint.matrix_world = matrix
    for obj in objects:
        if obj.parent is None:
            obj.parent = joint
    return matrix


class Ellipsoid:
    """Yüz parçalarını açı vererek kafanın üstüne yerleştirmek için."""

    def __init__(self, center, size):
        self.center, self.size = Vector(center), size

    def direction(self, side, up):
        """side: sağa, up: yukarı (derece); (0, 0) tam öndür."""
        side, up = radians(side), radians(up)
        return Vector((sin(side) * cos(up), -cos(side) * cos(up), sin(up)))

    def at(self, side, up, lift=0.0):
        d = self.direction(side, up)
        return self.center + Vector(a * (b + lift) for a, b in zip(d, self.size))

    def normal(self, side, up):
        d = self.direction(side, up)
        return Vector(a / b for a, b in zip(d, self.size)).normalized()
