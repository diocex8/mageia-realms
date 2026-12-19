"""
Mageia Realms — M3 Stylized Mesh VFX Pack Generator (Blender 3.6 LTS)
Generates 6 game-ready optimized FBX Mesh VFX (Fire x3 + Lightning x3):
  assets_src/blender/vfx/m3_vfx_pack.blend       (master scene, save_version=0)
  assets_src/exports/vfx/fire_projectile_cone.fbx   (<= 1,800 tris)
  assets_src/exports/vfx/fire_impact_ring.fbx       (<= 2,000 tris)
  assets_src/exports/vfx/fire_pillar_crown.fbx      (<= 2,500 tris)
  assets_src/exports/vfx/lightning_bolt_arc.fbx     (<= 1,500 tris)
  assets_src/exports/vfx/lightning_impact_star.fbx  (<= 2,000 tris)
  assets_src/exports/vfx/lightning_static_ring.fbx  (<= 2,200 tris)
Plus temporary 512x512 RGBA B&W + stylized color audit renders & metrics.json
consumed by assets_src/blender/scripts/generate_m3_vfx_preview.py.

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
from mathutils import Vector, Matrix

def resolve_repo_root() -> str:
    if "__file__" in globals():
        return os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
    return r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"


REPO_ROOT = resolve_repo_root()
BLEND_DIR = os.path.join(REPO_ROOT, "assets_src", "blender", "vfx")
EXPORT_DIR = os.path.join(REPO_ROOT, "assets_src", "exports", "vfx")
TMP_DIR = os.path.join(BLEND_DIR, "_tmp_renders")
os.makedirs(BLEND_DIR, exist_ok=True)
os.makedirs(EXPORT_DIR, exist_ok=True)
os.makedirs(TMP_DIR, exist_ok=True)

STUD_TO_M = 0.28

BUDGETS = {
    "fire_projectile_cone": 1800,
    "fire_impact_ring": 2000,
    "fire_pillar_crown": 2500,
    "lightning_bolt_arc": 1500,
    "lightning_impact_star": 2000,
    "lightning_static_ring": 2200,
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
    """Crisp 3-band stylized cel/anime emission shader for preview renders."""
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

    lw.inputs['Blend'].default_value = 0.48
    dot.operation = 'DOT_PRODUCT'
    dot.inputs[1].default_value = (-0.52, -0.38, 0.76)

    map_n.inputs['From Min'].default_value = -1.0
    map_n.inputs['From Max'].default_value = 1.0
    map_n.inputs['To Min'].default_value = 0.12
    map_n.inputs['To Max'].default_value = 1.0

    # Combine UV.Y flow + facet lighting + facing for crisp anime bands
    mix1.operation = 'MULTIPLY'
    mix2.operation = 'ADD'

    elems = ramp.color_ramp.elements
    elems[0].position = 0.22
    elems[0].color = hex_rgba(hex_outer)
    elems[1].position = 0.88
    elems[1].color = hex_rgba(hex_core)
    e_mid = ramp.color_ramp.elements.new(0.56)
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


def add_ribbon_blade(bm, uv_layer, spine_pts, half_widths, side_dirs, thickness=0.0, v_range=(0.0, 1.0)):
    """Build a crisp tapered stylized flame ribbon with exact [0..1] UVs (closed thin prism or double-sided blade)."""
    n = len(spine_pts)
    v0, v1 = v_range
    if thickness <= 1e-5:
        left_v = []
        right_v = []
        for i in range(n):
            p = Vector(spine_pts[i])
            sd = Vector(side_dirs[i]).normalized()
            hw = half_widths[i]
            left_v.append(bm.verts.new(p - sd * hw))
            right_v.append(bm.verts.new(p + sd * hw))
        for i in range(n - 1):
            va = v0 + (v1 - v0) * (i / (n - 1))
            vb = v0 + (v1 - v0) * ((i + 1) / (n - 1))
            if half_widths[i + 1] <= 1e-4:
                add_uv_tri(bm, uv_layer, [left_v[i], right_v[i], left_v[i + 1]], [(0.0, va), (1.0, va), (0.5, vb)])
            else:
                add_uv_quad(
                    bm, uv_layer,
                    [left_v[i], right_v[i], right_v[i + 1], left_v[i + 1]],
                    [(0.0, va), (1.0, va), (1.0, vb), (0.0, vb)],
                )
    else:
        # 4-sided thin diamond cross-section so blade reads cleanly from every angle without backface culling
        rings = []
        for i in range(n):
            p = Vector(spine_pts[i])
            sd = Vector(side_dirs[i]).normalized()
            if i < n - 1:
                tang = (Vector(spine_pts[i + 1]) - p).normalized()
            else:
                tang = (p - Vector(spine_pts[i - 1])).normalized()
            nrm = tang.cross(sd)
            if nrm.length < 1e-5:
                nrm = Vector((0.0, 0.0, 1.0))
            else:
                nrm.normalize()
            hw = max(0.002, half_widths[i])
            ht = max(0.002, thickness * (0.2 + 0.8 * (1.0 - i / max(1, n - 1))))
            ring = [
                bm.verts.new(p + sd * hw),
                bm.verts.new(p + nrm * ht),
                bm.verts.new(p - sd * hw),
                bm.verts.new(p - nrm * ht),
            ]
            rings.append(ring)
        for i in range(n - 1):
            va = v0 + (v1 - v0) * (i / (n - 1))
            vb = v0 + (v1 - v0) * ((i + 1) / (n - 1))
            r0 = rings[i]
            r1 = rings[i + 1]
            for k in range(4):
                kn = (k + 1) % 4
                ua = k / 4.0
                ub = (k + 1) / 4.0
                add_uv_quad(bm, uv_layer, [r0[k], r0[kn], r1[kn], r1[k]], [(ua, va), (ub, va), (ub, vb), (ua, vb)])
        # Cap ends with clean quads (0 ngons)
        add_uv_quad(bm, uv_layer, list(reversed(rings[0])), [(0, 0), (1, 0), (1, 1), (0, 1)])
        add_uv_quad(bm, uv_layer, rings[-1], [(0, 0), (1, 0), (1, 1), (0, 1)])


def add_faceted_bolt_tube(bm, uv_layer, pts, radii, sides=4):
    """Build a crisp flat-faceted angular lightning prism along a zigzag polyline with clean UVs."""
    n = len(pts)
    rings = []
    for i in range(n):
        p = Vector(pts[i])
        if i == 0:
            tang = (Vector(pts[1]) - p).normalized()
        elif i == n - 1:
            tang = (p - Vector(pts[i - 1])).normalized()
        else:
            t1 = (p - Vector(pts[i - 1])).normalized()
            t2 = (Vector(pts[i + 1]) - p).normalized()
            tang = (t1 + t2)
            tang = t2 if tang.length < 1e-4 else tang.normalized()
        up = Vector((0.0, 0.0, 1.0)) if abs(tang.z) < 0.88 else Vector((1.0, 0.0, 0.0))
        u_ax = tang.cross(up).normalized()
        v_ax = u_ax.cross(tang).normalized()
        r = max(0.002, radii[i])
        ring = []
        for s in range(sides):
            ang = (2.0 * math.pi * s) / sides + math.pi * 0.25
            offset = (u_ax * math.cos(ang) + v_ax * math.sin(ang)) * r
            ring.append(bm.verts.new(p + offset))
        rings.append(ring)
    for i in range(n - 1):
        va = i / float(n - 1)
        vb = (i + 1) / float(n - 1)
        for s in range(sides):
            sn = (s + 1) % sides
            ua = s / float(sides)
            ub = (s + 1) / float(sides)
            add_uv_quad(
                bm, uv_layer,
                [rings[i][s], rings[i][sn], rings[i + 1][sn], rings[i + 1][s]],
                [(ua, va), (ub, va), (ub, vb), (ua, vb)],
            )
    # Triangulated crisp tip caps
    c_start = bm.verts.new(Vector(pts[0]))
    c_end = bm.verts.new(Vector(pts[-1]))
    for s in range(sides):
        sn = (s + 1) % sides
        add_uv_tri(bm, uv_layer, [rings[0][sn], rings[0][s], c_start], [(0.0, 0.0), (1.0, 0.0), (0.5, 0.0)])
        add_uv_tri(bm, uv_layer, [rings[-1][s], rings[-1][sn], c_end], [(0.0, 1.0), (1.0, 1.0), (0.5, 1.0)])


def add_angular_ring_loop(bm, uv_layer, radii_xy, zs, tube_r, tube_h, sides=4):
    """Build a closed angular faceted ring along a 3D polyline loop."""
    n = len(radii_xy)
    rings = []
    for i in range(n):
        p = Vector((radii_xy[i][0], radii_xy[i][1], zs[i]))
        p_prev = Vector((radii_xy[(i - 1) % n][0], radii_xy[(i - 1) % n][1], zs[(i - 1) % n]))
        p_next = Vector((radii_xy[(i + 1) % n][0], radii_xy[(i + 1) % n][1], zs[(i + 1) % n]))
        rad_dir = Vector((p.x, p.y, 0.0))
        rad_dir = Vector((1.0, 0.0, 0.0)) if rad_dir.length < 1e-5 else rad_dir.normalized()
        up_dir = Vector((0.0, 0.0, 1.0))
        # Subtle miter compensation at sharp corners
        e1 = (p - p_prev).normalized()
        e2 = (p_next - p).normalized()
        ring = []
        for s in range(sides):
            ang = (2.0 * math.pi * s) / sides
            offset = rad_dir * (math.cos(ang) * tube_r) + up_dir * (math.sin(ang) * tube_h)
            ring.append(bm.verts.new(p + offset))
        rings.append(ring)
    for i in range(n):
        inext = (i + 1) % n
        ua = i / float(n)
        ub = (i + 1) / float(n)
        for s in range(sides):
            sn = (s + 1) % sides
            va = s / float(sides)
            vb = (s + 1) / float(sides)
            add_uv_quad(
                bm, uv_layer,
                [rings[i][s], rings[inext][s], rings[inext][sn], rings[i][sn]],
                [(ua, va), (ub, va), (ub, vb), (ua, vb)],
            )


def finalize_mesh(name: str, bm: bmesh.types.BMesh, mat, smooth=False):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    if smooth:
        for poly in mesh.polygons:
            poly.use_smooth = True
    else:
        for poly in mesh.polygons:
            poly.use_smooth = False
    obj = bpy.data.objects.new(name, mesh)
    obj.location = (0.0, 0.0, 0.0)
    obj.rotation_euler = (0.0, 0.0, 0.0)
    obj.scale = (1.0, 1.0, 1.0)
    obj.data.materials.append(mat)
    bpy.context.scene.collection.objects.link(obj)
    return obj


# ---------------------------------------------------------------------------
# 1. FIRE PROJECTILE CONE (<= 1,800 tris) — swept anime spearhead flame
# ---------------------------------------------------------------------------
def build_fire_projectile_cone(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # Tapered flame cone body oriented along +Y (y in [-0.90, +0.92])
    seg_r = 18
    seg_l = 7
    rings = []
    for li in range(seg_l):
        t = li / float(seg_l - 1)  # 0 = scalloped rear tail, 1 = near nose tip
        y_base = -0.78 + 1.54 * t
        r_base = 0.44 * ((1.0 - t) ** 0.72) + 0.055 * (1.0 - t)
        twist = (1.0 - t) * math.radians(52.0)
        ring = []
        for ri in range(seg_r):
            ang = (2.0 * math.pi * ri) / seg_r + twist
            # 6 angular flame-brush ridges modulating radius and serrated rear tail
            wave = math.cos(6.0 * (ang - twist))
            r = r_base * (1.0 + 0.24 * wave * (1.0 - t * 0.55))
            y = y_base - 0.24 * max(0.0, wave) * ((1.0 - t) ** 2.2)
            ring.append(bm.verts.new((math.cos(ang) * r, y, math.sin(ang) * r)))
        rings.append(ring)

    for li in range(seg_l - 1):
        va = li / float(seg_l)
        vb = (li + 1) / float(seg_l)
        for ri in range(seg_r):
            rn = (ri + 1) % seg_r
            ua = ri / float(seg_r)
            ub = (ri + 1) / float(seg_r)
            add_uv_quad(
                bm, uv,
                [rings[li][ri], rings[li][rn], rings[li + 1][rn], rings[li + 1][ri]],
                [(ua, va), (ub, va), (ub, vb), (ua, vb)],
            )

    # Pointed nose tip & hollowed rear rim cap
    v_tip = bm.verts.new((0.0, 0.96, 0.0))
    for ri in range(seg_r):
        rn = (ri + 1) % seg_r
        add_uv_tri(bm, uv, [rings[-1][ri], rings[-1][rn], v_tip], [(ri / seg_r, 0.88), ((ri + 1) / seg_r, 0.88), (0.5, 1.0)])
    v_tail_c = bm.verts.new((0.0, -0.45, 0.0))
    for ri in range(seg_r):
        rn = (ri + 1) % seg_r
        add_uv_tri(bm, uv, [rings[0][rn], rings[0][ri], v_tail_c], [(ri / seg_r, 0.0), ((ri + 1) / seg_r, 0.0), (0.5, 0.05)])

    # 3 Spiraling swept anime flame fins wrapping the body
    for f_idx in range(3):
        base_a = f_idx * (2.0 * math.pi / 3.0)
        pts, hws, sds = [], [], []
        steps = 8
        for s in range(steps):
            u = s / float(steps - 1)  # 0 = nose shoulder, 1 = flaring tail tip
            ang = base_a + u * math.radians(78.0)
            y = 0.56 - u * 1.62
            rad = 0.14 + 0.58 * (u ** 0.82)
            pts.append((math.cos(ang) * rad, y, math.sin(ang) * rad))
            hws.append(0.14 * math.sin(math.pi * (0.12 + 0.82 * u)) + 0.025)
            sds.append((math.cos(ang), 0.15, math.sin(ang)))
        add_ribbon_blade(bm, uv, pts, hws, sds, thickness=0.032, v_range=(0.1, 1.0))

    # 3 Shorter trailing flame wisps offset by 60 deg
    for f_idx in range(3):
        base_a = f_idx * (2.0 * math.pi / 3.0) + math.pi / 3.0
        pts, hws, sds = [], [], []
        for s in range(6):
            u = s / 5.0
            ang = base_a + u * math.radians(48.0)
            y = 0.05 - u * 1.24
            rad = 0.34 + 0.30 * u
            pts.append((math.cos(ang) * rad, y, math.sin(ang) * rad))
            hws.append(0.10 * (1.0 - u * 0.85))
            sds.append((math.cos(ang), 0.0, math.sin(ang)))
        add_ribbon_blade(bm, uv, pts, hws, sds, thickness=0.022, v_range=(0.0, 0.85))

    return finalize_mesh("fire_projectile_cone", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# 2. FIRE IMPACT RING (<= 2,000 tris) — serrated shockwave crown (hollow!)
# ---------------------------------------------------------------------------
def build_fire_impact_ring(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # Main flared hollow shockwave collar (center r >= 0.58 m clear)
    seg = 24
    levels = [
        (0.62, 0.00, 0.00),
        (0.96, 0.04, 0.42),
        (1.16, 0.16, 0.80),
        (0.92, 0.09, 1.00),
    ]
    rings = []
    for (rb, zb, tv) in levels:
        ring = []
        for i in range(seg):
            ang = (2.0 * math.pi * i) / seg
            wave = math.cos(12.0 * ang)
            r = rb + (0.09 * wave if tv > 0.3 else 0.02 * wave)
            z = zb + (0.11 * max(0.0, wave) if tv > 0.5 else 0.0)
            ring.append(bm.verts.new((math.cos(ang) * r, math.sin(ang) * r, z)))
        rings.append(ring)

    for li in range(len(levels)):
        ln = (li + 1) % len(levels)
        va = levels[li][2]
        vb = levels[ln][2] if ln > li else 0.0
        for i in range(seg):
            inext = (i + 1) % seg
            ua = i / float(seg)
            ub = (i + 1) / float(seg)
            add_uv_quad(bm, uv, [rings[li][i], rings[li][inext], rings[ln][inext], rings[ln][i]], [(ua, va), (ub, va), (ub, vb), (ua, vb)])

    # 12 Swept outer flame-blade teeth swirling clockwise
    for k in range(12):
        base_a = (2.0 * math.pi * k) / 12.0
        is_tall = (k % 2 == 0)
        pts, hws, sds = [], [], []
        for s in range(6):
            u = s / 5.0
            ang = base_a + u * math.radians(22.0)
            rad = 0.88 + (0.56 if is_tall else 0.38) * (u ** 0.88)
            z = 0.04 + (0.48 if is_tall else 0.32) * math.sin(u * math.pi * 0.72)
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append((0.15 if is_tall else 0.11) * (1.0 - u * 0.86))
            sds.append((-math.sin(ang), math.cos(ang), 0.35))
        add_ribbon_blade(bm, uv, pts, hws, sds, thickness=0.026, v_range=(0.15, 1.0))

    # 8 Inner counter-swirling licks framing the clear center
    for k in range(8):
        base_a = (2.0 * math.pi * k) / 8.0 + 0.18
        pts, hws, sds = [], [], []
        for s in range(5):
            u = s / 4.0
            ang = base_a - u * math.radians(18.0)
            rad = 0.64 + 0.22 * u
            z = 0.02 + 0.34 * u
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append(0.11 * (1.0 - u * 0.85))
            sds.append((-math.sin(ang), math.cos(ang), 0.2))
        add_ribbon_blade(bm, uv, pts, hws, sds, thickness=0.020, v_range=(0.0, 0.9))

    return finalize_mesh("fire_impact_ring", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# 3. FIRE PILLAR CROWN (<= 2,500 tris) — ascending spiral flame vortex
# ---------------------------------------------------------------------------
def build_fire_pillar_crown(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # 3 Tall ascending helical anime flame ribbons (250 deg swirl, Z: 0 -> 2.55 m)
    for idx in range(3):
        base_a = idx * (2.0 * math.pi / 3.0)
        pts, hws, sds = [], [], []
        steps = 16
        for s in range(steps):
            u = s / float(steps - 1)
            ang = base_a + u * math.radians(255.0)
            rad = 0.68 - 0.18 * math.sin(u * math.pi * 0.85) + 0.24 * (u ** 1.8)
            z = u * 2.55
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            # Swept brush taper: broad near lower third, razor flame tip at apex
            hws.append(0.28 * math.sin(math.pi * (0.12 + 0.84 * u)) * (1.0 - 0.30 * u) + 0.025)
            sds.append((math.cos(ang) * 0.35, math.sin(ang) * 0.35, 0.92))
        add_ribbon_blade(bm, uv, pts, hws, sds, thickness=0.038, v_range=(0.0, 1.0))

    # 9 Basal lotus flame petals flaring outward around Z = 0
    for k in range(9):
        base_a = (2.0 * math.pi * k) / 9.0
        is_major = (k % 3 == 0)
        pts, hws, sds = [], [], []
        for s in range(6):
            u = s / 5.0
            ang = base_a + u * math.radians(26.0)
            rad = 0.48 + (0.64 if is_major else 0.46) * (u ** 0.78)
            z = (0.98 if is_major else 0.68) * (u ** 0.92)
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append((0.18 if is_major else 0.13) * math.sin(math.pi * (0.15 + 0.78 * u)) + 0.02)
            sds.append((-math.sin(ang), math.cos(ang), 0.18))
        add_ribbon_blade(bm, uv, pts, hws, sds, thickness=0.028, v_range=(0.0, 0.85))

    # 3 Orbiting high-altitude ember tongues around the upper crown
    for k in range(3):
        base_a = k * (2.0 * math.pi / 3.0) + 1.0
        pts, hws, sds = [], [], []
        for s in range(6):
            u = s / 5.0
            ang = base_a + u * math.radians(52.0)
            rad = 0.92 + 0.16 * u
            z = 1.18 + u * 0.92
            pts.append((math.cos(ang) * rad, math.sin(ang) * rad, z))
            hws.append(0.11 * math.sin(math.pi * (0.1 + 0.85 * u)) + 0.015)
            sds.append((math.cos(ang), math.sin(ang), 0.28))
        add_ribbon_blade(bm, uv, pts, hws, sds, thickness=0.024, v_range=(0.25, 1.0))

    # Anchored subtle inner base collar ring at Z = 0
    collar_xy = [(math.cos(2 * math.pi * i / 18) * 0.50, math.sin(2 * math.pi * i / 18) * 0.50) for i in range(18)]
    collar_z = [0.06 for _ in range(18)]
    add_angular_ring_loop(bm, uv, collar_xy, collar_z, tube_r=0.055, tube_h=0.05, sides=4)

    return finalize_mesh("fire_pillar_crown", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# 4. LIGHTNING BOLT ARC (<= 1,500 tris) — sharp vector zigzag thunderbolt
# ---------------------------------------------------------------------------
def build_lightning_bolt_arc(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # Main 10-elbow sharp crooked lightning bolt along Y in [-1.15, +1.15]
    spine = [
        (0.00, -1.14, 0.00),
        (0.24, -0.82, 0.09),
        (-0.18, -0.56, -0.10),
        (0.30, -0.22, 0.14),
        (-0.26, 0.08, -0.06),
        (0.20, 0.36, 0.12),
        (-0.22, 0.62, -0.08),
        (0.18, 0.86, 0.06),
        (-0.08, 1.04, -0.03),
        (0.00, 1.18, 0.00),
    ]
    radii = [0.038, 0.062, 0.072, 0.082, 0.086, 0.078, 0.066, 0.052, 0.032, 0.012]
    add_faceted_bolt_tube(bm, uv, spine, radii, sides=4)

    # 4 Sharp forked sub-branches shooting off main elbows
    forks = [
        ([(0.24, -0.82, 0.09), (0.52, -0.60, 0.24), (0.44, -0.34, 0.16), (0.68, -0.16, 0.28)], [0.044, 0.034, 0.022, 0.007]),
        ([(-0.18, -0.56, -0.10), (-0.54, -0.30, -0.20), (-0.42, -0.04, -0.14), (-0.66, 0.18, -0.22)], [0.046, 0.032, 0.020, 0.007]),
        ([(0.30, -0.22, 0.14), (0.62, 0.08, -0.06), (0.52, 0.34, 0.08), (0.76, 0.56, -0.04)], [0.048, 0.034, 0.022, 0.007]),
        ([(-0.26, 0.08, -0.06), (-0.58, 0.38, 0.18), (-0.48, 0.66, 0.10), (-0.70, 0.88, 0.22)], [0.044, 0.030, 0.018, 0.006]),
    ]
    for fpts, frad in forks:
        add_faceted_bolt_tube(bm, uv, fpts, frad, sides=4)

    # 2 Detached crystalline electric shards orbiting beside main bolt
    shards = [
        ([(-0.34, -0.78, 0.26), (-0.18, -0.60, 0.30), (-0.30, -0.44, 0.22)], [0.008, 0.028, 0.008]),
        ([(0.36, 0.42, -0.24), (0.24, 0.62, -0.28), (0.34, 0.80, -0.20)], [0.008, 0.026, 0.008]),
    ]
    for spts, srad in shards:
        add_faceted_bolt_tube(bm, uv, spts, srad, sides=4)

    return finalize_mesh("lightning_bolt_arc", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# 5. LIGHTNING IMPACT STAR (<= 2,000 tris) — fractured hexagonal impact frame
# ---------------------------------------------------------------------------
def build_lightning_impact_star(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # Hollow fractured hexagonal core ring (r = 0.34 m)
    hex_xy = [(math.cos(math.radians(k * 60.0)) * 0.34, math.sin(math.radians(k * 60.0)) * 0.34) for k in range(6)]
    hex_z = [0.04 if k % 2 == 0 else -0.04 for k in range(6)]
    add_angular_ring_loop(bm, uv, hex_xy, hex_z, tube_r=0.055, tube_h=0.048, sides=4)

    # 6 Primary fractured zigzag lance bolts radiating every 60 deg to r = 1.48 m
    for k in range(6):
        ang = math.radians(k * 60.0)
        ca, sa = math.cos(ang), math.sin(ang)
        px, py = -sa, ca
        pts = [
            (ca * 0.32, sa * 0.32, 0.00),
            (ca * 0.62 + px * 0.14, sa * 0.62 + py * 0.14, 0.06),
            (ca * 0.90 - px * 0.16, sa * 0.90 - py * 0.16, -0.05),
            (ca * 1.18 + px * 0.11, sa * 1.18 + py * 0.11, 0.08),
            (ca * 1.48, sa * 1.48, 0.00),
        ]
        radii = [0.062, 0.054, 0.044, 0.028, 0.008]
        add_faceted_bolt_tube(bm, uv, pts, radii, sides=4)

    # 6 Secondary crystalline diamond spikes at 30 deg offsets to r = 0.92 m
    for k in range(6):
        ang = math.radians(k * 60.0 + 30.0)
        ca, sa = math.cos(ang), math.sin(ang)
        px, py = -sa, ca
        pts = [
            (ca * 0.30, sa * 0.30, 0.08),
            (ca * 0.56 - px * 0.09, sa * 0.56 - py * 0.09, 0.18),
            (ca * 0.92, sa * 0.92, 0.04),
        ]
        radii = [0.036, 0.046, 0.008]
        add_faceted_bolt_tube(bm, uv, pts, radii, sides=4)

    # 6 Shattered floating outer shards beyond main tips
    for k in range(6):
        ang = math.radians(k * 60.0 + 14.0)
        ca, sa = math.cos(ang), math.sin(ang)
        px, py = -sa, ca
        pts = [
            (ca * 1.24 - px * 0.04, sa * 1.24 - py * 0.04, 0.10),
            (ca * 1.42 + px * 0.04, sa * 1.42 + py * 0.04, 0.14),
            (ca * 1.62, sa * 1.62, 0.06),
        ]
        add_faceted_bolt_tube(bm, uv, pts, [0.008, 0.030, 0.006], sides=4)

    return finalize_mesh("lightning_impact_star", bm, mat, smooth=False)


# ---------------------------------------------------------------------------
# 6. LIGHTNING STATIC RING (<= 2,200 tris) — double angular runic cage
# ---------------------------------------------------------------------------
def build_lightning_static_ring(mat):
    bm = bmesh.new()
    uv = bm.loops.layers.uv.verify()

    # Outer 12-sided beveled angular ring (r = 1.38 m, Z = 0.04 m)
    out_xy = [(math.cos(math.radians(k * 30.0)) * 1.38, math.sin(math.radians(k * 30.0)) * 1.38) for k in range(12)]
    out_z = [0.04 for _ in range(12)]
    add_angular_ring_loop(bm, uv, out_xy, out_z, tube_r=0.062, tube_h=0.055, sides=4)

    # Inner elevated hexagonal ring (r = 0.88 m, Z = 0.26 m, rotated 30 deg)
    in_xy = [(math.cos(math.radians(k * 60.0 + 30.0)) * 0.88, math.sin(math.radians(k * 60.0 + 30.0)) * 0.88) for k in range(6)]
    in_z = [0.26 for _ in range(6)]
    add_angular_ring_loop(bm, uv, in_xy, in_z, tube_r=0.050, tube_h=0.044, sides=4)

    # 6 Outward chevron lightning spikes projecting to r = 1.68 m
    for k in range(6):
        ang = math.radians(k * 60.0)
        ca, sa = math.cos(ang), math.sin(ang)
        px, py = -sa, ca
        left_arm = [
            (ca * 1.34 + px * 0.22, sa * 1.34 + py * 0.22, 0.05),
            (ca * 1.54 + px * 0.08, sa * 1.54 + py * 0.08, 0.14),
            (ca * 1.68, sa * 1.68, 0.06),
        ]
        right_arm = [
            (ca * 1.34 - px * 0.22, sa * 1.34 - py * 0.22, 0.05),
            (ca * 1.54 - px * 0.08, sa * 1.54 - py * 0.08, 0.14),
            (ca * 1.68, sa * 1.68, 0.06),
        ]
        add_faceted_bolt_tube(bm, uv, left_arm, [0.036, 0.032, 0.008], sides=4)
        add_faceted_bolt_tube(bm, uv, right_arm, [0.036, 0.032, 0.008], sides=4)

    # 6 Jagged zigzag arc bridges leaping from inner hexagon to outer dodecagon
    for k in range(6):
        a_in = math.radians(k * 60.0 + 30.0)
        a_out = math.radians(k * 60.0 + 60.0)
        a_mid = (a_in + a_out) * 0.5
        p0 = (math.cos(a_in) * 0.88, math.sin(a_in) * 0.88, 0.26)
        p1 = (math.cos(a_in + 0.12) * 1.06, math.sin(a_in + 0.12) * 1.06, 0.34)
        p2 = (math.cos(a_mid + 0.08) * 1.18, math.sin(a_mid + 0.08) * 1.18, 0.10)
        p3 = (math.cos(a_out - 0.06) * 1.30, math.sin(a_out - 0.06) * 1.30, 0.18)
        p4 = (math.cos(a_out) * 1.38, math.sin(a_out) * 1.38, 0.04)
        add_faceted_bolt_tube(bm, uv, [p0, p1, p2, p3, p4], [0.032, 0.028, 0.026, 0.024, 0.020], sides=4)

    return finalize_mesh("lightning_static_ring", bm, mat, smooth=False)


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
    center = ((max(xs) + min(xs)) * 0.5, (max(ys) + min(ys)) * 0.5, (max(zs) + min(zs)) * 0.5)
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
        "_center": center,
        "_max_extent": max(size_m),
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


def render_mesh_pair(scene, obj, cam_obj, bw_mat, color_mat, view_dir, scale_pad=1.22):
    # Hide every mesh except target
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

    # Exact orthographic fit using projected bounding corners
    inv_rot = quat.inverted()
    max_x, max_y = 0.0, 0.0
    for sx in (-0.5, 0.5):
        for sy in (-0.5, 0.5):
            for sz in (-0.5, 0.5):
                corner = Vector((sx * ext.x, sy * ext.y, sz * ext.z))
                lc = inv_rot @ corner
                max_x = max(max_x, abs(lc.x))
                max_y = max(max_y, abs(lc.y))
    cam_obj.data.type = 'ORTHO'
    cam_obj.data.ortho_scale = max(max_x, max_y) * 2.0 * scale_pad

    # Color stylized render
    obj.data.materials[0] = color_mat
    color_path = os.path.join(TMP_DIR, f"{obj.name}_color.png")
    scene.render.filepath = color_path
    bpy.ops.render.render(write_still=True)

    # Pure B&W silhouette render
    obj.data.materials[0] = bw_mat
    bw_path = os.path.join(TMP_DIR, f"{obj.name}_bw.png")
    scene.render.filepath = bw_path
    bpy.ops.render.render(write_still=True)

    # Restore stylized color material for saved master .blend
    obj.data.materials[0] = color_mat


def main():
    scene = reset_scene()
    mat_fire = build_stylized_vfx_material("Mat_VFX_Fire", "#FF5722", "#FFB74D", "#FFF3C4")
    mat_bolt = build_stylized_vfx_material("Mat_VFX_Lightning", "#7C4DFF", "#5CE1E6", "#FFFFFF")
    mat_bw = build_pure_white_material()

    builders = [
        ("fire_projectile_cone", build_fire_projectile_cone, mat_fire, (-0.75, -0.58, 0.42)),
        ("fire_impact_ring", build_fire_impact_ring, mat_fire, (-0.35, -0.68, 0.85)),
        ("fire_pillar_crown", build_fire_pillar_crown, mat_fire, (-0.72, -0.78, 0.36)),
        ("lightning_bolt_arc", build_lightning_bolt_arc, mat_bolt, (-0.28, -0.30, 0.92)),
        ("lightning_impact_star", build_lightning_impact_star, mat_bolt, (0.0, -0.18, 0.98)),
        ("lightning_static_ring", build_lightning_static_ring, mat_bolt, (-0.30, -0.64, 0.88)),
    ]

    # Create hero camera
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
        print(f"[OK] {name:24s} tris={info['tris']:4d}/{info['budget']:4d}  verts={info['verts']:4d}  ngons={info['ngons']}  fbx={info['fbx_bytes']}B")

    assert total_tris < 12000, f"Total pack tris {total_tris} >= 12000!"
    print(f"=== TOTAL PACK TRIS: {total_tris} / 12000 ===")

    # Render B&W silhouette + Color stylized previews for each mesh
    for obj, mat, view_dir in objs:
        render_mesh_pair(scene, obj, cam_obj, mat_bw, mat, view_dir)

    # Restore all objects visible in grid spacing for master .blend browsing (FBXs already exported at 0,0,0!)
    for idx, (obj, _, _) in enumerate(objs):
        obj.hide_render = False
        row = idx // 3
        col = idx % 3
        obj.location = ((col - 1) * 4.2, 0.0, (0.5 - row) * 3.8)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(BLEND_DIR, "m3_vfx_pack.blend"))

    # Strip internal keys before saving metrics.json
    clean_metrics = [{k: v for k, v in m.items() if not k.startswith("_")} for m in metrics]
    with open(os.path.join(TMP_DIR, "metrics.json"), "w", encoding="utf-8") as f:
        json.dump({"total_tris": total_tris, "pack_budget": 12000, "meshes": clean_metrics}, f, indent=2)
    print("=== M3 VFX PACK COMPLETE ===")


if __name__ == "__main__":
    main()
