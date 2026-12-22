"""
Mageia Realms — Paso 2A Arena 3D + Arcane Golem + Mana Crystal + Crater Slabs Pack (Blender 3.6 LTS)
Generates:
  1. Shared Trim Sheet / Color Palette Atlas (1024x1024 PNG):
     assets_src/exports/arena/arena_trim_sheet_1024.png
  2. Master Blender 3.6 LTS file (save_version=0, 0 *.blend1):
     assets_src/blender/arena/paso2a_arena_pack.blend
  3. Game-ready FBX meshes (1 stud = 0.28 m, pivot (0,0,0), 0 ngons, outward normals):
     assets_src/exports/arena/arena_pillar_runic.fbx     (<= 2,800 tris)
     assets_src/exports/arena/arena_arch_gateway.fbx     (<= 3,500 tris)
     assets_src/exports/arena/arena_central_altar.fbx    (<= 3,200 tris)
     assets_src/exports/arena/arena_platform_rim.fbx     (<= 2,400 tris)
     assets_src/exports/arena/arcane_golem_body.fbx      (<= 3,500 tris)
     assets_src/exports/arena/mana_crystal_faceted.fbx   (<= 1,000 tris)
     assets_src/exports/arena/ground_slab_a.fbx          (<= 400 tris)
     assets_src/exports/arena/ground_slab_b.fbx          (<= 400 tris)
     assets_src/exports/arena/ground_slab_c.fbx          (<= 400 tris)
"""

import json
import math
import os
import random
import bpy
import bmesh
from mathutils import Vector, Matrix, Euler

REPO_ROOT = r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"
BLEND_DIR = os.path.join(REPO_ROOT, "assets_src", "blender", "arena")
EXPORT_DIR = os.path.join(REPO_ROOT, "assets_src", "exports", "arena")
TRIM_SHEET_PATH = os.path.join(EXPORT_DIR, "arena_trim_sheet_1024.png")
os.makedirs(BLEND_DIR, exist_ok=True)
os.makedirs(EXPORT_DIR, exist_ok=True)

STUD = 0.28  # 1 Roblox Stud = 0.28 meters

# Safe UV bounds (u0, v0, u1, v1) inside each 512x256 tile of the 1024x1024 Trim Sheet
# Blender UV v=1 is top of PNG, v=0 is bottom of PNG.
UV_TILES = {
    "obsidian_stone": (0.04, 0.78, 0.46, 0.96),
    "arcane_slate":   (0.54, 0.78, 0.96, 0.96),
    "deep_obsidian":  (0.04, 0.53, 0.46, 0.71),
    "rune_slate":     (0.54, 0.53, 0.96, 0.71),
    "celestial_gold": (0.04, 0.28, 0.46, 0.46),
    "antique_bronze": (0.54, 0.28, 0.96, 0.46),
    "runic_crystal":  (0.04, 0.03, 0.46, 0.21),
    "warm_amber":     (0.54, 0.03, 0.96, 0.21),
}

BUDGETS = {
    "arena_pillar_runic": 2800,
    "arena_arch_gateway": 3500,
    "arena_central_altar": 3200,
    "arena_platform_rim": 2400,
    "arcane_golem_body": 3500,
    "mana_crystal_faceted": 1000,
    "ground_slab_a": 400,
    "ground_slab_b": 400,
    "ground_slab_c": 400,
}


def reset_scene():
    bpy.context.preferences.filepaths.save_version = 0
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for col in list(bpy.data.collections):
        bpy.data.collections.remove(col, do_unlink=True)
    for mesh in list(bpy.data.meshes):
        bpy.data.meshes.remove(mesh, do_unlink=True)
    for mat in list(bpy.data.materials):
        bpy.data.materials.remove(mat, do_unlink=True)
    for img in list(bpy.data.images):
        bpy.data.images.remove(img, do_unlink=True)


def make_trim_material():
    mat = bpy.data.materials.new("ArenaTrimMat")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = 0.42
    bsdf.inputs["Specular"].default_value = 0.45  # Blender 3.6 LTS API
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    if os.path.isfile(TRIM_SHEET_PATH):
        tex = nt.nodes.new("ShaderNodeTexImage")
        tex.image = bpy.data.images.load(TRIM_SHEET_PATH, check_existing=True)
        nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    return mat


def make_neutral_stone_material():
    mat = bpy.data.materials.new("NeutralFloorInheritMat")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    bsdf = nt.nodes.new("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Base Color"].default_value = (0.35, 0.38, 0.45, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.72
    bsdf.inputs["Specular"].default_value = 0.25
    nt.links.new(bsdf.outputs["BSDF"], out.inputs["Surface"])
    return mat


def assign_tile_uv(bm, faces, tile_name):
    uv_layer = bm.loops.layers.uv.verify()
    u0, v0, u1, v1 = UV_TILES[tile_name]
    du, dv = u1 - u0, v1 - v0
    for f in faces:
        n = f.normal
        # Project onto dominant orthogonal plane for clean non-stretched tile UVs
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        coords = []
        for l in f.loops:
            co = l.vert.co
            if az >= ax and az >= ay:
                coords.append((co.x, co.y))
            elif ax >= ay:
                coords.append((co.y, co.z))
            else:
                coords.append((co.x, co.z))
        xs = [c[0] for c in coords]
        ys = [c[1] for c in coords]
        min_x, max_x = min(xs), max(xs)
        min_y, max_y = min(ys), max(ys)
        span_x = max(max_x - min_x, 1e-4)
        span_y = max(max_y - min_y, 1e-4)
        for l, (px, py) in zip(f.loops, coords):
            nu = (px - min_x) / span_x
            nv = (py - min_y) / span_y
            l[uv_layer].uv = (u0 + nu * du, v0 + nv * dv)


def assign_box_uv(bm, faces):
    uv_layer = bm.loops.layers.uv.verify()
    for f in faces:
        n = f.normal
        ax, ay, az = abs(n.x), abs(n.y), abs(n.z)
        coords = []
        for l in f.loops:
            co = l.vert.co
            if az >= ax and az >= ay:
                coords.append((co.x, co.y))
            elif ax >= ay:
                coords.append((co.y, co.z))
            else:
                coords.append((co.x, co.z))
        xs = [c[0] for c in coords]
        ys = [c[1] for c in coords]
        min_x, max_x = min(xs), max(xs)
        min_y, max_y = min(ys), max(ys)
        span_x = max(max_x - min_x, 1e-4)
        span_y = max(max_y - min_y, 1e-4)
        for l, (px, py) in zip(f.loops, coords):
            l[uv_layer].uv = (
                0.05 + 0.90 * ((px - min_x) / span_x),
                0.05 + 0.90 * ((py - min_y) / span_y),
            )


def add_prism(bm, sides, r_bot, r_top, z0, z1, tile, rot_z=0.0, center=(0.0, 0.0)):
    cx, cy = center
    mat_t = Matrix.Translation((cx, cy, (z0 + z1) * 0.5)) @ Matrix.Rotation(rot_z, 4, 'Z')
    res = bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=sides,
        radius1=r_bot,
        radius2=r_top,
        depth=(z1 - z0),
        matrix=mat_t,
    )
    verts = set(res["verts"])
    faces = [f for f in bm.faces if all(v in verts for v in f.verts)]
    bmesh.ops.recalc_face_normals(bm, faces=faces)
    assign_tile_uv(bm, faces, tile)
    return faces


def add_box(bm, sx, sy, sz, pos, tile, rot=(0.0, 0.0, 0.0), bevel_amt=0.0):
    m = Matrix.Translation(pos) @ Euler(rot, 'XYZ').to_matrix().to_4x4() @ Matrix.Diagonal((sx, sy, sz, 1.0))
    res = bmesh.ops.create_cube(bm, size=1.0, matrix=m)
    verts = set(res["verts"])
    edges = [e for e in bm.edges if e.verts[0] in verts and e.verts[1] in verts]
    if bevel_amt > 0.0:
        bmesh.ops.bevel(bm, geom=edges, offset=bevel_amt, segments=1, affect='EDGES', clamp_overlap=True)
        verts = set()
        for f in bm.faces:
            pass
    # Collect faces connected to box region via center proximity or created faces
    # Safer: build into temp bmesh and merge!
    return verts


def merge_part_bm(dst_bm, src_bm, tile=None):
    bmesh.ops.recalc_face_normals(src_bm, faces=src_bm.faces)
    bmesh.ops.triangulate(src_bm, faces=src_bm.faces)
    if tile is not None:
        assign_tile_uv(src_bm, src_bm.faces, tile)
    else:
        assign_box_uv(src_bm, src_bm.faces)
    uv_src = src_bm.loops.layers.uv.verify()
    uv_dst = dst_bm.loops.layers.uv.verify()
    vmap = {}
    for v in src_bm.verts:
        vmap[v] = dst_bm.verts.new(v.co)
    for f in src_bm.faces:
        try:
            nf = dst_bm.faces.new([vmap[v] for v in f.verts])
            for ls, ld in zip(f.loops, nf.loops):
                ld[uv_dst].uv = ls[uv_src].uv
        except ValueError:
            pass
    src_bm.free()


def add_beveled_box(dst_bm, sx, sy, sz, pos, tile, rot=(0.0, 0.0, 0.0), bevel=0.03):
    sb = bmesh.new()
    bmesh.ops.create_cube(sb, size=1.0)
    bmesh.ops.scale(sb, vec=(sx, sy, sz), verts=sb.verts)
    if bevel > 0.0:
        bmesh.ops.bevel(sb, geom=list(sb.edges), offset=min(bevel, min(sx, sy, sz) * 0.22), segments=1, affect='EDGES', clamp_overlap=True)
    m = Matrix.Translation(pos) @ Euler(rot, 'XYZ').to_matrix().to_4x4()
    bmesh.ops.transform(sb, matrix=m, verts=sb.verts)
    merge_part_bm(dst_bm, sb, tile)


def add_cylinder_part(dst_bm, sides, r1, r2, height, pos, tile, rot=(0.0, 0.0, 0.0), bevel=0.0):
    sb = bmesh.new()
    bmesh.ops.create_cone(sb, cap_ends=True, cap_tris=False, segments=sides, radius1=r1, radius2=r2, depth=height)
    if bevel > 0.0:
        bmesh.ops.bevel(sb, geom=list(sb.edges), offset=bevel, segments=1, affect='EDGES', clamp_overlap=True)
    m = Matrix.Translation(pos) @ Euler(rot, 'XYZ').to_matrix().to_4x4()
    bmesh.ops.transform(sb, matrix=m, verts=sb.verts)
    merge_part_bm(dst_bm, sb, tile)


def add_ring_part(dst_bm, segs, r_outer, r_inner, height, pos, tile, rot=(0.0, 0.0, 0.0)):
    sb = bmesh.new()
    hz = height * 0.5
    rings = []
    for z in (-hz, hz):
        for r in (r_inner, r_outer):
            ring = []
            for i in range(segs):
                a = (i / segs) * math.tau
                ring.append(sb.verts.new((math.cos(a) * r, math.sin(a) * r, z)))
            rings.append(ring)
    # rings: 0=bot_in, 1=bot_out, 2=top_in, 3=top_out
    for i in range(segs):
        j = (i + 1) % segs
        sb.faces.new([rings[0][i], rings[1][i], rings[1][j], rings[0][j]])  # bottom
        sb.faces.new([rings[2][i], rings[2][j], rings[3][j], rings[3][i]])  # top
        sb.faces.new([rings[1][i], rings[3][i], rings[3][j], rings[1][j]])  # outer
        sb.faces.new([rings[0][i], rings[0][j], rings[2][j], rings[2][i]])  # inner
    m = Matrix.Translation(pos) @ Euler(rot, 'XYZ').to_matrix().to_4x4()
    bmesh.ops.transform(sb, matrix=m, verts=sb.verts)
    merge_part_bm(dst_bm, sb, tile)


def finalize_object(name, bm, mat, col):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.triangulate(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    mesh.materials.append(mat)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    col.objects.link(obj)
    # Verify zero ngons & outward normals
    ngons = sum(1 for p in mesh.polygons if len(p.vertices) > 4)
    tris = sum(len(p.vertices) - 2 for p in mesh.polygons)
    assert ngons == 0, f"{name} has {ngons} ngons!"
    assert tris <= BUDGETS[name], f"{name} exceeds tri budget: {tris} > {BUDGETS[name]}"
    return obj, tris


# ---------------------------------------------------------------------------
# 1. Stylized Runic Pillar (height ~26 studs, octagonal obsidian + gold + cyan crystal)
# ---------------------------------------------------------------------------
def build_arena_pillar(mat, col):
    bm = bmesh.new()
    # Stepped octagonal plinth base
    add_cylinder_part(bm, 8, 3.6 * STUD, 3.2 * STUD, 1.4 * STUD, (0, 0, 0.7 * STUD), "deep_obsidian", rot=(0, 0, math.pi / 8))
    add_cylinder_part(bm, 8, 3.0 * STUD, 2.5 * STUD, 1.8 * STUD, (0, 0, 2.3 * STUD), "obsidian_stone", rot=(0, 0, math.pi / 8))
    # Gold collar ring at base
    add_cylinder_part(bm, 8, 2.65 * STUD, 2.55 * STUD, 0.55 * STUD, (0, 0, 3.45 * STUD), "celestial_gold", rot=(0, 0, math.pi / 8))
    # Fluted tapered obsidian shaft (lower + rune mid-band + upper)
    add_cylinder_part(bm, 8, 2.2 * STUD, 1.95 * STUD, 7.0 * STUD, (0, 0, 7.2 * STUD), "obsidian_stone", rot=(0, 0, math.pi / 8))
    add_cylinder_part(bm, 8, 2.15 * STUD, 2.15 * STUD, 3.2 * STUD, (0, 0, 12.2 * STUD), "rune_slate", rot=(0, 0, math.pi / 8))
    add_cylinder_part(bm, 8, 1.9 * STUD, 1.65 * STUD, 6.2 * STUD, (0, 0, 16.9 * STUD), "obsidian_stone", rot=(0, 0, math.pi / 8))
    # 4 vertical sculpted gold buttress ribs along shaft
    for k in range(4):
        ang = k * (math.pi * 0.5)
        px, py = math.cos(ang) * 2.05 * STUD, math.sin(ang) * 2.05 * STUD
        add_beveled_box(bm, 0.42 * STUD, 0.52 * STUD, 15.6 * STUD, (px, py, 11.4 * STUD), "antique_bronze", rot=(0, 0, ang), bevel=0.015)
        # Small cyan crystal inlay nodes on mid-band
        nx, ny = math.cos(ang + math.pi / 4) * 2.18 * STUD, math.sin(ang + math.pi / 4) * 2.18 * STUD
        add_beveled_box(bm, 0.28 * STUD, 0.28 * STUD, 2.0 * STUD, (nx, ny, 12.2 * STUD), "runic_crystal", rot=(0, 0, ang + math.pi / 4), bevel=0.01)
    # Ornate flared capital + celestial gold crown
    add_cylinder_part(bm, 8, 1.75 * STUD, 2.85 * STUD, 1.6 * STUD, (0, 0, 20.8 * STUD), "arcane_slate", rot=(0, 0, math.pi / 8))
    add_cylinder_part(bm, 8, 3.05 * STUD, 2.75 * STUD, 0.75 * STUD, (0, 0, 21.95 * STUD), "celestial_gold", rot=(0, 0, math.pi / 8))
    # Floating golden astrolabe crown ring + cyan crystal finial spire
    add_ring_part(bm, 16, 2.4 * STUD, 2.0 * STUD, 0.35 * STUD, (0, 0, 23.8 * STUD), "celestial_gold", rot=(math.radians(14), 0, 0))
    add_cylinder_part(bm, 6, 0.95 * STUD, 0.02 * STUD, 2.8 * STUD, (0, 0, 25.0 * STUD), "runic_crystal")
    add_cylinder_part(bm, 6, 0.02 * STUD, 0.95 * STUD, 1.2 * STUD, (0, 0, 23.0 * STUD), "runic_crystal")
    return finalize_object("arena_pillar_runic", bm, mat, col)


# ---------------------------------------------------------------------------
# 2. Peripheral Magitec Stone Archway — Continuous Solid Vaulted Arch (0 gaps)
# ---------------------------------------------------------------------------
def build_arena_arch(mat, col):
    bm = bmesh.new()
    half_span = 9.5 * STUD
    for side in (-1, 1):
        sx = side * half_span
        add_beveled_box(bm, 4.6 * STUD, 4.6 * STUD, 2.2 * STUD, (sx, 0, 1.1 * STUD), "deep_obsidian", bevel=0.04)
        add_beveled_box(bm, 3.6 * STUD, 3.6 * STUD, 12.6 * STUD, (sx, 0, 8.3 * STUD), "obsidian_stone", bevel=0.04)
        add_beveled_box(bm, 4.2 * STUD, 4.2 * STUD, 1.2 * STUD, (sx, 0, 14.8 * STUD), "celestial_gold", bevel=0.025)
        add_beveled_box(bm, 0.55 * STUD, 1.9 * STUD, 10.6 * STUD, (sx - side * 1.7 * STUD, 0, 8.4 * STUD), "rune_slate", bevel=0.015)

    # Continuous swept solid vaulted stone arch spanning from -half_span to +half_span
    arch_r = half_span
    arch_cz = 14.8 * STUD
    arch_h = 6.6 * STUD
    thick_rad = 1.65 * STUD
    half_depth = 1.75 * STUD
    segs = 14
    sb = bmesh.new()
    profile_rings = []
    for i in range(segs + 1):
        t = i / segs
        ang = math.pi * (1.0 - t)
        cx = math.cos(ang) * arch_r
        cz = arch_cz + math.sin(ang) * arch_h
        # Outward normal of ellipse
        nx, nz = math.cos(ang) / max(arch_r, 1e-4), math.sin(ang) / max(arch_h, 1e-4)
        nlen = math.hypot(nx, nz)
        nx, nz = nx / nlen, nz / nlen
        ring = [
            sb.verts.new((cx - nx * thick_rad, -half_depth, cz - nz * thick_rad)),
            sb.verts.new((cx + nx * thick_rad, -half_depth, cz + nz * thick_rad)),
            sb.verts.new((cx + nx * thick_rad,  half_depth, cz + nz * thick_rad)),
            sb.verts.new((cx - nx * thick_rad,  half_depth, cz - nz * thick_rad)),
        ]
        profile_rings.append(ring)
    for i in range(segs):
        r0, r1 = profile_rings[i], profile_rings[i + 1]
        for k in range(4):
            kn = (k + 1) % 4
            sb.faces.new([r0[k], r0[kn], r1[kn], r1[k]])
    sb.faces.new(list(reversed(profile_rings[0])))
    sb.faces.new(profile_rings[-1])
    merge_part_bm(bm, sb, "arcane_slate")

    # Sculpted celestial gold keystone collar wrapping the crown + runic crystal spire
    crown_z = arch_cz + arch_h
    add_beveled_box(bm, 3.6 * STUD, 4.1 * STUD, 3.9 * STUD, (0, 0, crown_z + 0.2 * STUD), "celestial_gold", bevel=0.04)
    add_cylinder_part(bm, 6, 1.1 * STUD, 0.02 * STUD, 3.2 * STUD, (0, 0, crown_z + 3.6 * STUD), "runic_crystal")
    add_ring_part(bm, 12, 2.1 * STUD, 1.72 * STUD, 0.35 * STUD, (0, 0, crown_z + 2.3 * STUD), "celestial_gold", rot=(math.pi * 0.5, 0, 0))
    return finalize_object("arena_arch_gateway", bm, mat, col)


# ---------------------------------------------------------------------------
# 3. Central Sanctuary Altar — Non-Coplanar Stepped Rings (>= 0.14 studs sep, 0 Z-fighting)
# ---------------------------------------------------------------------------
def build_central_altar(mat, col):
    bm = bmesh.new()
    # Strictly separated vertical layers (>= 0.14 studs) AND non-overlapping ring radii:
    # Layer 1: Outer obsidian plinth (z: 0.00 -> 0.44)
    add_cylinder_part(bm, 24, 15.6 * STUD, 15.0 * STUD, 0.44 * STUD, (0, 0, 0.22 * STUD), "obsidian_stone")
    # Layer 2: Outer celestial gold trim ring (r: 13.6..14.8, z: 0.44 -> 0.60, top=0.60)
    add_ring_part(bm, 24, 14.8 * STUD, 13.6 * STUD, 0.16 * STUD, (0, 0, 0.52 * STUD), "celestial_gold")
    # Layer 3: Inner slate sanctuary platform (r: 0..11.2, z: 0.44 -> 0.76, top=0.76)
    add_cylinder_part(bm, 24, 11.4 * STUD, 11.0 * STUD, 0.32 * STUD, (0, 0, 0.60 * STUD), "arcane_slate")
    # Layer 4: Outer cyan runic ring sitting on slate edge (r: 9.7..10.7, z: 0.76 -> 0.92, top=0.92)
    add_ring_part(bm, 24, 10.7 * STUD, 9.7 * STUD, 0.16 * STUD, (0, 0, 0.84 * STUD), "runic_crystal")
    # Layer 5: Inner gold astrolabe ring separated radially (r: 5.5..6.3, z: 0.76 -> 0.92, top=0.92 — disjoint radii, zero overlap)
    add_ring_part(bm, 20, 6.3 * STUD, 5.5 * STUD, 0.16 * STUD, (0, 0, 0.84 * STUD), "celestial_gold")
    # 8 radial bronze inlay spokes strictly between inner slate (11.2) and outer gold ring (13.6) at top=0.58
    for k in range(8):
        ang = k * (math.pi / 4.0)
        rx, ry = math.cos(ang) * 12.4 * STUD, math.sin(ang) * 12.4 * STUD
        add_beveled_box(bm, 2.2 * STUD, 0.50 * STUD, 0.14 * STUD, (rx, ry, 0.51 * STUD), "antique_bronze", rot=(0, 0, ang), bevel=0.01)
    # 4 low sculpted ornamental perimeter corner pylons outside inner battle circle
    for k in range(4):
        ang = k * (math.pi * 0.5) + math.pi * 0.25
        px, py = math.cos(ang) * 14.5 * STUD, math.sin(ang) * 14.5 * STUD
        add_beveled_box(bm, 1.5 * STUD, 1.5 * STUD, 1.4 * STUD, (px, py, 0.7 * STUD), "deep_obsidian", rot=(0, 0, ang), bevel=0.03)
        add_beveled_box(bm, 1.1 * STUD, 1.1 * STUD, 0.35 * STUD, (px, py, 1.58 * STUD), "celestial_gold", rot=(0, 0, ang), bevel=0.015)
        add_cylinder_part(bm, 6, 0.38 * STUD, 0.02 * STUD, 1.0 * STUD, (px, py, 2.26 * STUD), "runic_crystal")
    return finalize_object("arena_central_altar", bm, mat, col)


# ---------------------------------------------------------------------------
# 4. Circular Arena Raised Rim Segment (16 segments form full 68-stud ring)
# ---------------------------------------------------------------------------
def build_platform_rim(mat, col):
    bm = bmesh.new()
    # One curved/beveled stone curb section (~26.5 studs chord, 3.6 studs high)
    add_beveled_box(bm, 26.8 * STUD, 4.2 * STUD, 2.8 * STUD, (0, 0, 1.4 * STUD), "obsidian_stone", bevel=0.05)
    add_beveled_box(bm, 27.0 * STUD, 3.4 * STUD, 0.7 * STUD, (0, 0, 3.05 * STUD), "arcane_slate", bevel=0.03)
    add_beveled_box(bm, 26.4 * STUD, 0.65 * STUD, 0.35 * STUD, (0, -1.65 * STUD, 3.45 * STUD), "celestial_gold", bevel=0.015)
    # 2 decorative crenellation blocks
    for sx in (-8.5 * STUD, 8.5 * STUD):
        add_beveled_box(bm, 3.2 * STUD, 4.6 * STUD, 1.6 * STUD, (sx, 0, 3.8 * STUD), "deep_obsidian", bevel=0.03)
        add_beveled_box(bm, 2.2 * STUD, 0.45 * STUD, 0.9 * STUD, (sx, -2.2 * STUD, 3.7 * STUD), "runic_crystal", bevel=0.01)
    return finalize_object("arena_platform_rim", bm, mat, col)


# ---------------------------------------------------------------------------
# 5. Stylized Low-Poly Arcane Golem (obsidian armor, floating gold pauldrons, crystal core)
# ---------------------------------------------------------------------------
def build_arcane_golem(mat, col):
    bm = bmesh.new()
    # Stepped circular rune pedestal (y=0 at bottom)
    add_cylinder_part(bm, 8, 2.8 * STUD, 2.4 * STUD, 0.7 * STUD, (0, 0, 0.35 * STUD), "deep_obsidian", rot=(0, 0, math.pi / 8))
    add_cylinder_part(bm, 8, 2.1 * STUD, 1.8 * STUD, 0.55 * STUD, (0, 0, 0.95 * STUD), "arcane_slate", rot=(0, 0, math.pi / 8))
    add_ring_part(bm, 16, 2.25 * STUD, 2.0 * STUD, 0.14 * STUD, (0, 0, 1.25 * STUD), "runic_crystal")
    # Floating tapered lower pelvic core + waist gold belt
    add_cylinder_part(bm, 6, 0.65 * STUD, 1.15 * STUD, 1.3 * STUD, (0, 0, 2.2 * STUD), "deep_obsidian")
    add_cylinder_part(bm, 6, 1.25 * STUD, 1.35 * STUD, 0.38 * STUD, (0, 0, 2.95 * STUD), "celestial_gold")
    # Broad heroic sculpted obsidian torso + armored chestplate
    add_cylinder_part(bm, 6, 1.25 * STUD, 1.85 * STUD, 2.2 * STUD, (0, 0, 4.25 * STUD), "obsidian_stone")
    add_beveled_box(bm, 2.5 * STUD, 1.55 * STUD, 1.5 * STUD, (0, 0.1 * STUD, 4.75 * STUD), "arcane_slate", bevel=0.04)
    # Gold collar gorget
    add_ring_part(bm, 8, 1.45 * STUD, 1.05 * STUD, 0.35 * STUD, (0, 0, 5.55 * STUD), "celestial_gold")
    # Faceted cyan crystal chest core protruding forward (-Y is front in Blender -> -Z forward in FBX!)
    add_cylinder_part(bm, 6, 0.58 * STUD, 0.02 * STUD, 0.95 * STUD, (0, -0.92 * STUD, 4.75 * STUD), "runic_crystal", rot=(math.pi * 0.5, 0, 0))
    add_cylinder_part(bm, 6, 0.02 * STUD, 0.58 * STUD, 0.55 * STUD, (0, -0.55 * STUD, 4.75 * STUD), "runic_crystal", rot=(math.pi * 0.5, 0, 0))
    # Floating winged celestial gold pauldrons (detached hovering look!)
    for side in (-1, 1):
        px = side * 2.15 * STUD
        add_beveled_box(bm, 1.35 * STUD, 1.55 * STUD, 0.72 * STUD, (px, 0, 5.45 * STUD), "celestial_gold", rot=(0, side * math.radians(-22), 0), bevel=0.03)
        add_beveled_box(bm, 0.95 * STUD, 1.2 * STUD, 0.45 * STUD, (px + side * 0.32 * STUD, 0, 5.88 * STUD), "antique_bronze", rot=(0, side * math.radians(-34), 0), bevel=0.02)
        # Sculpted hovering stone forearms & runic gauntlets
        ax = side * 2.25 * STUD
        add_beveled_box(bm, 0.88 * STUD, 0.96 * STUD, 1.85 * STUD, (ax, -0.25 * STUD, 3.85 * STUD), "obsidian_stone", rot=(math.radians(18), side * math.radians(10), 0), bevel=0.03)
        add_beveled_box(bm, 1.0 * STUD, 1.05 * STUD, 0.32 * STUD, (ax, -0.45 * STUD, 3.05 * STUD), "celestial_gold", rot=(math.radians(18), side * math.radians(10), 0), bevel=0.015)
        add_beveled_box(bm, 0.75 * STUD, 0.85 * STUD, 0.75 * STUD, (ax, -0.58 * STUD, 2.55 * STUD), "deep_obsidian", rot=(math.radians(12), 0, 0), bevel=0.02)
    # Chiseled angular helmeted head + glowing cyan visor + floating golden halo crown
    add_cylinder_part(bm, 6, 0.75 * STUD, 0.92 * STUD, 1.35 * STUD, (0, 0, 6.45 * STUD), "obsidian_stone")
    add_beveled_box(bm, 1.15 * STUD, 0.25 * STUD, 0.26 * STUD, (0, -0.82 * STUD, 6.52 * STUD), "runic_crystal", bevel=0.01)
    add_beveled_box(bm, 0.32 * STUD, 1.35 * STUD, 0.48 * STUD, (0, 0.05 * STUD, 7.22 * STUD), "celestial_gold", bevel=0.015)
    add_ring_part(bm, 12, 1.25 * STUD, 1.02 * STUD, 0.20 * STUD, (0, 0, 7.65 * STUD), "celestial_gold", rot=(math.radians(10), 0, 0))
    return finalize_object("arcane_golem_body", bm, mat, col)


# ---------------------------------------------------------------------------
# 6. Faceted Mana Crystal + Floating Gold Halo Ring
# ---------------------------------------------------------------------------
def build_mana_crystal(mat, col):
    bm = bmesh.new()
    # Double-terminated hexagonal crystal shard centered at z=0
    add_cylinder_part(bm, 6, 0.62 * STUD, 0.02 * STUD, 1.25 * STUD, (0, 0, 0.85 * STUD), "runic_crystal")
    add_cylinder_part(bm, 6, 0.62 * STUD, 0.62 * STUD, 0.45 * STUD, (0, 0, 0.0), "runic_crystal")
    add_cylinder_part(bm, 6, 0.02 * STUD, 0.62 * STUD, 1.05 * STUD, (0, 0, -0.75 * STUD), "runic_crystal")
    # Small twin satellite crystal shards
    for side in (-1, 1):
        add_cylinder_part(
            bm, 5, 0.24 * STUD, 0.02 * STUD, 0.75 * STUD,
            (side * 0.68 * STUD, 0.1 * STUD, -0.15 * STUD), "runic_crystal",
            rot=(0, side * math.radians(24), 0)
        )
    # Tilted floating sculpted celestial gold ring around crystal
    add_ring_part(bm, 16, 1.22 * STUD, 1.02 * STUD, 0.16 * STUD, (0, 0, 0.05 * STUD), "celestial_gold", rot=(math.radians(28), math.radians(-18), 0))
    return finalize_object("mana_crystal_faceted", bm, mat, col)


# ---------------------------------------------------------------------------
# 7. Irregular Fractured Crater Ground Slabs (A, B, C) — Cell-Fracture style
# ---------------------------------------------------------------------------
def build_ground_slab(name, seed, mat, col):
    rng = random.Random(seed)
    bm = bmesh.new()
    sb = bmesh.new()
    sides = rng.choice([6, 7, 8])
    rad_x = rng.uniform(0.95, 1.35) * STUD
    rad_y = rng.uniform(0.85, 1.25) * STUD
    thick = rng.uniform(0.45, 0.72) * STUD

    bot_verts, top_verts = [], []
    angles = sorted([i * (math.tau / sides) + rng.uniform(-0.22, 0.22) for i in range(sides)])
    for ang in angles:
        r_var = rng.uniform(0.68, 1.18)
        bx = math.cos(ang) * rad_x * r_var
        by = math.sin(ang) * rad_y * r_var
        # Tapered irregular fractured polygon (wider jagged top, wedged broken underside)
        taper = rng.uniform(0.76, 0.94)
        z_top = thick * 0.5 + rng.uniform(-0.08, 0.10) * STUD
        z_bot = -thick * 0.5 + rng.uniform(-0.08, 0.06) * STUD
        top_verts.append(sb.verts.new((bx, by, z_top)))
        bot_verts.append(sb.verts.new((bx * taper, by * taper, z_bot)))

    # Top face, bottom face, side faces
    sb.faces.new(top_verts)
    sb.faces.new(list(reversed(bot_verts)))
    for i in range(sides):
        j = (i + 1) % sides
        sb.faces.new([bot_verts[i], bot_verts[j], top_verts[j], top_verts[i]])

    # Bevel fractured stone edges for crisp catch-light facets
    bmesh.ops.recalc_face_normals(sb, faces=sb.faces)
    bmesh.ops.bevel(sb, geom=list(sb.edges), offset=0.045 * STUD, segments=1, affect='EDGES', clamp_overlap=True)
    merge_part_bm(bm, sb, tile=None)
    return finalize_object(name, bm, mat, col)


def export_fbx(obj, filepath):
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    orig_loc = obj.location.copy()
    obj.location = (0.0, 0.0, 0.0)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.export_scene.fbx(
        filepath=filepath,
        use_selection=True,
        global_scale=1.0,
        apply_unit_scale=True,
        apply_scale_options='FBX_SCALE_ALL',
        axis_forward='-Z',
        axis_up='Y',
        bake_space_transform=True,
        use_mesh_modifiers=True,
        mesh_smooth_type='FACE',
        add_leaf_bones=False,
        bake_anim=False,
    )
    obj.location = orig_loc


def main():
    reset_scene()
    col = bpy.data.collections.new("Paso2A_ArenaPack")
    bpy.context.scene.collection.children.link(col)
    trim_mat = make_trim_material()
    slab_mat = make_neutral_stone_material()

    builders = [
        ("arena_pillar_runic",   lambda: build_arena_pillar(trim_mat, col), (0.0, 0.0, 0.0)),
        ("arena_arch_gateway",   lambda: build_arena_arch(trim_mat, col),   (7.0, 0.0, 0.0)),
        ("arena_central_altar",  lambda: build_central_altar(trim_mat, col), (16.0, 0.0, 0.0)),
        ("arena_platform_rim",   lambda: build_platform_rim(trim_mat, col),  (26.0, 0.0, 0.0)),
        ("arcane_golem_body",    lambda: build_arcane_golem(trim_mat, col),  (0.0, 6.0, 0.0)),
        ("mana_crystal_faceted", lambda: build_mana_crystal(trim_mat, col),  (4.0, 6.0, 0.0)),
        ("ground_slab_a",        lambda: build_ground_slab("ground_slab_a", 101, slab_mat, col), (7.0, 6.0, 0.0)),
        ("ground_slab_b",        lambda: build_ground_slab("ground_slab_b", 202, slab_mat, col), (9.0, 6.0, 0.0)),
        ("ground_slab_c",        lambda: build_ground_slab("ground_slab_c", 303, slab_mat, col), (11.0, 6.0, 0.0)),
    ]

    report = {}
    total_tris = 0
    for name, fn, preview_loc in builders:
        obj, tris = fn()
        fbx_path = os.path.join(EXPORT_DIR, f"{name}.fbx")
        export_fbx(obj, fbx_path)
        obj.location = preview_loc
        total_tris += tris
        report[name] = {
            "tris": tris,
            "budget": BUDGETS[name],
            "fbx_bytes": os.path.getsize(fbx_path),
            "size_studs": [round(d / STUD, 2) for d in obj.dimensions],
        }

    blend_path = os.path.join(BLEND_DIR, "paso2a_arena_pack.blend")
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)

    metrics_path = os.path.join(EXPORT_DIR, "paso2a_metrics.json")
    with open(metrics_path, "w", encoding="utf-8") as f:
        json.dump({"total_tris": total_tris, "assets": report}, f, indent=2)

    print(f"OK Paso2A Blender Pack: {len(report)}/9 FBX exported, total_tris={total_tris}")
    for k, v in report.items():
        print(f"  - {k}: {v['tris']}/{v['budget']} tris | {v['size_studs']} studs | {v['fbx_bytes']} bytes")


if __name__ == "__main__":
    main()
