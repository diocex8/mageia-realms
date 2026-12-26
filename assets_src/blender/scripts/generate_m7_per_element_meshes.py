"""
Mageia Realms M7 Fase 5B — 3 Missing Per-Element 3D VFX Meshes (Blender 3.6 LTS, < 1,500 tris each):
  1. ice_glacier_monolith.fbx  (IceGlacierMonolith — faceted hexagonal crystal obelisk cluster)
  2. mist_phantom_ring.fbx     (MistPhantomRing — twisted double-ribbon spectral halo ring)
  3. mist_eclipse_shroud.fbx   (MistEclipseShroud — draped ethereal bell-curtain shroud)
All transforms applied, pivot at origin (0, 0, 0), clean UVs for scrolling textures.
"""

import math
import os
import bpy
import bmesh

REPO = r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"
VFX_DIR = os.path.join(REPO, "assets_src", "exports", "vfx")
os.makedirs(VFX_DIR, exist_ok=True)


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


def export_clean(obj, filename, smooth=True):
    bpy.ops.object.select_all(action='DESELECT')
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    for poly in obj.data.polygons:
        poly.use_smooth = smooth
    tris = count_tris(obj)
    assert tris < 1500, f"{filename} exceeded 1500 tris: {tris}"
    assert len(obj.data.uv_layers) > 0, f"{filename} missing UV layer"
    out = os.path.join(VFX_DIR, filename)
    bpy.ops.export_scene.fbx(
        filepath=out, use_selection=True, object_types={'MESH'},
        apply_unit_scale=True, bake_space_transform=True,
        axis_forward='-Z', axis_up='Y',
    )
    print(f"[OK] {filename:28s} tris={tris:4d} has_uv={len(obj.data.uv_layers) > 0} out={out}")


def add_hex_prism_spire(bm, uv_layer, cx, cy, base_r, height, tilt_x, tilt_y, yaw):
    sides = 6
    rot_y, rot_x, rot_z = math.cos(tilt_y), math.cos(tilt_x), math.cos(yaw)
    def xf(lx, ly, lz):
        # Rotate slightly by yaw, then tilt outward
        x1 = lx * rot_z - ly * math.sin(yaw)
        y1 = lx * math.sin(yaw) + ly * rot_z
        x2 = x1 + lz * math.sin(tilt_x)
        y2 = y1 + lz * math.sin(tilt_y)
        z2 = lz * max(0.75, rot_x * rot_y)
        return (cx + x2, cy + y2, z2)

    base, mid, tip_ring = [], [], []
    for s in range(sides):
        ang = (s / sides) * math.tau
        base.append(bm.verts.new(xf(math.cos(ang) * base_r, math.sin(ang) * base_r, 0.0)))
        mid.append(bm.verts.new(xf(math.cos(ang) * base_r * 0.86, math.sin(ang) * base_r * 0.86, height * 0.68)))
        tip_ring.append(bm.verts.new(xf(math.cos(ang) * base_r * 0.25, math.sin(ang) * base_r * 0.25, height * 0.90)))
    apex = bm.verts.new(xf(0.0, 0.0, height))

    for s in range(sides):
        sn = (s + 1) % sides
        u0, u1 = s / sides, (s + 1) / sides
        f1 = bm.faces.new((base[s], base[sn], mid[sn], mid[s]))
        for lp, uv in zip(f1.loops, [(u0, 0.0), (u1, 0.0), (u1, 0.68), (u0, 0.68)]):
            lp[uv_layer].uv = uv
        f2 = bm.faces.new((mid[s], mid[sn], tip_ring[sn], tip_ring[s]))
        for lp, uv in zip(f2.loops, [(u0, 0.68), (u1, 0.68), (u1, 0.90), (u0, 0.90)]):
            lp[uv_layer].uv = uv
        f3 = bm.faces.new((tip_ring[s], tip_ring[sn], apex))
        for lp, uv in zip(f3.loops, [(u0, 0.90), (u1, 0.90), ((u0 + u1) * 0.5, 1.0)]):
            lp[uv_layer].uv = uv


def build_ice_glacier_monolith():
    clear_scene()
    mesh = bpy.data.meshes.new("IceGlacierMonolith")
    obj = bpy.data.objects.new("IceGlacierMonolith", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    # Central towering obelisk + 6 flanking angled crystal shards
    add_hex_prism_spire(bm, uv_layer, 0.0, 0.0, 0.72, 3.6, 0.0, 0.0, 0.2)
    for i in range(6):
        ang = (i / 6.0) * math.tau + 0.35
        dist = 0.85 if i % 2 == 0 else 1.05
        h = 2.15 if i % 2 == 0 else 1.55
        add_hex_prism_spire(
            bm, uv_layer, math.cos(ang) * dist, math.sin(ang) * dist,
            0.42 if i % 2 == 0 else 0.34, h,
            math.cos(ang) * 0.36, math.sin(ang) * 0.36, ang
        )

    bm.to_mesh(mesh)
    bm.free()
    export_clean(obj, "ice_glacier_monolith.fbx", smooth=False)


def add_twisted_ribbon_ring(bm, uv_layer, major_r, width, segs, phase, twist_turns):
    rings = []
    for i in range(segs):
        u = i / segs
        ang = u * math.tau
        tw = u * math.tau * twist_turns + phase
        rad_dir = (math.cos(ang), math.sin(ang), 0.0)
        wave_z = math.sin(u * math.tau * 3.0 + phase) * 0.16
        row = []
        for s in (-0.5, 0.5):
            r = major_r + math.cos(tw) * width * s
            z = math.sin(tw) * width * s + wave_z
            row.append(bm.verts.new((rad_dir[0] * r, rad_dir[1] * r, z)))
        rings.append(row)
    for i in range(segs):
        inext = (i + 1) % segs
        u0, u1 = i / segs, (i + 1) / segs
        f = bm.faces.new((rings[i][0], rings[inext][0], rings[inext][1], rings[i][1]))
        for lp, uv in zip(f.loops, [(u0, 0.0), (u1, 0.0), (u1, 1.0), (u0, 1.0)]):
            lp[uv_layer].uv = uv


def build_mist_phantom_ring():
    clear_scene()
    mesh = bpy.data.meshes.new("MistPhantomRing")
    obj = bpy.data.objects.new("MistPhantomRing", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    add_twisted_ribbon_ring(bm, uv_layer, 1.65, 0.42, 32, 0.0, 2.0)
    add_twisted_ribbon_ring(bm, uv_layer, 1.25, 0.30, 28, math.pi * 0.5, -2.0)

    bm.to_mesh(mesh)
    bm.free()
    export_clean(obj, "mist_phantom_ring.fbx", smooth=True)


def build_mist_eclipse_shroud():
    clear_scene()
    mesh = bpy.data.meshes.new("MistEclipseShroud")
    obj = bpy.data.objects.new("MistEclipseShroud", mesh)
    bpy.context.collection.objects.link(obj)
    bm = bmesh.new()
    uv_layer = bm.loops.layers.uv.new("UVMap")

    segs, stacks = 28, 7
    grid = []
    for st in range(stacks + 1):
        v = st / stacks
        base_r = 2.05 * (1.0 - 0.62 * (v ** 1.15))
        z = v * 2.85
        row = []
        for i in range(segs):
            u = i / segs
            ang = u * math.tau + v * 0.55
            drape = 0.24 * math.sin(ang * 5.0 + v * 2.2) * (1.0 - v * 0.65)
            scallop = -0.22 * abs(math.sin(ang * 4.0)) * (1.0 - v)
            r = base_r + drape
            row.append(bm.verts.new((math.cos(ang) * r, math.sin(ang) * r, z + scallop)))
        grid.append(row)

    for st in range(stacks):
        v0, v1 = st / stacks, (st + 1) / stacks
        for i in range(segs):
            inext = (i + 1) % segs
            u0, u1 = i / segs, (i + 1) / segs
            f = bm.faces.new((grid[st][i], grid[st][inext], grid[st + 1][inext], grid[st + 1][i]))
            for lp, uv in zip(f.loops, [(u0, v0), (u1, v0), (u1, v1), (u0, v1)]):
                lp[uv_layer].uv = uv

    bm.to_mesh(mesh)
    bm.free()
    export_clean(obj, "mist_eclipse_shroud.fbx", smooth=True)


def main():
    build_ice_glacier_monolith()
    build_mist_phantom_ring()
    build_mist_eclipse_shroud()


if __name__ == "__main__":
    main()
