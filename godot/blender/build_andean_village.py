from pathlib import Path
import math

import bpy
from mathutils import Vector, Euler


ROOT = Path(__file__).resolve().parents[1]
MODEL_DIR = ROOT / "assets" / "models"
SOURCE_DIR = ROOT.parent / "blender_assets"
BLEND_PATH = SOURCE_DIR / "andean_village.blend"
GLB_PATH = MODEL_DIR / "andean_village.glb"
MODEL_DIR.mkdir(parents=True, exist_ok=True)
SOURCE_DIR.mkdir(parents=True, exist_ok=True)
LEGACY_BLEND_PATH = MODEL_DIR / "andean_village.blend"
if LEGACY_BLEND_PATH.exists():
    LEGACY_BLEND_PATH.unlink()
BLEND_BACKUP_PATH = Path(str(BLEND_PATH) + "1")
if BLEND_BACKUP_PATH.exists():
    BLEND_BACKUP_PATH.unlink()


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    for datablocks in (bpy.data.meshes, bpy.data.curves, bpy.data.materials):
        for block in list(datablocks):
            if block.users == 0:
                datablocks.remove(block)


def material(name, color, roughness=0.82, metallic=0.0, emission=None):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = (*color, 1.0)
    shader.inputs["Roughness"].default_value = roughness
    shader.inputs["Metallic"].default_value = metallic
    if emission is not None:
        shader.inputs["Emission Color"].default_value = (*emission, 1.0)
        shader.inputs["Emission Strength"].default_value = 2.2
    return mat


def assign(obj, mat):
    if obj.data and hasattr(obj.data, "materials"):
        obj.data.materials.append(mat)


def bevel(obj, width=0.06, segments=1):
    # Blender 5.1 on Apple Silicon crashes after hundreds of destructive
    # modifier_apply calls. The authored roof, arch, trim, block and balcony
    # geometry already provides the silhouette breaks needed at 422x195, so
    # batching stays modifier-free and deterministic.
    return obj


def box(name, location, size, mat, bevel_width=0.04, rotation=(0, 0, 0), parent=None):
    hx, hy, hz = size[0] / 2, size[1] / 2, size[2] / 2
    local_vertices = [
        (-hx, -hy, -hz), (hx, -hy, -hz), (hx, hy, -hz), (-hx, hy, -hz),
        (-hx, -hy, hz), (hx, -hy, hz), (hx, hy, hz), (-hx, hy, hz),
    ]
    rot = Euler(rotation).to_matrix()
    center = Vector(location)
    vertices = [center + rot @ Vector(vertex) for vertex in local_vertices]
    faces = [(0, 3, 2, 1), (4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)]
    return custom_mesh(name, vertices, faces, mat, parent, 0.0)


def cylinder(name, location, radius, depth, mat, vertices=12, rotation=(0, 0, 0), parent=None):
    points = []
    faces = []
    rot = Euler(rotation).to_matrix()
    center = Vector(location)
    for z in (-depth / 2, depth / 2):
        for index in range(vertices):
            angle = math.tau * index / vertices
            points.append(center + rot @ Vector((math.cos(angle) * radius, math.sin(angle) * radius, z)))
    for index in range(vertices):
        nxt = (index + 1) % vertices
        faces.append((index, nxt, vertices + nxt, vertices + index))
    faces.append(tuple(reversed(range(vertices))))
    faces.append(tuple(range(vertices, vertices * 2)))
    return custom_mesh(name, points, faces, mat, parent, 0.0)


def sphere(name, location, scale, mat, subdivisions=1, parent=None):
    segments = 8 if subdivisions <= 1 else 12
    rings = 3 if subdivisions <= 1 else 5
    points = [Vector((location[0], location[1], location[2] - scale[2]))]
    for ring in range(1, rings):
        phi = -math.pi / 2 + math.pi * ring / rings
        for index in range(segments):
            theta = math.tau * index / segments
            points.append(Vector((
                location[0] + math.cos(phi) * math.cos(theta) * scale[0],
                location[1] + math.cos(phi) * math.sin(theta) * scale[1],
                location[2] + math.sin(phi) * scale[2],
            )))
    top_index = len(points)
    points.append(Vector((location[0], location[1], location[2] + scale[2])))
    faces = []
    for index in range(segments):
        faces.append((0, 1 + (index + 1) % segments, 1 + index))
    for ring in range(rings - 2):
        start = 1 + ring * segments
        next_start = start + segments
        for index in range(segments):
            nxt = (index + 1) % segments
            faces.append((start + index, start + nxt, next_start + nxt, next_start + index))
    last_start = 1 + (rings - 2) * segments
    for index in range(segments):
        faces.append((last_start + index, last_start + (index + 1) % segments, top_index))
    return custom_mesh(name, points, faces, mat, parent, 0.0)


def custom_mesh(name, vertices, faces, mat, parent=None, bevel_width=0.0):
    mesh = bpy.data.meshes.new(name + "Mesh")
    mesh.from_pydata(vertices, [], faces)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    assign(obj, mat)
    if bevel_width:
        bevel(obj, bevel_width)
    if parent:
        obj.parent = parent
    return obj


def roof(name, x, y, base_z, width, depth, rise, mat, parent=None):
    half_w = width / 2
    half_d = depth / 2
    vertices = [
        (-half_w, -half_d, 0), (half_w, -half_d, 0), (0, -half_d, rise),
        (-half_w, half_d, 0), (half_w, half_d, 0), (0, half_d, rise),
    ]
    faces = [(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (0, 2, 5, 3), (2, 1, 4, 5)]
    obj = custom_mesh(name, vertices, faces, mat, parent, 0.045)
    obj.location = (x, y, base_z)
    # Raised tile ribs catch the low sun and survive pixel downsampling.
    for side in (-1, 1):
        for index in range(1, 8):
            factor = index / 8
            rib_x = side * half_w * factor
            rib_z = base_z + rise * (1.0 - factor) + 0.035
            cylinder(
                f"{name}_TileRib_{side}_{index}",
                (x + rib_x, y, rib_z), 0.045, depth + 0.22, MATS["tile_light"], 8,
                (math.radians(90), 0, 0), parent,
            )
    cylinder(f"{name}_Ridge", (x, y, base_z + rise + 0.07), 0.09, depth + 0.35, MATS["tile_light"], 10, (math.radians(90), 0, 0), parent)
    return obj


def arch_ring(name, x, y, center_z, outer_radius, inner_radius, depth, mat, segments=12, parent=None):
    vertices = []
    for side_y in (-depth / 2, depth / 2):
        for index in range(segments + 1):
            angle = math.pi * index / segments
            vertices.append((x + math.cos(angle) * outer_radius, y + side_y, center_z + math.sin(angle) * outer_radius))
            vertices.append((x + math.cos(angle) * inner_radius, y + side_y, center_z + math.sin(angle) * inner_radius))
    ring = (segments + 1) * 2
    faces = []
    for index in range(segments):
        a = index * 2
        b = a + 2
        faces.append((a, b, b + 1, a + 1))
        faces.append((ring + a + 1, ring + b + 1, ring + b, ring + a))
        faces.append((a, ring + a, ring + b, b))
        faces.append((a + 1, b + 1, ring + b + 1, ring + a + 1))
    faces.extend([(0, 1, ring + 1, ring), (segments * 2, ring + segments * 2, ring + segments * 2 + 1, segments * 2 + 1)])
    return custom_mesh(name, vertices, faces, mat, parent, 0.025)


def balcony(name, x, front_y, floor_z, width, depth, mat, iron=False, parent=None):
    box(name + "_Slab", (x, front_y, floor_z), (width, depth, 0.18), MATS["stone_dark"], 0.05, parent=parent)
    rail_mat = MATS["metal"] if iron else mat
    rail_z = floor_z + 0.62
    box(name + "_TopRail", (x, front_y - depth * 0.28, rail_z + 0.35), (width, 0.09, 0.1), rail_mat, 0.02, parent=parent)
    box(name + "_BottomRail", (x, front_y - depth * 0.28, floor_z + 0.18), (width, 0.08, 0.09), rail_mat, 0.02, parent=parent)
    count = max(4, int(width / 0.42))
    for index in range(count + 1):
        px = x - width / 2 + width * index / count
        if iron:
            cylinder(f"{name}_Iron_{index}", (px, front_y - depth * 0.28, rail_z), 0.035, 0.72, rail_mat, 8, parent=parent)
        else:
            box(f"{name}_CarvedPost_{index}", (px, front_y - depth * 0.28, rail_z), (0.09, 0.09, 0.72), rail_mat, 0.025, parent=parent)
    for px in (x - width / 2 + 0.22, x + width / 2 - 0.22):
        box(name + f"_Support_{px:.2f}", (px, front_y + depth * 0.12, floor_z - 0.28), (0.14, 0.18, 0.62), mat, 0.03, rotation=(0, math.radians(24 if px < x else -24), 0), parent=parent)


def window(name, x, front_y, z, width=0.9, height=1.15, shutters=True, parent=None):
    box(name + "_Recess", (x, front_y, z), (width + 0.28, 0.20, height + 0.25), MATS["stone_trim"], 0.04, parent=parent)
    box(name + "_Glass", (x, front_y - 0.12, z), (width, 0.09, height), MATS["window"], 0.02, parent=parent)
    box(name + "_VerticalMullion", (x, front_y - 0.18, z), (0.06, 0.05, height), MATS["wood"], 0.01, parent=parent)
    box(name + "_HorizontalMullion", (x, front_y - 0.18, z), (width, 0.05, 0.06), MATS["wood"], 0.01, parent=parent)
    if shutters:
        for side in (-1, 1):
            sx = x + side * (width / 2 + 0.17)
            box(name + f"_Shutter_{side}", (sx, front_y - 0.16, z), (0.25, 0.07, height + 0.06), MATS["teal"], 0.025, parent=parent)
            for slat in range(5):
                slat_z = z - height / 2 + 0.16 + slat * (height - 0.28) / 4
                box(name + f"_Slat_{side}_{slat}", (sx, front_y - 0.205, slat_z), (0.19, 0.025, 0.035), MATS["teal_light"], 0.005, parent=parent)


def door(name, x, front_y, base_z, width=1.15, height=2.25, parent=None):
    box(name + "_StoneFrame", (x, front_y, base_z + height / 2), (width + 0.36, 0.24, height + 0.24), MATS["stone_trim"], 0.06, parent=parent)
    box(name + "_Door", (x, front_y - 0.16, base_z + height / 2), (width, 0.12, height), MATS["wood"], 0.035, parent=parent)
    for panel_index, panel_z in enumerate((base_z + 0.58, base_z + 1.62)):
        box(name + f"_Panel_{panel_index}", (x, front_y - 0.23, panel_z), (width * 0.68, 0.035, 0.52), MATS["wood_light"], 0.02, parent=parent)
    sphere(name + "_Knob", (x + width * 0.32, front_y - 0.28, base_z + 1.1), (0.07, 0.04, 0.07), MATS["brass"], parent=parent)


def stone_base(name, x, y, base_z, width, depth, height, parent=None):
    box(name, (x, y, base_z + height / 2), (width, depth, height), MATS["stone_dark"], 0.05, parent=parent)
    block_width = 0.72
    rows = max(1, int(height / 0.32))
    columns = int(width / block_width)
    front_y = y - depth / 2 - 0.035
    for row in range(rows):
        shift = block_width / 2 if row % 2 else 0
        for col in range(columns):
            px = x - width / 2 + block_width / 2 + col * block_width + shift
            if px > x + width / 2 - 0.18:
                continue
            mat = MATS["stone"] if (row + col) % 3 else MATS["stone_light"]
            box(f"{name}_Block_{row}_{col}", (px, front_y, base_z + 0.16 + row * 0.32), (block_width - 0.055, 0.08, 0.27), mat, 0.0, parent=parent)


def house(name, x, y, base_z, width, wall_height, wall_mat, balcony_style=False, parent_collection=None):
    root = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(root)
    depth = 3.25
    stone_base(name + "_Base", x, y, base_z, width, depth, 0.62, root)
    box(name + "_Stucco", (x, y, base_z + 0.62 + (wall_height - 0.62) / 2), (width, depth, wall_height - 0.62), wall_mat, 0.09, parent=root)
    roof(name + "_Roof", x, y, base_z + wall_height, width + 0.7, depth + 0.65, 1.05, MATS["terracotta"], root)
    front_y = y - depth / 2 - 0.02
    door(name, x, front_y, base_z + 0.62, 1.05, 2.15, root)
    for wx in (x - width * 0.31, x + width * 0.31):
        window(name + f"_Window_{wx:.1f}", wx, front_y, base_z + 2.15, 0.75, 0.95, True, root)
    if balcony_style and width > 5.0:
        balcony(name + "_Balcony", x, front_y - 0.34, base_z + 2.72, width * 0.58, 0.74, MATS["wood"], False, root)
    return root


def school():
    root = bpy.data.objects.new("School", None)
    bpy.context.collection.objects.link(root)
    x, y, base_z = 0.0, 8.3, 2.2
    width, depth, height = 13.5, 4.0, 5.0
    stone_base("School_StoneFoundation", x, y, base_z, width, depth, 0.75, root)
    box("School_Stucco", (x, y, base_z + 0.75 + (height - 0.75) / 2), (width, depth, height - 0.75), MATS["cream"], 0.1, parent=root)
    roof("School_TiledRoof", x, y, base_z + height, width + 0.9, depth + 0.75, 1.45, MATS["terracotta"], root)
    front_y = y - depth / 2 - 0.03
    # Central triangular pediment with a deep clock niche.
    pediment_vertices = [(-2.4, -0.16, 0), (2.4, -0.16, 0), (0, -0.16, 1.65), (-2.4, 0.16, 0), (2.4, 0.16, 0), (0, 0.16, 1.65)]
    pediment_faces = [(0, 1, 2), (5, 4, 3), (0, 3, 4, 1), (0, 2, 5, 3), (2, 1, 4, 5)]
    pediment = custom_mesh("School_BaroquePediment", pediment_vertices, pediment_faces, MATS["cream"], root, 0.055)
    pediment.location = (x, front_y - 0.02, base_z + height - 0.05)
    sphere("School_PedimentMedallion", (x, front_y - 0.24, base_z + height + 0.62), (0.34, 0.10, 0.34), MATS["teal"], 2, root)
    # Three real arches and stone pillars.
    for index, ax in enumerate((-3.8, 0.0, 3.8)):
        center_z = base_z + 2.55
        box(f"School_ArchRecess_{index}", (ax, front_y - 0.06, base_z + 2.05), (2.4, 0.18, 2.55), MATS["recess"], 0.04, parent=root)
        arch_ring(f"School_ArchRing_{index}", ax, front_y - 0.25, center_z, 1.28, 0.96, 0.30, MATS["stone_trim"], 14, root)
        for side in (-1, 1):
            box(f"School_ArchColumn_{index}_{side}", (ax + side * 1.12, front_y - 0.25, base_z + 1.55), (0.32, 0.30, 2.0), MATS["stone_trim"], 0.045, parent=root)
    door("School_MainDoor", x, front_y - 0.33, base_z + 0.72, 1.42, 2.45, root)
    window("School_LeftWindow", -5.35, front_y - 0.24, base_z + 3.55, 0.82, 1.02, True, root)
    window("School_RightWindow", 5.35, front_y - 0.24, base_z + 3.55, 0.82, 1.02, True, root)
    balcony("School_CarvedBalcony", x, front_y - 0.5, base_z + 3.55, 4.8, 0.88, MATS["wood"], False, root)
    # Quoins keep the silhouette architectural rather than box-like.
    for side in (-1, 1):
        for row in range(9):
            box(f"School_Quoin_{side}_{row}", (side * (width / 2 + 0.04), front_y - 0.16, base_z + 0.42 + row * 0.5), (0.42, 0.28, 0.28), MATS["stone_light"], 0.025, parent=root)
    return root


def library():
    root = house("Library", -10.0, 0.2, 0.0, 7.6, 4.15, MATS["ochre"], True)
    front_y = 0.2 - 3.25 / 2 - 0.03
    balcony("Library_DeepCarvedBalcony", -10.0, front_y - 0.48, 2.92, 5.6, 0.96, MATS["wood"], False, root)
    for x in (-12.4, -7.6):
        window(f"Library_TealWindow_{x}", x, front_y - 0.25, 2.15, 0.78, 1.05, True, root)
    return root


def cafe():
    root = house("Cafe", 10.0, 0.2, 0.0, 7.6, 4.0, MATS["coral"], False)
    front_y = 0.2 - 3.25 / 2 - 0.03
    balcony("Cafe_IronBalcony", 8.65, front_y - 0.45, 2.85, 3.25, 0.82, MATS["metal"], True, root)
    # Striped awning above the shop window.
    awning_y = front_y - 0.62
    for index in range(8):
        mat = MATS["cream"] if index % 2 else MATS["teal"]
        box(f"Cafe_AwningStripe_{index}", (11.25 + (index - 3.5) * 0.37, awning_y, 2.35), (0.38, 0.86, 0.13), mat, 0.025, rotation=(math.radians(-12), 0, 0), parent=root)
    box("Cafe_ShopWindow", (11.25, front_y - 0.12, 1.42), (2.85, 0.12, 1.25), MATS["window"], 0.04, parent=root)
    # Bougainvillea climbs the right corner.
    for index in range(12):
        angle = index * 1.7
        px = 13.25 + math.sin(angle) * 0.32
        pz = 0.65 + index * 0.27
        sphere(f"Cafe_BougainvilleaLeaf_{index}", (px, front_y - 0.31, pz), (0.24, 0.14, 0.20), MATS["leaf"], 1, root)
        if index % 2 == 0:
            sphere(f"Cafe_BougainvilleaBloom_{index}", (px + 0.12, front_y - 0.40, pz + 0.08), (0.15, 0.10, 0.15), MATS["flower"], 1, root)
    return root


def cobblestone_road(name, center_y, top_z, width=36.0, depth=5.0):
    box(name + "_RoadBed", (0, center_y, top_z - 0.14), (width, depth, 0.28), MATS["road_dark"], 0.03)
    paver_w, paver_d = 0.88, 0.68
    rows = int(depth / paver_d)
    cols = int(width / paver_w)
    for row in range(rows):
        shift = paver_w / 2 if row % 2 else 0
        for col in range(cols):
            x = -width / 2 + paver_w / 2 + col * paver_w + shift
            if x > width / 2 - 0.22:
                continue
            y = center_y - depth / 2 + paver_d / 2 + row * paver_d
            mat = MATS["road_light"] if (row * 3 + col) % 7 == 0 else MATS["road"]
            box(f"{name}_Paver_{row}_{col}", (x, y, top_z + 0.025), (paver_w - 0.055, paver_d - 0.055, 0.10), mat, 0.0)


def retaining_wall_and_stairs():
    # Wall is split so the two staircases remain legible and traversable.
    for index, (cx, width) in enumerate(((-12.4, 13.2), (0.0, 6.4), (12.4, 13.2))):
        stone_base(f"RetainingWall_{index}", cx, 3.25, 0.0, width, 0.72, 2.25)
        box(f"RetainingCap_{index}", (cx, 2.82, 2.30), (width + 0.18, 0.92, 0.20), MATS["stone_trim"], 0.055)
    for stair_x in (-4.5, 4.5):
        steps = 11
        for step in range(steps):
            step_height = (step + 1) * 0.2
            step_y = 1.15 + step * 0.26
            box(
                f"Stair_{stair_x}_{step}",
                (stair_x, step_y, step_height / 2),
                (2.45, 0.46, step_height), MATS["stone_trim"], 0.035,
            )
        for side in (-1, 1):
            rail_x = stair_x + side * 1.18
            box(f"StairWall_{stair_x}_{side}", (rail_x, 2.2, 1.15), (0.20, 2.9, 2.3), MATS["stone_dark"], 0.055, rotation=(math.radians(-37), 0, 0))


def tree(name, x, y, z, light=False):
    cylinder(name + "_Trunk", (x, y, z + 1.25), 0.24, 2.5, MATS["wood"], 10)
    leaf_mat = MATS["leaf_light"] if light else MATS["leaf"]
    for index, offset in enumerate(((-0.55, 0, 2.9), (0.55, 0.12, 2.95), (0, -0.2, 3.55), (0, 0.25, 3.05))):
        sphere(name + f"_Crown_{index}", (x + offset[0], y + offset[1], z + offset[2]), (1.0, 0.78, 0.82), leaf_mat, 1)


def lamp(name, x, y, z):
    cylinder(name + "_Post", (x, y, z + 1.4), 0.07, 2.8, MATS["metal"], 8)
    box(name + "_Lantern", (x, y, z + 2.9), (0.38, 0.38, 0.48), MATS["window"], 0.04)
    roof(name + "_Cap", x, y, z + 3.14, 0.58, 0.58, 0.28, MATS["metal"])


def planter(name, x, y, z):
    cylinder(name + "_Pot", (x, y, z + 0.32), 0.38, 0.64, MATS["terracotta"], 10)
    for index in range(7):
        angle = math.tau * index / 7
        sphere(name + f"_Flower_{index}", (x + math.cos(angle) * 0.27, y + math.sin(angle) * 0.27, z + 0.76), (0.18, 0.18, 0.18), MATS["flower"], 1)


def mountain(name, x, y, z, scale, mat):
    vertices = []
    for index in range(5):
        angle = math.tau * index / 5
        vertices.append((x + math.cos(angle) * scale, y + math.sin(angle) * scale * 0.48, z))
    vertices.append((x, y, z + scale * 1.7))
    faces = [tuple(reversed(range(5)))]
    for index in range(5):
        faces.append((index, (index + 1) % 5, 5))
    custom_mesh(name, vertices, faces, mat)


def build_scene():
    # Stepped terrain and continuous streets.
    box("LowerTerrain", (0, -4.0, -0.35), (72, 10.5, 0.7), MATS["earth"], 0.10)
    box("UpperTerrace", (0, 7.1, 1.82), (72, 8.0, 0.76), MATS["earth"], 0.10)
    cobblestone_road("LowerStreet", -4.25, 0.04, 38, 5.6)
    cobblestone_road("UpperStreet", 4.7, 2.25, 38, 4.4)
    box("LowerSidewalk", (0, -1.16, 0.18), (38, 0.58, 0.36), MATS["stone_trim"], 0.04)
    box("UpperSidewalk", (0, 7.0, 2.39), (38, 0.68, 0.36), MATS["stone_trim"], 0.04)
    retaining_wall_and_stairs()
    print("Built terrain, roads, retaining wall, and stairs", flush=True)

    school()
    library()
    cafe()
    print("Built school, library, and cafe", flush=True)
    house("UpperWestResidence", -15.8, 8.35, 2.2, 5.5, 3.75, MATS["teal"], True)
    house("UpperEastResidence", 15.8, 8.35, 2.2, 5.5, 3.65, MATS["ochre"], False)
    house("LowerCenterResidence", 0.0, 0.2, 0.0, 5.1, 3.55, MATS["teal"], True)
    house("LowerWestShop", -16.0, 0.25, 0.0, 4.0, 3.35, MATS["cream"], False)
    house("LowerEastShop", 16.0, 0.25, 0.0, 4.0, 3.35, MATS["ochre"], False)
    print("Built supporting residences", flush=True)

    for index, (x, y, z) in enumerate(((-18, -6.6, 0), (-5.5, -6.8, 0), (5.5, -6.8, 0), (18, -6.5, 0), (-18, 5.4, 2.2), (18, 5.4, 2.2))):
        tree(f"Tree_{index}", x, y, z, index % 3 == 0)
    for index, (x, y, z) in enumerate(((-14, -3.0, 0.1), (-4, -3.0, 0.1), (4, -3.0, 0.1), (14, -3.0, 0.1), (-7, 5.6, 2.3), (7, 5.6, 2.3))):
        lamp(f"Lamp_{index}", x, y, z)
    for index, (x, y, z) in enumerate(((-6.5, -1.4, 0.3), (6.5, -1.4, 0.3), (-4.7, 6.6, 2.52), (4.7, 6.6, 2.52))):
        planter(f"Planter_{index}", x, y, z)

    # Low-poly Andean silhouettes sit behind the real walkable geometry.
    for index in range(9):
        mountain(
            f"Andes_{index}", -24 + index * 6.0, 16.0 + (index % 2) * 1.4, 1.2,
            4.8 + (index % 3) * 1.1,
            MATS["mountain_far"] if index % 2 else MATS["mountain_near"],
        )
    print("Built props and Andean background", flush=True)


def join_meshes_by_material():
    groups = {}
    for obj in list(bpy.data.objects):
        if obj.type != "MESH" or not obj.data.materials:
            continue
        mat = obj.data.materials[0]
        groups.setdefault(mat.name, []).append(obj)
    for material_name, objects in groups.items():
        if len(objects) < 2:
            objects[0].name = "Batch_" + material_name
            continue
        bpy.ops.object.select_all(action="DESELECT")
        for obj in objects:
            obj.select_set(True)
        active = objects[0]
        bpy.context.view_layer.objects.active = active
        bpy.ops.object.join()
        active.name = "Batch_" + material_name
    print(f"Joined scene into {len(groups)} material batches", flush=True)


clear_scene()

MATS = {
    "cream": material("CreamStucco", (0.78, 0.60, 0.35), 0.92),
    "ochre": material("OchreStucco", (0.73, 0.36, 0.16), 0.91),
    "coral": material("CoralStucco", (0.68, 0.22, 0.18), 0.90),
    "teal": material("TealStucco", (0.18, 0.48, 0.48), 0.88),
    "teal_light": material("TealHighlight", (0.32, 0.64, 0.61), 0.86),
    "terracotta": material("TerracottaTiles", (0.48, 0.12, 0.075), 0.84),
    "tile_light": material("SunlitTileRidges", (0.76, 0.28, 0.12), 0.78),
    "stone": material("AndesiteStone", (0.34, 0.32, 0.34), 0.96),
    "stone_light": material("SunlitAndesite", (0.52, 0.47, 0.43), 0.95),
    "stone_dark": material("DarkStoneBase", (0.20, 0.21, 0.25), 0.98),
    "stone_trim": material("WarmStoneTrim", (0.61, 0.52, 0.40), 0.94),
    "road": material("RoadPavers", (0.43, 0.39, 0.39), 0.98),
    "road_light": material("RoadPaverHighlights", (0.58, 0.50, 0.43), 0.97),
    "road_dark": material("RoadMortar", (0.22, 0.23, 0.27), 1.0),
    "earth": material("HighlandEarth", (0.25, 0.28, 0.22), 0.98),
    "wood": material("DarkCarvedWood", (0.20, 0.085, 0.055), 0.89),
    "wood_light": material("CarvedWoodHighlight", (0.40, 0.18, 0.10), 0.86),
    "metal": material("BlackIron", (0.055, 0.075, 0.08), 0.55, 0.52),
    "brass": material("DoorBrass", (0.72, 0.43, 0.10), 0.35, 0.65),
    "window": material("GoldenWindow", (0.27, 0.42, 0.44), 0.22, emission=(0.92, 0.44, 0.12)),
    "recess": material("CoolArchRecess", (0.055, 0.12, 0.16), 0.98),
    "leaf": material("HighlandFoliage", (0.10, 0.27, 0.17), 0.96),
    "leaf_light": material("SunlitFoliage", (0.28, 0.43, 0.21), 0.94),
    "flower": material("Bougainvillea", (0.65, 0.08, 0.25), 0.88),
    "mountain_far": material("DistantAndes", (0.25, 0.36, 0.42), 1.0),
    "mountain_near": material("NearAndes", (0.20, 0.30, 0.31), 1.0),
}

build_scene()
print(f"Built {len(bpy.data.objects)} objects before batching", flush=True)
join_meshes_by_material()

bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(BLEND_PATH))
print(f"Saved {BLEND_PATH}", flush=True)
bpy.ops.export_scene.gltf(
    filepath=str(GLB_PATH),
    export_format="GLB",
    export_apply=True,
    export_cameras=False,
    export_lights=False,
    export_yup=True,
)
print(f"Exported {GLB_PATH}", flush=True)
