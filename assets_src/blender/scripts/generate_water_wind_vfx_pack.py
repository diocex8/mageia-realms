"""
Mageia Realms — Water & Wind Stylized Mesh VFX Pack Generator (Blender 3.6 LTS)
Generates 6 game-ready optimized FBX Mesh VFX (Water x3 + Wind x3):
  assets_src/blender/vfx/water_wind_vfx_pack.blend  (master scene, save_version=0)
  assets_src/exports/vfx/water_wave_crescent.fbx    (<= 1,800 tris)
  assets_src/exports/vfx/water_vortex_ring.fbx      (<= 2,000 tris)
  assets_src/exports/vfx/water_geyser_column.fbx    (<= 2,400 tris)
  assets_src/exports/vfx/wind_slash_arc.fbx         (<= 1,400 tris)
  assets_src/exports/vfx/wind_tornado_ribbon.fbx    (<= 2,400 tris)
  assets_src/exports/vfx/wind_gust_ring.fbx         (<= 2,000 tris)
Plus temporary 512x512 RGBA B&W + stylized color audit renders & metrics.json
consumed by assets_src/blender/scripts/generate_water_wind_vfx_preview.py.

Rules:
  - Scale: 1 Roblox Stud = 0.28 m.
  - Pivot (0,0,0), rotation (0,0,0), scale (1,1,1) applied.
  - 0 ngons, outward normals, clean UVs in [0, 1] x [0, 1] for emissive scrolling.
  - Blender 3.6 LTS & locale-safe node creation (nodes.clear() + bl_idname).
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
TMP_DIR = os.path.join(BLEND_DIR, "_tmp_renders_ww")
os.makedirs(BLEND_DIR, exist_ok=True)
os.makedirs(EXPORT_DIR, exist_ok=True)
os.makedirs(TMP_DIR, exist_ok=True)

STUD_TO_M = 0.28

BUDGETS = {
    "water_wave_crescent": 1800,
    "water_vortex_ring": 2000,
    "water_geyser_column": 2400,
    "wind_slash_arc": 1400,
    "wind_tornado_ribbon": 2400,
    "wind_gust_ring": 2000,
}


# ---------------------------------------------------------------------------
# Color & scene helpers (Blender 3.6 LTS + locale-safe)
# ---------------------------------------------------------------------------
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
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for col in list(bpy.data.collections):
        bpy.data.collections.remove(col, do_unlink=True)
    for mesh in list(bpy.data.meshes):
        bpy.data.meshes.remove(mesh, do_unlink=True)
    for mat in list(bpy.data.materials):
        bpy.data.materials.remove(mat, do_unlink=True)
    for cam in list(bpy.data.cameras):
        bpy.data.cameras.remove(cam, do_unlink=True)
    for light in list(bpy.data.lights):
        bpy.data.lights.remove(light, do_unlink=True)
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
    """Crisp 3-band stylized emission shader for Water/Wind preview renders."""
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
    elems[0].position = 0.22
    elems[0].color = hex_rgba(hex_outer)
    elems[1].position = 0.86
    elems[1].color = hex_rgba(hex_core)
    e_mid = ramp.color_ramp.elements.new(0.55)
    e_mid.color = hex_rgba(hex_mid)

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


# ---------------------------------------------------------------------------
# BMesh UV-safe geometry builders (100% quads/tris, ZERO ngons, UVs in [0,1])
# ---------------------------------------------------------------------------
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
    """Build a closed 4-sided tapered ribbon (diamond cross-section) with [0..1] UVs and 0 ngons."""
    n = len(spine_pts)
    v0, v1 = v_range
    rings = []
    for i in range(n):
        p = Vector(spine_pts[i])
        sd = Vector(side_dirs[i])
        sd = Vector((1.0, 0.0, 0.0)) if sd.length < 1e-5 else sd.normalized()
        if i < n - 1:
            tang = Vector(spine_pts[i + 1]) - p
        else:
            tang = p - Vector(spine_pts[i - 1])
        tang = Vector((0.0, 1.0, 0.0)) if tang.length < 1e-5 else tang.normalized()
        nrm = tang.cross(sd)
        nrm = Vector((0.0, 0.0, 1.0)) if nrm.length < 1e-5 else nrm.normalized()
        hw = max(0.003, half_widths[i])
        ht = max(0.003, thicknesses[i])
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
            ua = k / 4.0
            ub = (k + 1) / 4.0
            add_uv_quad(
                bm, uv_layer,
                [r0[k], r0[kn], r1[kn], r1[k]],
                [(ua, va), (ub, va), (ub, vb), (ua, vb)],
            )
    add_uv_quad(bm, uv_layer, list(reversed(rings[0])), [(0, 0), (1, 0), (1, 1), (0, 1)])
    add_uv_quad(bm, uv_layer, rings[-1], [(0, 0), (1, 0), (1, 1), (0, 1)])


def add_droplet(bm, uv_layer, center, direction, length: float, radius: float, segs: int = 6):
    """Stylized water teardrop aligned along direction (0 ngons, quad/tri clean)."""
    c = Vector(center)
    d = Vector(direction)
    d = Vector((0.0, 0.0, 1.0)) if d.length < 1e-5 else d.normalized()
    up = Vector((0.0, 0.0, 1.0)) if abs(d.z) < 0.85 else Vector((1.0, 0.0, 0.0))
    u_ax = d.cross(up).normalized()
    v_ax = d.cross(u_ax).normalized()

    # Rounded front belly -> tapered rear tail
    profile = [(-0.42, 0.55), (-0.18, 1.00), (0.16, 0.72), (0.50, 0.28)]
    rings = []
    for t_pos, r_fac in profile:
        ring = []
        base = c + d * (t_pos * length)
        for s in range(segs):
            ang = (2.0 * math.pi * s) / segs
            offset = (u_ax * math.cos(ang) + v_ax * math.sin(ang)) * (radius * r_fac)
            ring.append(bm.verts.new(base + offset))
        rings.append(ring)

    v_front = bm.verts.new(c - d * (0.55 * length))
    v_tail = bm.verts.new(c + d * (0.90 * length))

    for ri in range(len(rings) - 1):
        va = 0.15 + 0.65 * (ri / float(len(rings) - 1))
        vb = 0.15 + 0.65 * ((ri + 1) / float(len(rings) - 1))
        for s in range(segs):
            sn = (s + 1) % segs
            ua = s / float(segs)
            ub = (s + 1) / float(segs)
            add_uv_quad(
                bm, uv_layer,
                [rings[ri][s], rings[ri][sn], rings[ri + 1][sn], rings[ri + 1][s]],
                [(ua, va), (ub, va), (ub, vb), (ua, vb)],
            )
    for s in range(segs):
        sn = (s + 1) % segs
        add_uv_tri(bm, uv_layer, [rings[0][sn], rings[0][s], v_front], [(0.0, 0.1), (1.0, 0.1), (0.5, 0.0)])
        add_uv_tri(bm, uv_layer, [rings[-1][s], rings[-1][sn], v_tail], [(0.0, 0.85), (1.0, 0.85), (0.5, 1.0)])


def add_profile_ring_loop(bm, uv_layer, center_pts, profile_rz, closed_loop: bool = True):
    """Sweep a 2D (radial_offset, z_offset) profile along a horizontal ring path."""
    n = len(center_pts)
    m = len(profile_rz)
    rings = []
    for i in range(n):
        p = Vector(center_pts[i])
        rad = Vector((p.x, p.y, 0.0))
        rad = Vector((1.0, 0.0, 0.0)) if rad.length < 1e-5 else rad.normalized()
        up = Vector((0.0, 0.0, 1.0))
        ring = [bm.verts.new(p + rad * dr + up * dz) for (dr, dz) in profile_rz]
        rings.append(ring)

    limit = n if closed_loop else n - 1
    for i in range(limit):
        inext = (i + 1) % n
        ua = i / float(n)
        ub = (i + 1) / float(n)
        for s in range(m):
            sn = (s + 1) % m
            va = s / float(m)
            vb = (s + 1) / float(m)
            add_uv_quad(
                bm, uv_layer,
                [rings[i][s], rings[inext][s], rings[inext][sn], rings[i][sn]],
                [(ua, va), (ub, va), (ub, vb), (ua, vb)],
            )
    return rings


def finalize_mesh(name: str, bm: bmesh.types.BMesh, mat, smooth: bool = True):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    for poly in mesh.polygons:
        poly.use_smooth = smooth
    obj = bpy.data.objects.new(name, mesh)
    obj.location = (0.0, 0.0, 0.0)
    obj.rotation_euler = (0.0, 0.0, 0.0)
    obj.scale = (1.0, 1.0, 1.0)
    obj.data.materials.append(mat)
    bpy.context.scene.collection.objects.link(obj)
    return obj


# ---------------------------------------------------------------------------
# 1. WATER WAVE CRESCENT (<= 1,800 tris) — curling hollow wave + foam & drops
# ---------------------------------------------------------------------------
def build_water_wave_crescent(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # Iconic crashing Hokusai barrel wave cross-section (fwd +Y, up +Z):
    # sleek surging base -> tall curved crest -> plunging hooked lip with deep hollow C-throat
    wave_profile = [
        (-0.58, 0.00),  # rear surging tail
        (-0.48, 0.34),  # smooth concave rear wall
        (-0.24, 0.82),  # mid rise
        (0.18, 1.24),   # towering crest back
        (0.68, 1.34),   # arched wave peak
        (1.08, 1.02),   # plunging outer face
        (1.12, 0.54),   # sharp curling beak tip
        (0.92, 0.42),   # undercut beak underside
        (0.84, 0.72),   # inner curl hook
        (0.54, 0.96),   # high vaulted barrel ceiling
        (0.08, 0.76),   # deep open C-cavity back
        (-0.08, 0.34),  # inner lower trough
        (-0.08, 0.02),  # inner foot
    ]
    n_arc = 15
    n_prof = len(wave_profile)
    half_width = 1.22
    rings = []

    for ai in range(n_arc):
        u = ai / float(n_arc - 1)  # 0..1 left to right
        s = u * 2.0 - 1.0          # -1..1
        # Gentle forward-swept crescent (shallow enough that C-barrel stays crystal clear in side view!)
        cx = s * half_width
        cy = -0.26 * (s * s)
        height_scale = 0.72 + 0.28 * (1.0 - s * s)
        curl_scale = 0.80 + 0.20 * (1.0 - s * s)
        # Subtle undulating crest scallop
        crest_ripple = 0.045 * math.sin(s * math.pi * 2.0)

        ring = []
        for (py, pz) in wave_profile:
            y = cy + py * curl_scale
            z = max(0.0, pz * height_scale + (crest_ripple if pz > 0.85 else 0.0))
            ring.append(bm.verts.new((cx, y, z)))
        rings.append(ring)

    for ai in range(n_arc - 1):
        ua = ai / float(n_arc - 1)
        ub = (ai + 1) / float(n_arc - 1)
        for pi in range(n_prof):
            pn = (pi + 1) % n_prof
            va = pi / float(n_prof)
            vb = (pi + 1) / float(n_prof)
            add_uv_quad(
                bm, uv,
                [rings[ai][pi], rings[ai + 1][pi], rings[ai + 1][pn], rings[ai][pn]],
                [(ua, va), (ub, va), (ub, vb), (ua, vb)],
            )

    # Cap both crescent tips cleanly with tris (0 ngons)
    c_left = bm.verts.new(sum((v.co for v in rings[0]), Vector()) / n_prof)
    c_right = bm.verts.new(sum((v.co for v in rings[-1]), Vector()) / n_prof)
    for pi in range(n_prof):
        pn = (pi + 1) % n_prof
        add_uv_tri(bm, uv, [rings[0][pn], rings[0][pi], c_left], [(0.0, pi / n_prof), (0.0, (pi + 1) / n_prof), (0.05, 0.5)])
        add_uv_tri(bm, uv, [rings[-1][pi], rings[-1][pn], c_right], [(1.0, pi / n_prof), (1.0, (pi + 1) / n_prof), (0.95, 0.5)])

    # Separated arching crest foam ribbon peeling ABOVE the plunging wave (clear sky gap!)
    for side in (-1.0, 1.0):
        pts, hws, sds, ths = [], [], [], []
        for k in range(11):
            t = k / 10.0
            cx = side * (0.14 + 0.92 * t)
            cy = 0.72 + 0.62 * math.sin(t * math.pi * 0.72) - 0.18 * (t ** 2)
            cz = 1.50 - 0.42 * (t ** 1.35) + 0.10 * math.sin(t * math.pi)
            pts.append((cx, cy, cz))
            hws.append(0.068 * math.sin(math.pi * (0.12 + 0.80 * t)) + 0.012)
            sds.append((0.10 * side, -0.35, 0.93))
            ths.append(0.022 * (1.0 - 0.50 * t))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.35, 1.0))

    # Sweeping ground surf ribbon trailing behind the wave heel
    pts, hws, sds, ths = [], [], [], []
    for k in range(11):
        t = k / 10.0
        s = t * 2.0 - 1.0
        pts.append((s * 1.18, -0.82 - 0.24 * math.cos(s * math.pi * 0.5), 0.10 + 0.06 * (1.0 - s * s)))
        hws.append(0.085 * math.sin(math.pi * (0.10 + 0.80 * t)) + 0.012)
        sds.append((0.0, 0.95, 0.30))
        ths.append(0.020 * (0.6 + 0.4 * math.sin(math.pi * t)))
    add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.0, 0.65))

    # 5 Sculpted water droplets spraying clearly ahead/above the curling crest
    droplets = [
        ((-0.78, 1.24, 1.62), (0.0, 0.78, 0.62), 0.26, 0.072),
        ((-0.18, 1.46, 1.80), (0.0, 0.82, 0.56), 0.30, 0.082),
        ((0.46, 1.42, 1.68), (0.0, 0.84, 0.54), 0.26, 0.072),
        ((0.92, 1.48, 1.12), (0.0, 0.92, 0.32), 0.25, 0.066),
        ((0.08, 1.56, 0.78), (0.0, 0.96, 0.12), 0.24, 0.062),
    ]
    for center, direction, length, radius in droplets:
        add_droplet(bm, uv, center, direction, length, radius, segs=6)

    return finalize_mesh("water_wave_crescent", bm, mat, smooth=True)


# ---------------------------------------------------------------------------
# 2. WATER VORTEX RING (<= 2,000 tris) — wide hollow core + 6 laminar fins
# ---------------------------------------------------------------------------
def build_water_vortex_ring(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # Smooth wide-hollow hydraulic core ring (inner clear hole r >= 0.68 m)
    seg = 24
    center_pts = []
    for i in range(seg):
        ang = (2.0 * math.pi * i) / seg
        r = 0.82 + 0.03 * math.sin(6.0 * ang)
        z = 0.08 + 0.03 * math.cos(6.0 * ang)
        center_pts.append((math.cos(ang) * r, math.sin(ang) * r, z))
    ring_profile = [
        (-0.11, 0.00),
        (-0.04, 0.075),
        (0.11, 0.035),
        (0.13, -0.025),
        (0.02, -0.065),
        (-0.09, -0.045),
    ]
    add_profile_ring_loop(bm, uv, center_pts, ring_profile, closed_loop=True)

    # 6 Fluid laminar swirl blades curving outward smoothly (no sharp fire teeth!)
    for k in range(6):
        base_a = (2.0 * math.pi * k) / 6.0
        pts, hws, sds, ths = [], [], [], []
        steps = 11
        for s in range(steps):
            t = s / float(steps - 1)
            ang = base_a + t * math.radians(102.0)
            rad = 0.80 + 0.68 * (t ** 0.78)
            z = 0.08 + 0.22 * math.sin(t * math.pi * 0.90) + 0.04 * t
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append(0.145 * math.sin(math.pi * (0.14 + 0.80 * t)) + 0.018)
            sds.append((math.cos(ang) * 0.85, math.sin(ang) * 0.85, 0.52))
            ths.append(0.032 * (1.0 - 0.62 * t))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.0, 1.0))

        # Orbiting spray droplet peeling tangentially off each blade tip
        tip_ang = base_a + math.radians(108.0)
        tip_pos = (math.cos(tip_ang) * 1.56, math.sin(tip_ang) * 1.56, 0.20)
        tip_dir = (-math.sin(tip_ang) + 0.22 * math.cos(tip_ang), math.cos(tip_ang) + 0.22 * math.sin(tip_ang), 0.12)
        add_droplet(bm, uv, tip_pos, tip_dir, 0.22, 0.058, segs=6)

    # Secondary gentle inner ripple halo (elevated, keeping wide center hollow)
    inner_pts = [
        (math.cos(2.0 * math.pi * i / 18.0) * 0.74, math.sin(2.0 * math.pi * i / 18.0) * 0.74, 0.21)
        for i in range(18)
    ]
    inner_prof = [(-0.045, 0.0), (0.0, 0.038), (0.045, 0.0), (0.0, -0.028)]
    add_profile_ring_loop(bm, uv, inner_pts, inner_prof, closed_loop=True)

    return finalize_mesh("water_vortex_ring", bm, mat, smooth=True)


# ---------------------------------------------------------------------------
# 3. WATER GEYSER COLUMN (<= 2,400 tris) — jet + 3 pressure rings + fan crown
# ---------------------------------------------------------------------------
def build_water_geyser_column(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # Tapered hourglass hydraulic jet column (Z: 0.0 -> 2.18 m)
    seg_r = 14
    levels = [
        (0.00, 0.44, 0.00),
        (0.28, 0.34, 0.14),
        (0.68, 0.26, 0.34),
        (1.12, 0.24, 0.54),
        (1.56, 0.31, 0.74),
        (1.94, 0.44, 0.90),
        (2.16, 0.54, 1.00),
    ]
    rings = []
    for (z, rb, tv) in levels:
        ring = []
        twist = tv * math.radians(55.0)
        for i in range(seg_r):
            ang = (2.0 * math.pi * i) / seg_r + twist
            r = rb * (1.0 + 0.07 * math.cos(7.0 * (ang - twist)))
            ring.append(bm.verts.new((math.cos(ang) * r, math.sin(ang) * r, z)))
        rings.append(ring)

    for li in range(len(levels) - 1):
        va, vb = levels[li][2], levels[li + 1][2]
        for i in range(seg_r):
            inext = (i + 1) % seg_r
            ua = i / float(seg_r)
            ub = (i + 1) / float(seg_r)
            add_uv_quad(
                bm, uv,
                [rings[li][i], rings[li][inext], rings[li + 1][inext], rings[li + 1][i]],
                [(ua, va), (ub, va), (ub, vb), (ua, vb)],
            )
    c_bot = bm.verts.new((0.0, 0.0, 0.04))
    c_top = bm.verts.new((0.0, 0.0, 2.02))
    for i in range(seg_r):
        inext = (i + 1) % seg_r
        add_uv_tri(bm, uv, [rings[0][inext], rings[0][i], c_bot], [(0, 0), (1, 0), (0.5, 0)])
        add_uv_tri(bm, uv, [rings[-1][i], rings[-1][inext], c_top], [(0, 1), (1, 1), (0.5, 0.92)])

    # 3 Concentric smooth pressure rings encircling the column
    pressure_specs = [
        (0.14, 0.80, 0.085, 0.060, 20),
        (0.90, 0.62, 0.072, 0.052, 18),
        (1.62, 0.72, 0.068, 0.048, 18),
    ]
    for (pz, pr, tr, th, pseg) in pressure_specs:
        cpts = [
            (math.cos(2.0 * math.pi * i / pseg) * pr, math.sin(2.0 * math.pi * i / pseg) * pr, pz)
            for i in range(pseg)
        ]
        prof = [(-tr, 0.0), (0.0, th), (tr * 1.12, 0.0), (0.0, -th * 0.8)]
        add_profile_ring_loop(bm, uv, cpts, prof, closed_loop=True)

    # 6 Fountain-like arched crown sprays bursting radially from the apex
    for k in range(6):
        base_a = (2.0 * math.pi * k) / 6.0
        pts, hws, sds, ths = [], [], [], []
        for s in range(9):
            t = s / 8.0
            ang = base_a + t * math.radians(16.0)
            rad = 0.34 + 0.88 * t
            z = 2.04 + 0.56 * math.sin(t * math.pi * 0.88) - 0.50 * (t ** 2.2)
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append(0.155 * math.sin(math.pi * (0.14 + 0.78 * t)) + 0.022)
            sds.append((-math.sin(ang), math.cos(ang), 0.16))
            ths.append(0.036 * (1.0 - 0.52 * t))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.25, 1.0))

        # Falling water droplet curving off each fan arc
        da = base_a + math.radians(20.0)
        add_droplet(
            bm, uv,
            (math.cos(da) * 1.32, math.sin(da) * 1.32, 1.88),
            (math.cos(da) * 0.38, math.sin(da) * 0.38, -0.92),
            0.26, 0.064, segs=6,
        )

    # 3 Fluid helical surface ribbons ascending smoothly along the column
    for k in range(3):
        base_a = k * (2.0 * math.pi / 3.0)
        pts, hws, sds, ths = [], [], [], []
        for s in range(10):
            t = s / 9.0
            ang = base_a + t * math.radians(135.0)
            rad = 0.48 - 0.16 * math.sin(t * math.pi) + 0.14 * t
            z = 0.08 + 1.86 * t
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append(0.075 * math.sin(math.pi * (0.12 + 0.82 * t)) + 0.015)
            sds.append((math.cos(ang), math.sin(ang), 0.25))
            ths.append(0.026 * (1.0 - 0.35 * t))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.0, 1.0))

    return finalize_mesh("water_geyser_column", bm, mat, smooth=True)


# ---------------------------------------------------------------------------
# 4. WIND SLASH ARC (<= 1,400 tris) — ultra-sharp aerodynamic saber crescent
# ---------------------------------------------------------------------------
def build_wind_slash_arc(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # Main razor-sharp saber crescent blade (152 deg sweep, airfoil cross-section)
    def add_crescent_blade(radius, arc_deg, width_max, thick_max, z_off, bank_deg, segs):
        half_ang = math.radians(arc_deg * 0.5)
        bank = math.radians(bank_deg)
        rings = []
        for i in range(segs):
            u = i / float(segs - 1)
            s = u * 2.0 - 1.0  # -1..1
            ang = s * half_ang
            taper = max(0.0, math.cos(s * math.pi * 0.5)) ** 1.15
            hw = width_max * taper + 0.008
            ht = thick_max * taper + 0.004
            cx = math.sin(ang) * radius
            cy = math.cos(ang) * radius - radius * 0.48
            cz = z_off + 0.06 * math.sin(s * math.pi * 0.5)
            rad_dir = Vector((math.sin(ang), math.cos(ang), 0.0)).normalized()
            up_dir = Vector((0.0, 0.0, 1.0))
            b_rad = rad_dir * math.cos(bank) + up_dir * math.sin(bank)
            b_up = -rad_dir * math.sin(bank) + up_dir * math.cos(bank)
            center = Vector((cx, cy, cz))
            # Asymmetric airfoil: sharp leading outer edge, taut mid spine, thin trailing edge
            ring = [
                bm.verts.new(center + b_rad * (hw * 0.72)),
                bm.verts.new(center + b_rad * (hw * 0.06) + b_up * ht),
                bm.verts.new(center - b_rad * (hw * 0.88)),
                bm.verts.new(center + b_rad * (hw * 0.06) - b_up * (ht * 0.75)),
            ]
            rings.append(ring)

        for i in range(segs - 1):
            va = i / float(segs - 1)
            vb = (i + 1) / float(segs - 1)
            r0, r1 = rings[i], rings[i + 1]
            for k in range(4):
                kn = (k + 1) % 4
                ua, ub = k / 4.0, (k + 1) / 4.0
                add_uv_quad(
                    bm, uv,
                    [r0[k], r0[kn], r1[kn], r1[k]],
                    [(ua, va), (ub, va), (ub, vb), (ua, vb)],
                )
        # Razor needle tip vertices
        a_l = -half_ang - 0.06
        a_r = half_ang + 0.06
        v_l = bm.verts.new((math.sin(a_l) * radius * 0.96, math.cos(a_l) * radius * 0.96 - radius * 0.48, z_off - 0.06))
        v_r = bm.verts.new((math.sin(a_r) * radius * 0.96, math.cos(a_r) * radius * 0.96 - radius * 0.48, z_off + 0.06))
        for k in range(4):
            kn = (k + 1) % 4
            add_uv_tri(bm, uv, [rings[0][kn], rings[0][k], v_l], [(k / 4.0, 0.05), (kn / 4.0, 0.05), (0.5, 0.0)])
            add_uv_tri(bm, uv, [rings[-1][k], rings[-1][kn], v_r], [(k / 4.0, 0.95), (kn / 4.0, 0.95), (0.5, 1.0)])

    # Primary wide razor crescent
    add_crescent_blade(radius=1.38, arc_deg=154.0, width_max=0.25, thick_max=0.044, z_off=0.00, bank_deg=6.0, segs=22)
    # Offset trailing thin slipstream blade with clear negative air gap
    add_crescent_blade(radius=0.88, arc_deg=116.0, width_max=0.082, thick_max=0.020, z_off=0.06, bank_deg=8.0, segs=18)

    # 2 Swept smooth outer slipstream needles tracing cleanly outside the crescent
    for side in (-1.0, 1.0):
        pts, hws, sds, ths = [], [], [], []
        for s in range(9):
            t = s / 8.0
            ang = side * math.radians(28.0 + 54.0 * t)
            rad = 1.72 - 0.10 * t
            pts.append((math.sin(ang) * rad, math.cos(ang) * rad - 0.66, 0.02 + 0.06 * t))
            hws.append(0.032 * math.sin(math.pi * (0.08 + 0.86 * t)) + 0.005)
            sds.append((math.sin(ang), math.cos(ang), 0.12))
            ths.append(0.012 * (1.0 - 0.55 * t))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.1, 1.0))

    return finalize_mesh("wind_slash_arc", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# 5. WIND TORNADO RIBBON (<= 2,400 tris) — open double-helix with negative space
# ---------------------------------------------------------------------------
def build_wind_tornado_ribbon(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # 2 Slender opposing helical ribbons leaving WIDE negative space between coils
    for idx in range(2):
        phase = idx * math.pi
        pts, hws, sds, ths = [], [], [], []
        steps = 34
        for s in range(steps):
            t = s / float(steps - 1)
            ang = phase + t * math.radians(560.0)
            rad = 0.28 + 0.90 * (t ** 1.18)
            z = 0.08 + 2.52 * t
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            # Deliberately slender width so sky/background clearly shows between coils!
            hws.append(0.048 + 0.072 * math.sin(math.pi * (0.10 + 0.84 * t)))
            sds.append((math.cos(ang) * 0.22, math.sin(ang) * 0.22, 0.97))
            ths.append(0.020 * (0.55 + 0.45 * math.sin(math.pi * t)))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.0, 1.0))

    # 2 Outer floating updraft air streaks framing the wide open funnel
    for idx in range(2):
        phase = idx * math.pi + math.pi * 0.5
        pts, hws, sds, ths = [], [], [], []
        steps = 16
        for s in range(steps):
            t = s / float(steps - 1)
            ang = phase + t * math.radians(170.0)
            rad = 0.72 + 0.76 * t
            z = 0.48 + 1.66 * t
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append(0.046 * math.sin(math.pi * (0.08 + 0.86 * t)) + 0.008)
            sds.append((math.cos(ang) * 0.15, math.sin(ang) * 0.15, 0.98))
            ths.append(0.015 * (1.0 - 0.5 * t))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.15, 1.0))

    # Open sweeping ground gust arc (265 deg, hollow & asymmetric)
    pts, hws, sds, ths = [], [], [], []
    steps = 20
    for s in range(steps):
        t = s / float(steps - 1)
        ang = math.radians(-30.0 + 265.0 * t)
        rad = 0.54 + 0.16 * t
        pts.append((math.cos(ang) * rad, math.sin(ang) * rad, 0.07 + 0.05 * t))
        hws.append(0.068 * math.sin(math.pi * (0.08 + 0.84 * t)) + 0.010)
        sds.append((math.cos(ang), math.sin(ang), 0.10))
        ths.append(0.018 * (1.0 - 0.45 * t))
    add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.0, 0.85))

    return finalize_mesh("wind_tornado_ribbon", bm, mat, smooth=True)


# ---------------------------------------------------------------------------
# 6. WIND GUST RING (<= 2,000 tris) — razor expansion ring + 4 torn slipstreams
# ---------------------------------------------------------------------------
def build_wind_gust_ring(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # Outer razor airfoil expansion ring (hollow center r >= 0.78 m)
    out_seg = 32
    out_pts = [
        (math.cos(2.0 * math.pi * i / out_seg) * 1.12, math.sin(2.0 * math.pi * i / out_seg) * 1.12, 0.08)
        for i in range(out_seg)
    ]
    out_prof = [(-0.085, 0.0), (0.01, 0.036), (0.115, 0.005), (0.01, -0.028)]
    add_profile_ring_loop(bm, uv, out_pts, out_prof, closed_loop=True)

    # Inner elevated thinner shock ring
    in_seg = 24
    in_pts = [
        (math.cos(2.0 * math.pi * i / in_seg) * 0.82, math.sin(2.0 * math.pi * i / in_seg) * 0.82, 0.22)
        for i in range(in_seg)
    ]
    in_prof = [(-0.048, 0.0), (0.0, 0.026), (0.068, 0.0), (0.0, -0.020)]
    add_profile_ring_loop(bm, uv, in_pts, in_prof, closed_loop=True)

    # 4 Torn tangential slipstream wakes + 4 detached secondary wisps
    for k in range(4):
        base_a = math.radians(k * 90.0)
        pts, hws, sds, ths = [], [], [], []
        for s in range(10):
            t = s / 9.0
            ang = base_a + t * math.radians(74.0)
            rad = 1.12 + 0.54 * (t ** 0.85)
            z = 0.08 + 0.16 * math.sin(t * math.pi * 0.82)
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append(0.112 * ((1.0 - t) ** 0.72) + 0.010)
            sds.append((math.cos(ang) * 0.90, math.sin(ang) * 0.90, 0.42))
            ths.append(0.020 * (1.0 - 0.65 * t))
        add_closed_ribbon(bm, uv, pts, hws, sds, ths, v_range=(0.1, 1.0))

        # Detached secondary wind wisp creating torn-air gap
        w_pts, w_hws, w_sds, w_ths = [], [], [], []
        for s in range(7):
            t = s / 6.0
            ang = base_a + math.radians(24.0) + t * math.radians(52.0)
            rad = 1.38 + 0.40 * t
            z = 0.24 + 0.10 * t
            w_pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            w_hws.append(0.044 * math.sin(math.pi * (0.12 + 0.82 * t)) + 0.006)
            w_sds.append((math.cos(ang) * 0.88, math.sin(ang) * 0.88, 0.46))
            w_ths.append(0.012 * (1.0 - 0.5 * t))
        add_closed_ribbon(bm, uv, w_pts, w_hws, w_sds, w_ths, v_range=(0.25, 1.0))

    return finalize_mesh("wind_gust_ring", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# Audit, FBX export, and B&W / Color preview rendering
# ---------------------------------------------------------------------------
def audit_mesh(obj, budget: int):
    mesh = obj.data
    mesh.calc_loop_triangles()
    tris = len(mesh.loop_triangles)
    verts = len(mesh.vertices)
    faces = len(mesh.polygons)
    ngons = sum(1 for p in mesh.polygons if len(p.vertices) > 4)
    assert ngons == 0, f"{obj.name}: found {ngons} ngons!"
    assert tris <= budget, f"{obj.name}: tris={tris} exceeds budget={budget}"
    assert len(mesh.uv_layers) > 0, f"{obj.name}: missing UV layer!"

    uv_data = mesh.uv_layers.active.data
    us = [d.uv[0] for d in uv_data]
    vs = [d.uv[1] for d in uv_data]
    u_min, u_max = min(us), max(us)
    v_min, v_max = min(vs), max(vs)
    assert u_min >= -1e-4 and u_max <= 1.0001 and v_min >= -1e-4 and v_max <= 1.0001, (
        f"{obj.name}: UVs out of [0,1]: u=[{u_min:.3f},{u_max:.3f}] v=[{v_min:.3f},{v_max:.3f}]"
    )
    assert tuple(round(x, 5) for x in obj.location) == (0.0, 0.0, 0.0), f"{obj.name}: pivot not at origin"
    assert tuple(round(x, 5) for x in obj.scale) == (1.0, 1.0, 1.0), f"{obj.name}: scale not applied"

    xs = [v.co.x for v in mesh.vertices]
    ys = [v.co.y for v in mesh.vertices]
    zs = [v.co.z for v in mesh.vertices]
    size_m = (max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs))
    size_studs = tuple(round(d / STUD_TO_M, 2) for d in size_m)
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
        "bbox_studs": list(size_studs),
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

    xs = [v.co.x for v in obj.data.vertices]
    ys = [v.co.y for v in obj.data.vertices]
    zs = [v.co.z for v in obj.data.vertices]
    center = Vector(((max(xs) + min(xs)) * 0.5, (max(ys) + min(ys)) * 0.5, (max(zs) + min(zs)) * 0.5))
    ext = Vector((max(xs) - min(xs), max(ys) - min(ys), max(zs) - min(zs)))

    vdir = Vector(view_dir).normalized()
    cam_obj.location = center + vdir * 8.0
    quat = (center - cam_obj.location).to_track_quat('-Z', 'Y')
    cam_obj.rotation_euler = quat.to_euler()

    inv_rot = quat.inverted()
    max_x, max_y = 0.0, 0.0
    for sx in (-0.5, 0.5):
        for sy in (-0.5, 0.5):
            for sz in (-0.5, 0.5):
                lc = inv_rot @ Vector((sx * ext.x, sy * ext.y, sz * ext.z))
                max_x = max(max_x, abs(lc.x))
                max_y = max(max_y, abs(lc.y))
    cam_obj.data.type = 'ORTHO'
    cam_obj.data.ortho_scale = max(max_x, max_y) * 2.0 * scale_pad

    obj.data.materials[0] = color_mat
    scene.render.filepath = os.path.join(TMP_DIR, f"{obj.name}_color.png")
    bpy.ops.render.render(write_still=True)

    obj.data.materials[0] = bw_mat
    scene.render.filepath = os.path.join(TMP_DIR, f"{obj.name}_bw.png")
    bpy.ops.render.render(write_still=True)

    obj.data.materials[0] = color_mat


def main():
    scene = reset_scene()
    mat_water = build_stylized_vfx_material("Mat_VFX_Water", "#0288D1", "#4FC3F7", "#E1F5FE")
    mat_wind = build_stylized_vfx_material("Mat_VFX_Wind", "#26A69A", "#A7FFEB", "#FFFFFF")
    mat_bw = build_pure_white_material()

    builders = [
        ("water_wave_crescent", build_water_wave_crescent, mat_water, (1.0, -0.06, 0.08)),
        ("water_vortex_ring", build_water_vortex_ring, mat_water, (-0.22, -0.58, 0.88)),
        ("water_geyser_column", build_water_geyser_column, mat_water, (-0.68, -0.72, 0.32)),
        ("wind_slash_arc", build_wind_slash_arc, mat_wind, (0.0, -0.18, 0.98)),
        ("wind_tornado_ribbon", build_wind_tornado_ribbon, mat_wind, (-0.68, -0.74, 0.24)),
        ("wind_gust_ring", build_wind_gust_ring, mat_wind, (-0.24, -0.58, 0.86)),
    ]

    cam_data = bpy.data.cameras.new("VFX_AuditCam")
    cam_data.type = 'ORTHO'
    cam_data.clip_start = 0.1
    cam_data.clip_end = 50.0
    cam_obj = bpy.data.objects.new("VFX_AuditCam", cam_data)
    scene.collection.objects.link(cam_obj)
    scene.camera = cam_obj

    objs = []
    metrics = []
    total_tris = 0

    for name, fn, mat, view_dir in builders:
        obj = fn(mat)
        info = audit_mesh(obj, BUDGETS[name])
        fbx_path = os.path.join(EXPORT_DIR, f"{name}.fbx")
        export_fbx_selected(obj, fbx_path)
        info["fbx_bytes"] = os.path.getsize(fbx_path)
        total_tris += info["tris"]
        objs.append((obj, mat, view_dir))
        metrics.append(info)
        print(
            f"[OK] {name:24s} tris={info['tris']:4d}/{info['budget']:4d}  "
            f"verts={info['verts']:4d}  ngons={info['ngons']}  fbx={info['fbx_bytes']}B"
        )

    assert total_tris < 12000, f"Total pack tris {total_tris} >= 12000!"
    print(f"=== TOTAL PACK TRIS: {total_tris} / 12000 ===")

    for obj, mat, view_dir in objs:
        render_mesh_pair(scene, obj, cam_obj, mat_bw, mat, view_dir)

    for idx, (obj, _, _) in enumerate(objs):
        obj.hide_render = False
        row = idx // 3
        col = idx % 3
        obj.location = ((col - 1) * 4.2, 0.0, (0.5 - row) * 3.8)
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(BLEND_DIR, "water_wind_vfx_pack.blend"))

    with open(os.path.join(TMP_DIR, "metrics.json"), "w", encoding="utf-8") as f:
        json.dump({"total_tris": total_tris, "pack_budget": 12000, "meshes": metrics}, f, indent=2)
    print("=== WATER & WIND VFX PACK COMPLETE ===")


if __name__ == "__main__":
    main()
