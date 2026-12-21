# Renders a Cadova 3MF file with Blender: every part in the colour of its 3MF colour group, as
# matte plastic with slightly rounded edges, on a transparent background with soft shadows, seen
# from the front and above. The image is cropped to its content and scaled to the given width.
#
#   blender -b --factory-startup --python render_gallery.py -- in.3mf out.png [width] [samples]
#
# Units: the model's millimetres become Blender units one to one.

import math
import os
import sys
import tempfile
import zipfile
import xml.etree.ElementTree as ET

import bpy
import numpy as np
from mathutils import Vector

args = sys.argv[sys.argv.index("--") + 1:]
source, output = args[0], args[1]
width = int(args[2]) if len(args) > 2 else 1600
samples = int(args[3]) if len(args) > 3 else 96

# Camera from the front (−Y), above, with a long lens so the rows keep their sizes
CAMERA_ELEVATION = math.radians(28)
CAMERA_LENS = 200
# Rendered at twice the final width, then scaled down
OVERSAMPLING = 2

CORE = "{http://schemas.microsoft.com/3dmanufacturing/core/2015/02}"
MATERIAL = "{http://schemas.microsoft.com/3dmanufacturing/material/2015/02}"


def read_parts(path):
    """Name, colour, vertices and triangles of every build item in the 3MF file."""
    archive = zipfile.ZipFile(path)
    root = ET.fromstring(archive.read("3D/3dmodel.model"))
    parts = []
    for item in root.iter(CORE + "item"):
        if item.get("printable") == "0":
            continue
        model_path = next(value for key, value in item.attrib.items() if key.endswith("path")).lstrip("/")
        document = ET.fromstring(archive.read(model_path))
        colors = {group.get("id"): [c.get("color") for c in group.iter(MATERIAL + "color")]
                  for group in document.iter(MATERIAL + "colorgroup")}
        for obj in document.iter(CORE + "object"):
            if obj.get("id") != item.get("objectid"):
                continue
            vertices = [tuple(float(v.get(a)) for a in "xyz") for v in obj.iter(CORE + "vertex")]
            triangles = [tuple(int(t.get(a)) for a in ("v1", "v2", "v3")) for t in obj.iter(CORE + "triangle")]
            group = colors.get(obj.get("pid"), [])
            color = group[int(obj.get("pindex", 0))] if group else "#AAAAAA"
            parts.append((obj.get("name") or item.get("partnumber"), color, vertices, triangles))
    return parts


def linear(hex_color):
    """sRGB hex colour to linear RGBA, as Blender's colour inputs expect."""
    h = hex_color.lstrip("#")
    srgb = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in srgb] + [1]


def add_part(name, color, vertices, triangles):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(vertices, [], triangles)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    obj.select_set(True)

    # Coplanar triangles into faces, so the bevel and the shading stay clean around holes
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.mesh.remove_doubles(threshold=0.0001)
    bpy.ops.mesh.dissolve_limited(angle_limit=math.radians(0.5))
    bpy.ops.object.mode_set(mode="OBJECT")

    bevel = obj.modifiers.new("Bevel", "BEVEL")
    bevel.width = 0.35
    bevel.segments = 3
    bevel.limit_method = "ANGLE"
    bevel.angle_limit = math.radians(30)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(30))
    obj.select_set(False)

    material = bpy.data.materials.new(name)
    material.use_nodes = True
    shader = material.node_tree.nodes["Principled BSDF"]
    shader.inputs["Base Color"].default_value = linear(color)
    shader.inputs["Roughness"].default_value = 0.42
    shader.inputs["Specular IOR Level"].default_value = 0.45
    shader.inputs["Coat Weight"].default_value = 0.15
    shader.inputs["Coat Roughness"].default_value = 0.3
    mesh.materials.append(material)
    return obj


def look_at(obj, target):
    obj.rotation_euler = (target - obj.location).to_track_quat("-Z", "Y").to_euler()


def add_area_light(scene, name, offset, center, energy, size, color):
    light = bpy.data.lights.new(name, "AREA")
    light.energy = energy
    light.size = size
    light.color = color
    obj = bpy.data.objects.new(name, light)
    scene.collection.objects.link(obj)
    obj.location = center + Vector(offset)
    look_at(obj, center)


def crop_and_scale(path, final_width):
    """Crops the image to its visible content plus a margin and scales it to the final width."""
    image = bpy.data.images.load(path)
    w, h = image.size
    pixels = np.array(image.pixels[:], dtype=np.float32).reshape(h, w, 4)
    visible = np.argwhere(pixels[:, :, 3] > 0.025)
    (bottom, left), (top, right) = visible.min(axis=0), visible.max(axis=0) + 1
    margin = int(0.03 * (right - left))
    left, bottom = max(left - margin, 0), max(bottom - margin, 0)
    right, top = min(right + margin, w), min(top + margin, h)
    cropped = pixels[bottom:top, left:right]
    result = bpy.data.images.new("result", right - left, top - bottom, alpha=True)
    result.pixels = cropped.ravel()
    result.scale(final_width, round((top - bottom) * final_width / (right - left)))
    result.filepath_raw = path
    result.file_format = "PNG"
    result.save()


bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

objects = [add_part(*part) for part in read_parts(source)]
corners = [obj.matrix_world @ Vector(corner) for obj in objects for corner in obj.bound_box]
low = Vector([min(c[i] for c in corners) for i in range(3)])
high = Vector([max(c[i] for c in corners) for i in range(3)])
center = (low + high) / 2

# The ground only catches shadows, so the background stays transparent
bpy.ops.mesh.primitive_plane_add(size=20 * (high - low).length, location=(center.x, center.y, low.z))
bpy.context.object.is_shadow_catcher = True

camera_data = bpy.data.cameras.new("Camera")
camera_data.lens = CAMERA_LENS
camera_data.clip_start = 1
camera_data.clip_end = 100 * (high - low).length
camera = bpy.data.objects.new("Camera", camera_data)
scene.collection.objects.link(camera)
scene.camera = camera
camera.location = center + Vector((0, -math.cos(CAMERA_ELEVATION), math.sin(CAMERA_ELEVATION))) * 10 * (high - low).length
look_at(camera, center)

scene.render.resolution_x = width * OVERSAMPLING
scene.render.resolution_y = round(width * OVERSAMPLING * 0.4)
bpy.context.view_layer.update()
location, _ = camera.camera_fit_coords(bpy.context.evaluated_depsgraph_get(), [c for v in corners for c in v])
# A little further back, so the shadows at the edges stay in the picture
camera.location = Vector(location) + (Vector(location) - center) * 0.08

# A large warm key light from the front left, a cool fill from the right and a rim from behind
size = (high - low).length
add_area_light(scene, "Key", (-0.8 * size, -1.0 * size, 1.5 * size), center, 6e6 * (size / 600) ** 2, 1.2 * size, (1.0, 0.97, 0.92))
add_area_light(scene, "Fill", (1.2 * size, -0.7 * size, 0.5 * size), center, 2.5e6 * (size / 600) ** 2, 1.5 * size, (0.92, 0.96, 1.0))
add_area_light(scene, "Rim", (0, 1.3 * size, 1.0 * size), center, 4e6 * (size / 600) ** 2, 1.3 * size, (1, 1, 1))

world = bpy.data.worlds.new("World")
scene.world = world
world.use_nodes = True
world.node_tree.nodes["Background"].inputs["Color"].default_value = (1, 1, 1, 1)
world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.35

scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = samples
scene.cycles.use_denoising = True
scene.render.film_transparent = True
scene.view_settings.view_transform = "AgX"
scene.view_settings.look = "AgX - Medium High Contrast"
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGBA"
scene.render.filepath = os.path.abspath(output)
bpy.ops.render.render(write_still=True)

crop_and_scale(os.path.abspath(output), width)
print(f"Rendered {len(objects)} parts to {output}")
