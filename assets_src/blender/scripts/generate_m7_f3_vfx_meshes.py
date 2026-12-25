"""
Mageia Realms M7 Fase 3 — Audits all 18 existing VFX FBX (< 3,000 tris) and generates 3 new meshes:
  1. block_shield_hex.fbx   (BlockShieldHex — domed hexagonal shield, < 400 tris)
  2. anime_slash_crescent.fbx (AnimeSlashCrescent — curved tapered slash strip with 0..1 UVs, < 600 tris)
  3. shockwave_dome.fbx     (ShockwaveDome — flared shockwave hemisphere with radial UVs, < 800 tris)
All transforms applied, pivot at origin, clean UVs for UV-scrolling.
"""

import json
import math
import os
import bpy
import bmesh

REPO = r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"
VFX_DIR = os.path.join(REPO, "assets_src", "exports", "vfx")
SCRATCH_DIR = r"C:\Users\USER\.gemini\antigravity\brain\5e160a40-e8db-43d1-a685-7a641a86bd20\scratch"
os.makedirs(VFX_DIR, exist_ok=True)
os.makedirs(SCRATCH_DIR, exist_ok=True)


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


def audit_existing():
    report = []
    for fname in sorted(os.listdir(VFX_DIR)):
        if not fname.lower().endswith(".fbx"):
            continue
        if fname in ("block_shield_hex.fbx", "anime_slash_crescent.fbx", "shockwave_dome.fbx"):
            continue
        clear_scene()
        fpath = os.path.join(VFX_DIR, fname)
        bpy.ops.import_scene.fbx(filepath=fpath)
        tris = 0
        has_uv = False
        for o in bpy.context.scene.objects:
            if o.type == 'MESH':
                tris += count_tris(o)
                if len(o.data.uv_layers) > 0:
                    has_uv = True
        report.append({"file": fname, "tris": tris, "under_3k": tris < 3000, "has_uv": has_uv})
    return report


def export_clean(obj, filename):
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for poly in obj.data.polygons:
        poly.use_smooth = True
    tris = count_tris(obj)
    assert tris < 3000, f"{filename} exceeded 3000 tris: {tris}"
    out = os.path.join(VFX_DIR, filename)
    bpy.ops.export_scene.fbx(
        filepath=out, use_selection=True, object_types={'MESH'},
        apply_unit_scale=True, bake_space_transform=True,
        axis_forward='-Z', axis_up='Y',
    )
    print(f"  [OK] {filename:28s} tris={tris:4d} has_uv={len(obj.data.uv_layers)>0}")
    return {"file": filename, "tris": tris, "under_3k": True, "has_uv": len(obj.data.uv_layers) > 0}


def build_block_shield_hex():
    clear_scene()
    mesh = bpy.data.meshes.new("BlockShieldHex")
    obj = bpy.data.objects.new("BlockShieldHex", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    sides = 6
    rings = [(0.0, 0.38), (0.58, 0.28), (1.0, 0.06), (1.16, -0.06)]
    ring_verts = []
    center = bm.verts.new((0.0, 0.0, rings[0][1]))
    for r, z in rings[1:]:
        row = []
        for s in range(sides):
            ang = (s / sides) * math.tau + math.pi / 6.0
            row.append(bm.verts.new((math.cos(ang) * r * 1.15, math.sin(ang) * r * 1.32, z)))
        ring_verts.append(row)

    # Center fan
    for s in range(sides):
        s_next = (s + 1) % sides
        f = bm.faces.new((center, ring_verts[0][s], ring_verts[0][s_next]))
        for lp in f.loops:
            co = lp.vert.co
            lp[uv_layer].uv = (co.x / 2.68 + 0.5, co.y / 3.06 + 0.5)
    # Outer bands
    for ri in range(len(ring_verts) - 1):
        for s in range(sides):
            s_next = (s + 1) % sides
            f = bm.faces.new((ring_verts[ri][s], ring_verts[ri + 1][s], ring_verts[ri + 1][s_next], ring_verts[ri][s_next]))
            for lp in f.loops:
                co = lp.vert.co
                lp[uv_layer].uv = (co.x / 2.68 + 0.5, co.y / 3.06 + 0.5)

    bm.to_mesh(mesh)
    bm.free()
    return export_clean(obj, "block_shield_hex.fbx")


def build_anime_slash_crescent():
    clear_scene()
    mesh = bpy.data.meshes.new("AnimeSlashCrescent")
    obj = bpy.data.objects.new("AnimeSlashCrescent", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    segs = 28
    rad_steps = 4
    arc_span = math.radians(170)
    verts_grid = []
    for i in range(segs + 1):
        u = i / segs
        ang = (u - 0.5) * arc_span
        taper = math.sin(u * math.pi) ** 0.68
        r_outer = 2.65
        r_inner = r_outer - (1.28 * taper + 0.08)
        col = []
        for j in range(rad_steps + 1):
            v = j / rad_steps
            r = r_inner + (r_outer - r_inner) * v
            y_curve = math.sin(v * math.pi) * 0.14 * taper
            col.append(bm.verts.new((math.sin(ang) * r, y_curve, -math.cos(ang) * r)))
        verts_grid.append(col)

    for i in range(segs):
        for j in range(rad_steps):
            f = bm.faces.new((verts_grid[i][j], verts_grid[i + 1][j], verts_grid[i + 1][j + 1], verts_grid[i][j + 1]))
            uvs = [
                (i / segs, j / rad_steps),
                ((i + 1) / segs, j / rad_steps),
                ((i + 1) / segs, (j + 1) / rad_steps),
                (i / segs, (j + 1) / rad_steps),
            ]
            for lp, uv in zip(f.loops, uvs):
                lp[uv_layer].uv = uv

    bm.to_mesh(mesh)
    bm.free()
    return export_clean(obj, "anime_slash_crescent.fbx")


def build_shockwave_dome():
    clear_scene()
    mesh = bpy.data.meshes.new("ShockwaveDome")
    obj = bpy.data.objects.new("ShockwaveDome", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    segs = 24
    rings = 8
    grid = []
    for r_i in range(rings + 1):
        v = r_i / rings
        # Flared open-top dome starting at ground y=0
        theta = v * math.radians(78)
        radius = 1.0 + math.sin(theta) * 1.15
        height = (1.0 - math.cos(theta)) * 1.65
        row = []
        for s in range(segs):
            ang = (s / segs) * math.tau
            row.append(bm.verts.new((math.cos(ang) * radius, height, math.sin(ang) * radius)))
        grid.append(row)

    for r_i in range(rings):
        for s in range(segs):
            s_next = (s + 1) % segs
            f = bm.faces.new((grid[r_i][s], grid[r_i][s_next], grid[r_i + 1][s_next], grid[r_i + 1][s]))
            uvs = [
                (s / segs, r_i / rings),
                ((s + 1) / segs, r_i / rings),
                ((s + 1) / segs, (r_i + 1) / rings),
                (s / segs, (r_i + 1) / rings),
            ]
            for lp, uv in zip(f.loops, uvs):
                lp[uv_layer].uv = uv

    bm.to_mesh(mesh)
    bm.free()
    return export_clean(obj, "shockwave_dome.fbx")


def main():
    existing = audit_existing()
    created = [
        build_block_shield_hex(),
        build_anime_slash_crescent(),
        build_shockwave_dome(),
    ]
    out_json = os.path.join(SCRATCH_DIR, "vfx_mesh_audit_f3.json")
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump({"existing_18": existing, "new_3": created}, f, indent=2)
    over = [x for x in existing + created if not x["under_3k"]]
    print(f"OK audited {len(existing)} existing + {len(created)} new VFX FBX | over_3k={len(over)} | report={out_json}")


if __name__ == "__main__":
    main()
