"""
Mageia Realms — M6 Fusion V1 Stylized Mesh VFX Pack Generator (Blender 3.6 LTS)
Generates 6 game-ready optimized FBX Mesh VFX (Ice/Mist x3 + Storm x3):
  assets_src/blender/vfx/fusion_vfx_pack.blend      (master scene, save_version=0)
  assets_src/exports/vfx/ice_shard_cluster.fbx      (<= 2,000 tris)
  assets_src/exports/vfx/ice_frost_ring.fbx         (<= 2,200 tris)
  assets_src/exports/vfx/mist_veil_ribbon.fbx       (<= 2,000 tris)
  assets_src/exports/vfx/storm_cyclone_funnel.fbx   (<= 2,500 tris)
  assets_src/exports/vfx/storm_thunder_ring.fbx     (<= 2,200 tris)
  assets_src/exports/vfx/storm_bolt_trident.fbx     (<= 2,000 tris)
Plus temporary 512x512 RGBA B&W + stylized color audit renders & metrics.json
consumed by assets_src/blender/scripts/generate_fusion_vfx_preview.py.
"""

import json
import math
import os
import bpy
import bmesh
from mathutils import Vector


def resolve_repo_root() -> str:
    if "__file__" in globals():
        return os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
    return r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"


REPO_ROOT = resolve_repo_root()
BLEND_DIR = os.path.join(REPO_ROOT, "assets_src", "blender", "vfx")
EXPORT_DIR = os.path.join(REPO_ROOT, "assets_src", "exports", "vfx")
TMP_DIR = os.path.join(BLEND_DIR, "_tmp_renders_fusions")
os.makedirs(BLEND_DIR, exist_ok=True)
os.makedirs(EXPORT_DIR, exist_ok=True)
os.makedirs(TMP_DIR, exist_ok=True)

STUD_TO_M = 0.28

BUDGETS = {
    "ice_shard_cluster": 2000,
    "ice_frost_ring": 2200,
    "mist_veil_ribbon": 2000,
    "storm_cyclone_funnel": 2500,
    "storm_thunder_ring": 2200,
    "storm_bolt_trident": 2000,
}


def srgb_to_lin(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def hex_rgba(h: str, a: float = 1.0):
    h = h.lstrip("#")
    return (
        srgb_to_lin(int(h[0:2], 16) / 255.0),
        srgb_to_lin(int(h[2:4], 16) / 255.0),
        srgb_to_lin(int(h[4:6], 16) / 255.0),
        a,
    )


def reset_scene():
    scene = bpy.context.scene
    bpy.context.preferences.filepaths.save_version = 0
    for store in (bpy.data.objects, bpy.data.collections, bpy.data.meshes, bpy.data.materials, bpy.data.cameras, bpy.data.lights):
        for item in list(store):
            store.remove(item, do_unlink=True)
    scene.render.engine = 'BLENDER_EEVEE'
    scene.eevee.taa_render_samples = 32
    scene.eevee.use_bloom = False
    scene.eevee.use_gtao = False
    scene.view_settings.view_transform = 'Standard'
    scene.view_settings.look = 'None'
    scene.view_settings.exposure = 0.0
    scene.view_settings.gamma = 1.0
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGBA'
    scene.render.image_settings.color_depth = '8'
    scene.render.resolution_x = 512
    scene.render.resolution_y = 512
    return scene


def build_stylized_vfx_material(name: str, hex_outer: str, hex_mid: str, hex_core: str):
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    emit = nt.nodes.new('ShaderNodeEmission')
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    lw = nt.nodes.new('ShaderNodeLayerWeight')
    tc = nt.nodes.new('ShaderNodeTexCoord')
    sep = nt.nodes.new('ShaderNodeSeparateXYZ')
    geom = nt.nodes.new('ShaderNodeNewGeometry')
    dot = nt.nodes.new('ShaderNodeVectorMath')
    map_n = nt.nodes.new('ShaderNodeMapRange')
    mix1 = nt.nodes.new('ShaderNodeMath')
    mix2 = nt.nodes.new('ShaderNodeMath')
    lw.inputs['Blend'].default_value = 0.45
    dot.operation = 'DOT_PRODUCT'
    dot.inputs[1].default_value = (-0.48, -0.36, 0.80)
    map_n.inputs['From Min'].default_value = -1.0
    map_n.inputs['From Max'].default_value = 1.0
    map_n.inputs['To Min'].default_value = 0.16
    map_n.inputs['To Max'].default_value = 1.0
    mix1.operation = 'MULTIPLY'
    mix2.operation = 'ADD'
    elems = ramp.color_ramp.elements
    elems[0].position, elems[0].color = 0.22, hex_rgba(hex_outer)
    elems[1].position, elems[1].color = 0.86, hex_rgba(hex_core)
    ramp.color_ramp.elements.new(0.55).color = hex_rgba(hex_mid)
    emit.inputs['Strength'].default_value = 1.0
    nt.links.new(tc.outputs['UV'], sep.inputs['Vector'])
    nt.links.new(geom.outputs['Normal'], dot.inputs[0])
    nt.links.new(dot.outputs['Value'], map_n.inputs['Value'])
    nt.links.new(map_n.outputs['Result'], mix1.inputs[0])
    nt.links.new(sep.outputs['Y'], mix1.inputs[1])
    nt.links.new(mix1.outputs['Value'], mix2.inputs[0])
    nt.links.new(lw.outputs['Facing'], mix2.inputs[1])
    nt.links.new(mix2.outputs['Value'], ramp.inputs['Fac'])
    nt.links.new(ramp.outputs['Color'], emit.inputs['Color'])
    nt.links.new(emit.outputs['Emission'], out.inputs['Surface'])
    return mat


def build_pure_white_material():
    mat = bpy.data.materials.new("Mat_VFX_BW_Silhouette")
    mat.use_nodes = True
    nt = mat.node_tree
    nt.nodes.clear()
    emit = nt.nodes.new('ShaderNodeEmission')
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    emit.inputs['Color'].default_value = (1.0, 1.0, 1.0, 1.0)
    emit.inputs['Strength'].default_value = 1.0
    nt.links.new(emit.outputs['Emission'], out.inputs['Surface'])
    return mat


def clamp01(val: float) -> float:
    return 0.0 if val < 0.0 else (1.0 if val > 1.0 else val)


def add_uv_quad(bm, uv_layer, verts, uvs):
    try:
        f = bm.faces.new(verts)
    except ValueError:
        return None
    for loop, uv in zip(f.loops, uvs):
        loop[uv_layer].uv = (clamp01(uv[0]), clamp01(uv[1]))
    return f


def add_uv_tri(bm, uv_layer, verts, uvs):
    try:
        f = bm.faces.new(verts)
    except ValueError:
        return None
    for loop, uv in zip(f.loops, uvs):
        loop[uv_layer].uv = (clamp01(uv[0]), clamp01(uv[1]))
    return f


def add_closed_ribbon(bm, uv_layer, spine_pts, half_widths, side_dirs, thicknesses, v_range=(0.0, 1.0)):
    n = len(spine_pts)
    v0, v1 = v_range
    rings = []
    for i in range(n):
        p = Vector(spine_pts[i])
        sd = Vector(side_dirs[i])
        sd = Vector((1.0, 0.0, 0.0)) if sd.length < 1e-5 else sd.normalized()
        tang = Vector(spine_pts[i + 1]) - p if i < n - 1 else p - Vector(spine_pts[i - 1])
        tang = Vector((0.0, 1.0, 0.0)) if tang.length < 1e-5 else tang.normalized()
        nrm = tang.cross(sd)
        nrm = Vector((0.0, 0.0, 1.0)) if nrm.length < 1e-5 else nrm.normalized()
        hw, ht = max(0.003, half_widths[i]), max(0.003, thicknesses[i])
        rings.append([
            bm.verts.new(p + sd * hw),
            bm.verts.new(p + nrm * ht),
            bm.verts.new(p - sd * hw),
            bm.verts.new(p - nrm * ht),
        ])
    for i in range(n - 1):
        va = v0 + (v1 - v0) * (i / float(n - 1))
        vb = v0 + (v1 - v0) * ((i + 1) / float(n - 1))
        r0, r1 = rings[i], rings[i + 1]
        for k in range(4):
            kn = (k + 1) % 4
            add_uv_quad(bm, uv_layer, [r0[k], r0[kn], r1[kn], r1[k]], [(k / 4.0, va), ((k + 1) / 4.0, va), ((k + 1) / 4.0, vb), (k / 4.0, vb)])
    add_uv_quad(bm, uv_layer, list(reversed(rings[0])), [(0, 0), (1, 0), (1, 1), (0, 1)])
    add_uv_quad(bm, uv_layer, rings[-1], [(0, 0), (1, 0), (1, 1), (0, 1)])


def add_faceted_tube(bm, uv_layer, pts, radii, sides=4):
    n = len(pts)
    rings = []
    for i in range(n):
        p = Vector(pts[i])
        if i == 0:
            tang = (Vector(pts[1]) - p).normalized()
        elif i == n - 1:
            tang = (p - Vector(pts[i - 1])).normalized()
        else:
            t_sum = (p - Vector(pts[i - 1])).normalized() + (Vector(pts[i + 1]) - p).normalized()
            tang = (Vector(pts[i + 1]) - p).normalized() if t_sum.length < 1e-4 else t_sum.normalized()
        up = Vector((0.0, 0.0, 1.0)) if abs(tang.z) < 0.88 else Vector((1.0, 0.0, 0.0))
        u_ax = tang.cross(up).normalized()
        v_ax = u_ax.cross(tang).normalized()
        r = max(0.002, radii[i])
        rings.append([
            bm.verts.new(p + (u_ax * math.cos(2.0 * math.pi * s / sides + math.pi * 0.25) + v_ax * math.sin(2.0 * math.pi * s / sides + math.pi * 0.25)) * r)
            for s in range(sides)
        ])
    for i in range(n - 1):
        va, vb = i / float(n - 1), (i + 1) / float(n - 1)
        for s in range(sides):
            sn = (s + 1) % sides
            add_uv_quad(bm, uv_layer, [rings[i][s], rings[i][sn], rings[i + 1][sn], rings[i + 1][s]], [(s / sides, va), ((s + 1) / sides, va), ((s + 1) / sides, vb), (s / sides, vb)])
    c0, c1 = bm.verts.new(Vector(pts[0])), bm.verts.new(Vector(pts[-1]))
    for s in range(sides):
        sn = (s + 1) % sides
        add_uv_tri(bm, uv_layer, [rings[0][sn], rings[0][s], c0], [(0, 0), (1, 0), (0.5, 0)])
        add_uv_tri(bm, uv_layer, [rings[-1][s], rings[-1][sn], c1], [(0, 1), (1, 1), (0.5, 1)])


def add_crystal_prism(bm, uv_layer, base, direction, length: float, radius: float, sides: int = 6):
    b = Vector(base)
    d = Vector(direction).normalized()
    up = Vector((0.0, 0.0, 1.0)) if abs(d.z) < 0.88 else Vector((1.0, 0.0, 0.0))
    u_ax = d.cross(up).normalized()
    v_ax = d.cross(u_ax).normalized()
    levels = [(0.0, 0.62, 0.05), (0.28, 1.00, 0.35), (0.72, 0.84, 0.72)]
    rings = []
    for t_pos, r_fac, _ in levels:
        center = b + d * (t_pos * length)
        rings.append([
            bm.verts.new(center + (u_ax * math.cos(2.0 * math.pi * s / sides) + v_ax * math.sin(2.0 * math.pi * s / sides)) * (radius * r_fac))
            for s in range(sides)
        ])
    v_bot = bm.verts.new(b - d * (0.08 * length))
    v_tip = bm.verts.new(b + d * length)
    for li in range(len(levels) - 1):
        va, vb = levels[li][2], levels[li + 1][2]
        for s in range(sides):
            sn = (s + 1) % sides
            add_uv_quad(bm, uv_layer, [rings[li][s], rings[li][sn], rings[li + 1][sn], rings[li + 1][s]], [(s / sides, va), ((s + 1) / sides, va), ((s + 1) / sides, vb), (s / sides, vb)])
    for s in range(sides):
        sn = (s + 1) % sides
        add_uv_tri(bm, uv_layer, [rings[0][sn], rings[0][s], v_bot], [(0, 0), (1, 0), (0.5, 0)])
        add_uv_tri(bm, uv_layer, [rings[-1][s], rings[-1][sn], v_tip], [(0, 0.8), (1, 0.8), (0.5, 1)])


def add_ring_loop(bm, uv_layer, center_pts, profile_rz):
    n, m = len(center_pts), len(profile_rz)
    rings = []
    for i in range(n):
        p = Vector(center_pts[i])
        rad = Vector((p.x, p.y, 0.0))
        rad = Vector((1.0, 0.0, 0.0)) if rad.length < 1e-5 else rad.normalized()
        rings.append([bm.verts.new(p + rad * dr + Vector((0.0, 0.0, dz))) for (dr, dz) in profile_rz])
    for i in range(n):
        inext = (i + 1) % n
        ua, ub = i / float(n), (i + 1) / float(n)
        for s in range(m):
            sn = (s + 1) % m
            add_uv_quad(bm, uv_layer, [rings[i][s], rings[inext][s], rings[inext][sn], rings[i][sn]], [(ua, s / m), (ub, s / m), (ub, (s + 1) / m), (ua, (s + 1) / m)])


def finalize_mesh(name: str, bm: bmesh.types.BMesh, mat, smooth: bool = False):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    for poly in mesh.polygons:
        poly.use_smooth = smooth
    obj = bpy.data.objects.new(name, mesh)
    obj.location, obj.rotation_euler, obj.scale = (0.0, 0.0, 0.0), (0.0, 0.0, 0.0), (1.0, 1.0, 1.0)
    obj.data.materials.append(mat)
    bpy.context.scene.collection.objects.link(obj)
    return obj


# ---------------------------------------------------------------------------
# 1. ICE SHARD CLUSTER (<= 2,000 tris) — asymmetric hexagonal crystal burst
# ---------------------------------------------------------------------------
def build_ice_shard_cluster(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    add_crystal_prism(bm, uv, (0.0, 0.0, 0.04), (0.04, -0.02, 1.0), 2.28, 0.25, sides=6)
    for k in range(3):
        a = math.radians(k * 120.0 + 18.0)
        ca, sa = math.cos(a), math.sin(a)
        add_crystal_prism(bm, uv, (ca * 0.24, sa * 0.24, 0.02), (ca * 0.44, sa * 0.44, 0.90), 1.62 + 0.14 * (k % 2), 0.19, sides=6)
    for k in range(3):
        a = math.radians(k * 120.0 + 78.0)
        ca, sa = math.cos(a), math.sin(a)
        add_crystal_prism(bm, uv, (ca * 0.42, sa * 0.42, 0.02), (ca * 0.68, sa * 0.68, 0.72), 1.12, 0.15, sides=6)
    # 4 Floating detached ice shards orbiting the crown
    for k in range(4):
        a = math.radians(k * 90.0 + 40.0)
        ca, sa = math.cos(a), math.sin(a)
        add_crystal_prism(bm, uv, (ca * 0.92, sa * 0.92, 1.18 + 0.18 * (k % 2)), (-sa * 0.25, ca * 0.25, 0.95), 0.56, 0.085, sides=4)
    return finalize_mesh("ice_shard_cluster", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# 2. ICE FROST RING (<= 2,200 tris) — wide hollow snowflake crystal ring
# ---------------------------------------------------------------------------
def build_ice_frost_ring(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    cpts = [(math.cos(2.0 * math.pi * i / 12.0) * 0.86, math.sin(2.0 * math.pi * i / 12.0) * 0.86, 0.06) for i in range(12)]
    add_ring_loop(bm, uv, cpts, [(-0.09, 0.0), (0.0, 0.065), (0.11, 0.0), (0.0, -0.05)])
    # 6 Dendritic snowflake arms with angular crystal barbs
    for k in range(6):
        a = math.radians(k * 60.0)
        ca, sa = math.cos(a), math.sin(a)
        add_crystal_prism(bm, uv, (ca * 0.88, sa * 0.88, 0.06), (ca, sa, 0.08), 0.82, 0.085, sides=4)
        for side in (-1.0, 1.0):
            ba = a + side * math.radians(48.0)
            bx, by = math.cos(ba), math.sin(ba)
            add_crystal_prism(bm, uv, (ca * 1.24, sa * 1.24, 0.08), (bx, by, 0.12), 0.36, 0.052, sides=4)
    # 6 Short inner-offset diamond frost teeth
    for k in range(6):
        a = math.radians(k * 60.0 + 30.0)
        ca, sa = math.cos(a), math.sin(a)
        add_crystal_prism(bm, uv, (ca * 0.86, sa * 0.86, 0.10), (ca, sa, 0.24), 0.42, 0.072, sides=4)
    return finalize_mesh("ice_frost_ring", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# 3. MIST VEIL RIBBON (<= 2,000 tris) — layered flowing translucent mist bands
# ---------------------------------------------------------------------------
def build_mist_veil_ribbon(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    layers = [
        (0.0, 1.12, 0.26, 260.0, 0.14),
        (2.1, 0.96, 0.92, 240.0, 0.16),
        (4.2, 0.84, 1.56, 220.0, 0.12),
    ]
    for (phase, rad_base, z_base, sweep_deg, width_max) in layers:
        pts, hws, sds, ths = [], [], [], []
        steps = 22
        for s in range(steps):
            t = s / float(steps - 1)
            ang = phase + math.radians(t * sweep_deg)
            rad = rad_base + 0.22 * math.sin(t * math.pi * 2.0)
            z = z_base + 0.24 * math.sin(t * math.pi * 1.5)
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append(width_max * math.sin(math.pi * (0.08 + 0.84 * t)) + 0.015)
            sds.append((math.cos(ang) * 0.28, math.sin(ang) * 0.28, 0.96))
            ths.append(0.022 * (0.5 + 0.5 * math.sin(math.pi * t)))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.0, 1.0))
    # 3 Detached sweeping upper mist wisps
    for k in range(3):
        phase = k * (2.0 * math.pi / 3.0) + 0.8
        pts, hws, sds, ths = [], [], [], []
        for s in range(10):
            t = s / 9.0
            ang = phase + math.radians(t * 78.0)
            rad = 1.24 + 0.28 * t
            z = 0.62 + 0.42 * k + 0.28 * math.sin(t * math.pi)
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append(0.068 * math.sin(math.pi * (0.10 + 0.82 * t)) + 0.010)
            sds.append((math.cos(ang) * 0.20, math.sin(ang) * 0.20, 0.98))
            ths.append(0.015 * (1.0 - 0.45 * t))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.2, 1.0))
    return finalize_mesh("mist_veil_ribbon", bm, mat, smooth=True)


# ---------------------------------------------------------------------------
# 4. STORM CYCLONE FUNNEL (<= 2,500 tris) — open wind coils + lightning arcs
# ---------------------------------------------------------------------------
def build_storm_cyclone_funnel(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    # 2 Open cyclonic ribbons (wide negative space, zero solid cone)
    for idx in range(2):
        phase = idx * math.pi
        pts, hws, sds, ths = [], [], [], []
        steps = 28
        for s in range(steps):
            t = s / float(steps - 1)
            ang = phase + t * math.radians(520.0)
            rad = 0.30 + 0.92 * (t ** 1.12)
            z = 0.08 + 2.38 * t
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append(0.055 + 0.065 * math.sin(math.pi * (0.10 + 0.84 * t)))
            sds.append((math.cos(ang) * 0.25, math.sin(ang) * 0.25, 0.96))
            ths.append(0.022 * (0.55 + 0.45 * math.sin(math.pi * t)))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.0, 1.0))
    # 3 Zigzag lightning arcs leaping vertically across the open funnel
    for k in range(3):
        ba = math.radians(k * 120.0 + 25.0)
        bpts = []
        for s in range(6):
            t = s / 5.0
            ang = ba + (0.20 if s % 2 == 0 else -0.22) * (1.0 - t * 0.4)
            rad = 0.48 + 0.78 * t
            bpts.append((math.cos(ang) * rad, math.sin(ang) * rad, 0.24 + 1.88 * t))
        add_faceted_tube(bm, uv, bpts, [0.024, 0.042, 0.048, 0.044, 0.036, 0.016], sides=4)
    # 3 Fragmented storm-crown arcs ringing the upper rim
    for k in range(3):
        ba = math.radians(k * 120.0)
        pts, hws, sds, ths = [], [], [], []
        for s in range(8):
            t = s / 7.0
            ang = ba + math.radians(t * 78.0)
            rad = 1.28 + 0.14 * math.sin(t * math.pi)
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, 2.28 + 0.14 * math.sin(t * math.pi)))
            hws.append(0.062 * math.sin(math.pi * (0.1 + 0.84 * t)) + 0.012)
            sds.append((math.cos(ang) * 0.75, math.sin(ang) * 0.75, 0.65))
            ths.append(0.020 * (1.0 - 0.35 * t))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.2, 1.0))
    return finalize_mesh("storm_cyclone_funnel", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# 5. STORM THUNDER RING (<= 2,200 tris) — hollow ring + wind wakes + zigzags
# ---------------------------------------------------------------------------
def build_storm_thunder_ring(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    outer_pts = [(math.cos(2.0 * math.pi * i / 20.0) * 1.04, math.sin(2.0 * math.pi * i / 20.0) * 1.04, 0.08) for i in range(20)]
    add_ring_loop(bm, uv, outer_pts, [(-0.08, 0.0), (0.0, 0.045), (0.10, 0.0), (0.0, -0.036)])
    inner_pts = [(math.cos(2.0 * math.pi * i / 12.0) * 0.74, math.sin(2.0 * math.pi * i / 12.0) * 0.74, 0.24) for i in range(12)]
    add_ring_loop(bm, uv, inner_pts, [(-0.042, 0.0), (0.0, 0.032), (0.05, 0.0), (0.0, -0.026)])
    # 4 Tangential gale wakes (0, 90, 180, 270)
    for k in range(4):
        ba = math.radians(k * 90.0)
        pts, hws, sds, ths = [], [], [], []
        for s in range(9):
            t = s / 8.0
            ang = ba + t * math.radians(64.0)
            rad = 1.06 + 0.56 * (t ** 0.84)
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, 0.08 + 0.16 * math.sin(t * math.pi * 0.8)))
            hws.append(0.105 * ((1.0 - t) ** 0.72) + 0.010)
            sds.append((math.cos(ang) * 0.90, math.sin(ang) * 0.90, 0.44))
            ths.append(0.022 * (1.0 - 0.6 * t))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.1, 1.0))
    # 4 Alternating radial zigzag lightning lances (45, 135, 225, 315)
    for k in range(4):
        ang = math.radians(k * 90.0 + 45.0)
        ca, sa = math.cos(ang), math.sin(ang)
        px, py = -sa, ca
        lpts = [
            (ca * 0.76, sa * 0.76, 0.24),
            (ca * 1.06 + px * 0.15, sa * 1.06 + py * 0.15, 0.12),
            (ca * 1.36 - px * 0.16, sa * 1.36 - py * 0.16, 0.20),
            (ca * 1.72, sa * 1.72, 0.08),
        ]
        add_faceted_tube(bm, uv, lpts, [0.052, 0.048, 0.036, 0.010], sides=4)
    return finalize_mesh("storm_thunder_ring", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# 6. STORM BOLT TRIDENT (<= 2,000 tris) — 3-prong electric trident + swirl
# ---------------------------------------------------------------------------
def build_storm_bolt_trident(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()
    # Central zigzag shaft along Y in [-1.20, +1.36]
    center_pts = [(0.0, -1.20, 0.0), (0.10, -0.68, 0.04), (-0.08, -0.16, -0.04), (0.12, 0.36, 0.06), (-0.06, 0.86, -0.02), (0.0, 1.38, 0.0)]
    add_faceted_tube(bm, uv, center_pts, [0.026, 0.058, 0.068, 0.072, 0.048, 0.012], sides=4)
    # 2 Sweeping barbed outer prongs branching cleanly from collar (Y = 0.06)
    for side in (-1.0, 1.0):
        prong = [
            (0.0, 0.02, 0.0),
            (side * 0.42, 0.16, 0.06),
            (side * 0.64, 0.56, -0.04),
            (side * 0.50, 0.96, 0.05),
            (side * 0.62, 1.24, 0.0),
        ]
        add_faceted_tube(bm, uv, prong, [0.052, 0.050, 0.044, 0.030, 0.010], sides=4)
    # Hydro-wind spiral ribbon coiling around the lower shaft
    pts, hws, sds, ths = [], [], [], []
    for s in range(18):
        t = s / 17.0
        ang = t * math.radians(420.0)
        rad = 0.24 + 0.14 * t
        y = -1.04 + 1.08 * t
        pts.append((math.cos(ang) * rad, y, math.sin(ang) * rad))
        hws.append(0.052 * math.sin(math.pi * (0.1 + 0.82 * t)) + 0.010)
        sds.append((math.cos(ang) * 0.25, 0.95, math.sin(ang) * 0.25))
        ths.append(0.016 * (1.0 - 0.35 * t))
    add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.0, 0.9))
    # 2 Floating spark shards flanking the outer prongs
    for side in (-1.0, 1.0):
        add_faceted_tube(bm, uv, [(side * 0.82, 0.34, 0.14), (side * 0.92, 0.60, 0.18), (side * 0.84, 0.84, 0.10)], [0.008, 0.028, 0.008], sides=4)
    return finalize_mesh("storm_bolt_trident", bm, mat, smooth=False)


def audit_mesh(obj, budget: int):
    mesh = obj.data
    mesh.calc_loop_triangles()
    tris, verts, faces = len(mesh.loop_triangles), len(mesh.vertices), len(mesh.polygons)
    ngons = sum(1 for p in mesh.polygons if len(p.vertices) > 4)
    assert ngons == 0, f"{obj.name}: found {ngons} ngons!"
    assert tris <= budget, f"{obj.name}: tris={tris} exceeds budget={budget}"
    assert len(mesh.uv_layers) > 0, f"{obj.name}: missing UV layer!"
    uv_data = mesh.uv_layers.active.data
    us, vs = [d.uv[0] for d in uv_data], [d.uv[1] for d in uv_data]
    u_min, u_max, v_min, v_max = min(us), max(us), min(vs), max(vs)
    assert u_min >= -1e-4 and u_max <= 1.0001 and v_min >= -1e-4 and v_max <= 1.0001
    assert tuple(round(x, 5) for x in obj.location) == (0.0, 0.0, 0.0)
    assert tuple(round(x, 5) for x in obj.scale) == (1.0, 1.0, 1.0)
    xs, ys, zs = [v.co.x for v in mesh.vertices], [v.co.y for v in mesh.vertices], [v.co.z for v in mesh.vertices]
    size_m = (max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs))
    return {
        "name": obj.name,
        "fbx": f"{obj.name}.fbx",
        "tris": tris,
        "budget": budget,
        "verts": verts,
        "faces": faces,
        "ngons": ngons,
        "uv_u": [round(u_min, 3), round(u_max, 3)],
        "uv_v": [round(v_min, 3), round(v_max, 3)],
        "bbox_m": [round(d, 3) for d in size_m],
        "bbox_studs": [round(d / STUD_TO_M, 2) for d in size_m],
    }


def export_fbx_selected(obj, filepath: str):
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.fbx(
        filepath=filepath,
        use_selection=True,
        apply_scale_options='FBX_SCALE_ALL',
        axis_forward='-Z',
        axis_up='Y',
        mesh_smooth_type='FACE',
        bake_space_transform=True,
        use_mesh_modifiers=True,
        add_leaf_bones=False,
    )


def render_mesh_pair(scene, obj, cam_obj, bw_mat, color_mat, view_dir, scale_pad: float = 1.22):
    for o in scene.objects:
        if o.type == 'MESH':
            o.hide_render = (o != obj)
    xs, ys, zs = [v.co.x for v in obj.data.vertices], [v.co.y for v in obj.data.vertices], [v.co.z for v in obj.data.vertices]
    center = Vector(((max(xs) + min(xs)) * 0.5, (max(ys) + min(ys)) * 0.5, (max(zs) + min(zs)) * 0.5))
    ext = Vector((max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs)))
    cam_obj.location = center + Vector(view_dir).normalized() * 8.0
    quat = (center - cam_obj.location).to_track_quat('-Z', 'Y')
    cam_obj.rotation_euler = quat.to_euler()
    inv_rot = quat.inverted()
    max_x, max_y = 0.0, 0.0
    for sx in (-0.5, 0.5):
        for sy in (-0.5, 0.5):
            for sz in (-0.5, 0.5):
                lc = inv_rot @ Vector((sx * ext.x, sy * ext.y, sz * ext.z))
                max_x, max_y = max(max_x, abs(lc.x)), max(max_y, abs(lc.y))
    cam_obj.data.type, cam_obj.data.ortho_scale = 'ORTHO', max(max_x, max_y) * 2.0 * scale_pad
    obj.data.materials[0] = color_mat
    scene.render.filepath = os.path.join(TMP_DIR, f"{obj.name}_color.png")
    bpy.ops.render.render(write_still=True)
    obj.data.materials[0] = bw_mat
    scene.render.filepath = os.path.join(TMP_DIR, f"{obj.name}_bw.png")
    bpy.ops.render.render(write_still=True)
    obj.data.materials[0] = color_mat


def main():
    scene = reset_scene()
    mat_ice = build_stylized_vfx_material("Mat_VFX_Ice", "#1976D2", "#64E8FF", "#F0FFFF")
    mat_mist = build_stylized_vfx_material("Mat_VFX_Mist", "#377D98", "#9FE6F5", "#EEF9FF")
    mat_storm = build_stylized_vfx_material("Mat_VFX_Storm", "#3949AB", "#00E5FF", "#FFFFFF")
    mat_bw = build_pure_white_material()

    builders = [
        ("ice_shard_cluster", build_ice_shard_cluster, mat_ice, (-0.66, -0.70, 0.34)),
        ("ice_frost_ring", build_ice_frost_ring, mat_ice, (-0.22, -0.58, 0.88)),
        ("mist_veil_ribbon", build_mist_veil_ribbon, mat_mist, (-0.68, -0.72, 0.28)),
        ("storm_cyclone_funnel", build_storm_cyclone_funnel, mat_storm, (-0.68, -0.74, 0.26)),
        ("storm_thunder_ring", build_storm_thunder_ring, mat_storm, (-0.24, -0.58, 0.86)),
        ("storm_bolt_trident", build_storm_bolt_trident, mat_storm, (-0.18, -0.26, 0.94)),
    ]

    cam_data = bpy.data.cameras.new("VFX_AuditCam")
    cam_data.type, cam_data.clip_start, cam_data.clip_end = 'ORTHO', 0.1, 50.0
    cam_obj = bpy.data.objects.new("VFX_AuditCam", cam_data)
    scene.collection.objects.link(cam_obj)
    scene.camera = cam_obj

    objs, metrics, total_tris = [], [], 0
    for name, fn, mat, view_dir in builders:
        obj = fn(mat)
        info = audit_mesh(obj, BUDGETS[name])
        fbx_path = os.path.join(EXPORT_DIR, f"{name}.fbx")
        export_fbx_selected(obj, fbx_path)
        info["fbx_bytes"] = os.path.getsize(fbx_path)
        total_tris += info["tris"]
        objs.append((obj, mat, view_dir))
        metrics.append(info)
        print(f"[OK] {name:24s} tris={info['tris']:4d}/{info['budget']:4d}  verts={info['verts']:4d}  ngons={info['ngons']}  fbx={info['fbx_bytes']}B")

    assert total_tris <= 12000, f"Total pack tris {total_tris} > 12000!"
    print(f"=== TOTAL FUSION PACK TRIS: {total_tris} / 12000 ===")

    for obj, mat, view_dir in objs:
        render_mesh_pair(scene, obj, cam_obj, mat_bw, mat, view_dir)

    for idx, (obj, _, _) in enumerate(objs):
        obj.hide_render = False
        obj.location = (((idx % 3) - 1) * 4.2, 0.0, (0.5 - (idx // 3)) * 3.8)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(BLEND_DIR, "fusion_vfx_pack.blend"))
    with open(os.path.join(TMP_DIR, "metrics.json"), "w", encoding="utf-8") as f:
        json.dump({"total_tris": total_tris, "pack_budget": 12000, "meshes": metrics}, f, indent=2)
    print("=== FUSION V1 VFX PACK COMPLETE ===")


if __name__ == "__main__":
    main()
