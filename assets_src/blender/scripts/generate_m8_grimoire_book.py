"""
Mageia Realms M8 — Articulated 3D Ancestral Grimoire Book (Blender 3.6 LTS, < 800 tris each).
Spine hinge pivot sits STRICTLY at X = 0 so rotating around Y swings covers & leaves naturally:
  1. grimoire_cover_half.fbx  (GrimoireCoverHalf — beveled cover + corner clasps + raised boss medallion)
  2. grimoire_spine.fbx       (GrimoireSpine — curved ribbed leather spine + 4 gold bands + endcaps)
  3. grimoire_page_leaf.fbx   (GrimoirePageLeaf — arched parchment leaf extending along +X from X = 0)
"""

import math
import os
import bpy
import bmesh

REPO = r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"
UI_DIR = os.path.join(REPO, "assets_src", "exports", "ui")
os.makedirs(UI_DIR, exist_ok=True)


def clear_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def count_tris(obj):
    depsgraph = bpy.context.evaluated_depsgraph_get()
    eval_obj = obj.evaluated_get(depsgraph)
    mesh = eval_obj.to_mesh()
    mesh.calc_loop_triangles()
    n = len(mesh.loop_triangles)
    eval_obj.to_mesh_clear()
    return n


def export_clean(obj, filename, smooth=False):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for poly in obj.data.polygons:
        poly.use_smooth = smooth
    tris = count_tris(obj)
    assert tris < 800, f"{filename} exceeded 800 tris: {tris}"
    assert len(obj.data.uv_layers) > 0, f"{filename} missing UV layer"
    out = os.path.join(UI_DIR, filename)
    bpy.ops.export_scene.fbx(
        filepath=out,
        use_selection=True,
        object_types={"MESH"},
        apply_unit_scale=True,
        bake_space_transform=True,
        axis_forward="-Z",
        axis_up="Y",
    )
    print(f"[OK] {filename:28s} tris={tris:4d} has_uv={len(obj.data.uv_layers) > 0}")


def add_box(bm, uv_layer, x0, x1, y0, y1, z0, z1):
    verts = [
        bm.verts.new((x0, y0, z0)),
        bm.verts.new((x1, y0, z0)),
        bm.verts.new((x1, y1, z0)),
        bm.verts.new((x0, y1, z0)),
        bm.verts.new((x0, y0, z1)),
        bm.verts.new((x1, y0, z1)),
        bm.verts.new((x1, y1, z1)),
        bm.verts.new((x0, y1, z1)),
    ]
    faces_idx = [
        (0, 3, 2, 1),  # bottom (-Z)
        (4, 5, 6, 7),  # top (+Z)
        (0, 1, 5, 4),  # -Y
        (2, 3, 7, 6),  # +Y
        (1, 2, 6, 5),  # +X
        (3, 0, 4, 7),  # -X
    ]
    w = max(x1 - x0, 1e-4)
    h = max(y1 - y0, 1e-4)
    for idxs in faces_idx:
        f = bm.faces.new([verts[i] for i in idxs])
        for lp in f.loops:
            co = lp.vert.co
            lp[uv_layer].uv = ((co.x - x0) / w, (co.y - y0) / h)


def build_cover_half():
    clear_scene()
    mesh = bpy.data.meshes.new("GrimoireCoverHalf")
    obj = bpy.data.objects.new("GrimoireCoverHalf", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    # Main leather cover slab: X in [0.0, 2.35], Y in [-1.62, 1.62], Z in [-0.12, 0.12]
    add_box(bm, uv_layer, 0.0, 2.35, -1.62, 1.62, -0.10, 0.10)
    # Recessed bevel outer trim (left/right/top/bottom rails on +Z outer face)
    add_box(bm, uv_layer, 0.08, 2.38, 1.46, 1.65, 0.08, 0.16)
    add_box(bm, uv_layer, 0.08, 2.38, -1.65, -1.46, 0.08, 0.16)
    add_box(bm, uv_layer, 2.20, 2.39, -1.65, 1.65, 0.08, 0.16)
    # Ornate corner clasps on outer edge
    for sy in (-1.0, 1.0):
        add_box(bm, uv_layer, 1.98, 2.41, sy * 1.67 - (0.28 if sy > 0 else 0.0), sy * 1.67 + (0.0 if sy > 0 else 0.28), -0.13, 0.19)
    # Central raised octagonal runic medallion boss
    cx, cy, r_in, r_out, z0, z1 = 1.22, 0.0, 0.42, 0.56, 0.09, 0.19
    sides = 8
    bot_v, top_v = [], []
    for s in range(sides):
        ang = (s / sides) * math.tau + math.pi / 8.0
        bot_v.append(bm.verts.new((cx + math.cos(ang) * r_out, cy + math.sin(ang) * r_out, z0)))
        top_v.append(bm.verts.new((cx + math.cos(ang) * r_in, cy + math.sin(ang) * r_in, z1)))
    cap = bm.faces.new(top_v)
    for lp in cap.loops:
        lp[uv_layer].uv = (0.5 + (lp.vert.co.x - cx) * 0.6, 0.5 + (lp.vert.co.y - cy) * 0.6)
    for s in range(sides):
        sn = (s + 1) % sides
        f = bm.faces.new((bot_v[s], bot_v[sn], top_v[sn], top_v[s]))
        for lp in f.loops:
            lp[uv_layer].uv = (s / sides, 0.5)

    # Full planar UV projection on the main cover top/bottom for crisp GrimoireCover_Ancestral map
    for f in bm.faces:
        if abs(f.normal.z) > 0.9:
            for lp in f.loops:
                lp[uv_layer].uv = (max(0.0, min(1.0, lp.vert.co.x / 2.38)), max(0.0, min(1.0, (lp.vert.co.y + 1.65) / 3.30)))

    bm.to_mesh(mesh)
    bm.free()
    export_clean(obj, "grimoire_cover_half.fbx", smooth=False)


def build_spine():
    clear_scene()
    mesh = bpy.data.meshes.new("GrimoireSpine")
    obj = bpy.data.objects.new("GrimoireSpine", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    # Ribbed curved leather spine centered on X = 0
    segs, y_segs = 10, 6
    grid = []
    for yi in range(y_segs + 1):
        v = yi / y_segs
        y = -1.64 + v * 3.28
        row = []
        for xi in range(segs + 1):
            u = xi / segs
            ang = (u - 0.5) * math.pi * 0.92
            x = math.sin(ang) * 0.34
            z = -0.18 - math.cos(ang) * 0.16
            row.append(bm.verts.new((x, y, z)))
        grid.append(row)
    for yi in range(y_segs):
        for xi in range(segs):
            f = bm.faces.new((grid[yi][xi], grid[yi][xi + 1], grid[yi + 1][xi + 1], grid[yi + 1][xi]))
            for lp, uv in zip(f.loops, [(xi / segs, yi / y_segs), ((xi + 1) / segs, yi / y_segs), ((xi + 1) / segs, (yi + 1) / y_segs), (xi / segs, (yi + 1) / y_segs)]):
                lp[uv_layer].uv = uv
    # 4 raised gold ridge bands + 2 endcaps
    for y_band in (-1.56, -0.92, -0.32, 0.32, 0.92, 1.56):
        h = 0.08 if abs(y_band) > 1.3 else 0.06
        add_box(bm, uv_layer, -0.32, 0.32, y_band - h, y_band + h, -0.39, -0.14)

    bm.to_mesh(mesh)
    bm.free()
    export_clean(obj, "grimoire_spine.fbx", smooth=True)


def build_page_leaf():
    clear_scene()
    mesh = bpy.data.meshes.new("GrimoirePageLeaf")
    obj = bpy.data.objects.new("GrimoirePageLeaf", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    # Gently arched antique parchment leaf extending from X = 0 to X = 2.18
    nx, ny = 10, 4
    thick = 0.025
    top_g, bot_g = [], []
    for yi in range(ny + 1):
        v = yi / ny
        y = -1.48 + v * 2.96
        tr, br = [], []
        for xi in range(nx + 1):
            u = xi / nx
            x = u * 2.18
            arch = math.sin(u * math.pi) * 0.16 - (u * u) * 0.04
            tr.append(bm.verts.new((x, y, arch + thick * 0.5)))
            br.append(bm.verts.new((x, y, arch - thick * 0.5)))
        top_g.append(tr)
        bot_g.append(br)

    for yi in range(ny):
        v0, v1 = yi / ny, (yi + 1) / ny
        for xi in range(nx):
            u0, u1 = xi / nx, (xi + 1) / nx
            ft = bm.faces.new((top_g[yi][xi], top_g[yi][xi + 1], top_g[yi + 1][xi + 1], top_g[yi + 1][xi]))
            for lp, uv in zip(ft.loops, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]):
                lp[uv_layer].uv = uv
            fb = bm.faces.new((bot_g[yi][xi], bot_g[yi + 1][xi], bot_g[yi + 1][xi + 1], bot_g[yi][xi + 1]))
            for lp, uv in zip(fb.loops, [(u0, v0), (u0, v1), (u1, v1), (u1, v0)]):
                lp[uv_layer].uv = uv
    # Outer gilded edge strip
    for yi in range(ny):
        f = bm.faces.new((bot_g[yi][nx], bot_g[yi + 1][nx], top_g[yi + 1][nx], top_g[yi][nx]))
        for lp in f.loops:
            lp[uv_layer].uv = (0.98, 0.5)

    bm.to_mesh(mesh)
    bm.free()
    export_clean(obj, "grimoire_page_leaf.fbx", smooth=True)


def main():
    build_cover_half()
    build_spine()
    build_page_leaf()


if __name__ == "__main__":
    main()
