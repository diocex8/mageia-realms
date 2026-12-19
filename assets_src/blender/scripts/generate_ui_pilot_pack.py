"""
Mageia Realms — Blender 3.6 LTS Sculpt-to-2D UI Pilot Pack Generator
Generates:
  1. assets_src/blender/ui/relic_bar_frame.blend  -> assets_src/exports/relic_bar_frame_9slice.png (1024x256 RGBA)
  2. assets_src/blender/ui/relic_slot_frame.blend -> assets_src/exports/relic_slot_frame.png (512x512 RGBA)
  3. assets_src/blender/ui/arcane_loading_rings.blend ->
       assets_src/exports/arcane_loading_ring_outer.png (1024x1024 RGBA, pure #FFFFFF)
       assets_src/exports/arcane_loading_ring_inner.png (1024x1024 RGBA, pure #FFFFFF)

Compatibility rules:
  - Blender 3.6 LTS API (Principled BSDF uses 'Specular' and 'Emission', NOT 4.0+ socket names).
  - Locale-safe (never calls nodes.get("Principled BSDF"); clears and creates nodes by bl_idname).
  - Exact orthographic projection: 1 Blender Unit (BU) = 100 pixels.
"""

import math
import os
import bpy
import bmesh
from mathutils import Vector, Matrix

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
def resolve_repo_root() -> str:
    if "__file__" in globals():
        return os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
    return r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"


REPO_ROOT = resolve_repo_root()
BLEND_DIR = os.path.join(REPO_ROOT, "assets_src", "blender", "ui")
EXPORT_DIR = os.path.join(REPO_ROOT, "assets_src", "exports")
os.makedirs(BLEND_DIR, exist_ok=True)
os.makedirs(EXPORT_DIR, exist_ok=True)

# ---------------------------------------------------------------------------
# Color helpers (ART_DIRECTION.md §5.1)
# ---------------------------------------------------------------------------
def srgb_channel_to_linear(c: float) -> float:
    if c <= 0.04045:
        return c / 12.92
    return ((c + 0.055) / 1.055) ** 2.4


def hex_to_linear_rgba(hex_str: str, alpha: float = 1.0):
    h = hex_str.lstrip("#")
    r = srgb_channel_to_linear(int(h[0:2], 16) / 255.0)
    g = srgb_channel_to_linear(int(h[2:4], 16) / 255.0)
    b = srgb_channel_to_linear(int(h[4:6], 16) / 255.0)
    return (r, g, b, alpha)


OBSIDIAN_MAIN_HEX = "#141924"
OBSIDIAN_EDGE_HEX = "#1F2738"
OBSIDIAN_DEEP_HEX = "#0D1017"
DIVINE_GOLD_HEX = "#D8B25C"
ANTIQUE_GOLD_HEX = "#846630"
RUNIC_CRYSTAL_HEX = "#7EE8FA"

# ---------------------------------------------------------------------------
# Scene helpers
# ---------------------------------------------------------------------------
def reset_scene():
    scene = bpy.context.scene
    # Clear existing objects & orphaned data-blocks WITHOUT read_factory_settings,
    # so running inside live Blender MCP never unloads add-ons or drops the socket.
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
    for world in list(bpy.data.worlds):
        if world != scene.world:
            bpy.data.worlds.remove(world, do_unlink=True)
    scene.world = None
    return scene


def ensure_collection(name: str):
    if name in bpy.data.collections:
        return bpy.data.collections[name]
    col = bpy.data.collections.new(name)
    bpy.context.scene.collection.children.link(col)
    return col


def link_to_collection(obj, col):
    for c in list(obj.users_collection):
        c.objects.unlink(obj)
    col.objects.link(obj)


def setup_ortho_camera(scene, res_x: int, res_y: int, ortho_scale: float):
    cam_data = bpy.data.cameras.new("OrthoCam")
    cam_data.type = 'ORTHO'
    cam_data.sensor_fit = 'HORIZONTAL'
    cam_data.ortho_scale = ortho_scale
    cam_data.clip_start = 0.1
    cam_data.clip_end = 50.0
    cam_obj = bpy.data.objects.new("OrthoCam", cam_data)
    cam_obj.location = (0.0, 0.0, 10.0)
    cam_obj.rotation_euler = (0.0, 0.0, 0.0)
    scene.collection.objects.link(cam_obj)
    scene.camera = cam_obj

    scene.render.resolution_x = res_x
    scene.render.resolution_y = res_y
    scene.render.resolution_percentage = 100
    scene.render.pixel_aspect_x = 1.0
    scene.render.pixel_aspect_y = 1.0
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = 'PNG'
    scene.render.image_settings.color_mode = 'RGBA'
    scene.render.image_settings.color_depth = '8'
    scene.render.image_settings.compression = 15
    return cam_obj


def setup_metal_render_and_world(scene):
    scene.render.engine = 'BLENDER_EEVEE'
    scene.eevee.taa_render_samples = 64
    scene.eevee.use_gtao = True
    scene.eevee.gtao_distance = 0.35
    scene.eevee.gtao_factor = 1.45
    scene.eevee.use_bloom = False
    scene.eevee.use_ssr = False
    scene.eevee.shadow_cube_size = '1024'
    scene.eevee.shadow_cascade_size = '1024'

    scene.view_settings.view_transform = 'Filmic'
    scene.view_settings.look = 'Medium High Contrast'
    scene.view_settings.exposure = 0.45
    scene.view_settings.gamma = 1.0

    # Procedural studio reflection environment (background stays transparent in film)
    world = bpy.data.worlds.new("StudioReflectionWorld")
    scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    nt.nodes.clear()

    tex_coord = nt.nodes.new('ShaderNodeTexCoord')
    sep_xyz = nt.nodes.new('ShaderNodeSeparateXYZ')
    ramp = nt.nodes.new('ShaderNodeValToRGB')
    bg = nt.nodes.new('ShaderNodeBackground')
    out = nt.nodes.new('ShaderNodeOutputWorld')

    tex_coord.location = (-700, 0)
    sep_xyz.location = (-500, 0)
    ramp.location = (-260, 0)
    bg.location = (60, 0)
    out.location = (280, 0)

    elems = ramp.color_ramp.elements
    elems[0].position = 0.08
    elems[0].color = hex_to_linear_rgba("#121722")
    elems[1].position = 0.92
    elems[1].color = hex_to_linear_rgba("#FFF2D6")
    e_mid1 = ramp.color_ramp.elements.new(0.38)
    e_mid1.color = hex_to_linear_rgba("#3B4D6B")
    e_mid2 = ramp.color_ramp.elements.new(0.62)
    e_mid2.color = hex_to_linear_rgba("#9FB3CF")
    e_mid3 = ramp.color_ramp.elements.new(0.78)
    e_mid3.color = hex_to_linear_rgba("#FFE5B4")

    bg.inputs['Strength'].default_value = 2.1

    nt.links.new(tex_coord.outputs['Generated'], sep_xyz.inputs['Vector'])
    nt.links.new(sep_xyz.outputs['Y'], ramp.inputs['Fac'])
    nt.links.new(ramp.outputs['Color'], bg.inputs['Color'])
    nt.links.new(bg.outputs['Background'], out.inputs['Surface'])


def add_area_light(scene, name, location, target, energy, color, size_x, size_y=None):
    ldata = bpy.data.lights.new(name, type='AREA')
    ldata.energy = energy
    ldata.color = color
    if size_y is not None:
        ldata.shape = 'RECTANGLE'
        ldata.size = size_x
        ldata.size_y = size_y
    else:
        ldata.shape = 'SQUARE'
        ldata.size = size_x
    lobj = bpy.data.objects.new(name, ldata)
    lobj.location = location
    direction = Vector(target) - Vector(location)
    lobj.rotation_euler = direction.to_track_quat('-Z', 'Y').to_euler()
    scene.collection.objects.link(lobj)
    return lobj


def setup_studio_lights(scene, scale_factor=1.0):
    # Warm overhead-left key light for rich gold & obsidian bevel highlights
    add_area_light(
        scene, "Key_Warm_TopLeft",
        location=(-2.8 * scale_factor, 3.2 * scale_factor, 5.2 * scale_factor),
        target=(0.0, 0.0, 0.1),
        energy=260.0 * (scale_factor ** 1.6),
        color=(1.0, 0.94, 0.83),
        size_x=6.5 * scale_factor,
        size_y=2.8 * scale_factor,
    )
    # Crisp cool-white rim light on the right to carve beveled edges
    add_area_light(
        scene, "Rim_Cool_Right",
        location=(4.0 * scale_factor, 2.0 * scale_factor, 3.0 * scale_factor),
        target=(0.0, 0.0, 0.1),
        energy=135.0 * (scale_factor ** 1.6),
        color=(0.82, 0.91, 1.0),
        size_x=4.5 * scale_factor,
        size_y=2.4 * scale_factor,
    )
    # Soft warm-balanced bottom bounce fill so lower gold bevels stay luminous Celestial Gold
    add_area_light(
        scene, "Fill_Soft_Bottom",
        location=(0.0, -3.6 * scale_factor, 3.2 * scale_factor),
        target=(0.0, 0.0, 0.05),
        energy=115.0 * (scale_factor ** 1.6),
        color=(0.94, 0.90, 0.82),
        size_x=6.2 * scale_factor,
        size_y=2.4 * scale_factor,
    )
    # Front subtle grazing key for gold spine sparkle
    add_area_light(
        scene, "Glint_Front_Center",
        location=(-0.6 * scale_factor, 1.4 * scale_factor, 4.8 * scale_factor),
        target=(0.0, 0.0, 0.2),
        energy=90.0 * (scale_factor ** 1.6),
        color=(1.0, 0.96, 0.88),
        size_x=1.8 * scale_factor,
        size_y=1.0 * scale_factor,
    )


# ---------------------------------------------------------------------------
# Materials (Blender 3.6 LTS socket names, locale-safe creation)
# ---------------------------------------------------------------------------
def build_metal_materials():
    mats = {}

    # 1. Forged Obsidian Main
    m_obs = bpy.data.materials.new("Mat_Obsidian_Main")
    m_obs.use_nodes = True
    nt = m_obs.node_tree
    nt.nodes.clear()
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    ao = nt.nodes.new('ShaderNodeAmbientOcclusion')
    mix_ao = nt.nodes.new('ShaderNodeMixRGB')
    tc = nt.nodes.new('ShaderNodeTexCoord')
    noise = nt.nodes.new('ShaderNodeTexNoise')
    ramp_r = nt.nodes.new('ShaderNodeMapRange')
    bump = nt.nodes.new('ShaderNodeBump')

    ao.samples = 16
    ao.inputs['Distance'].default_value = 0.24
    ao.inputs['Color'].default_value = hex_to_linear_rgba(OBSIDIAN_MAIN_HEX)

    mix_ao.blend_type = 'MULTIPLY'
    mix_ao.inputs['Fac'].default_value = 0.72
    mix_ao.inputs['Color1'].default_value = hex_to_linear_rgba(OBSIDIAN_EDGE_HEX)

    noise.inputs['Scale'].default_value = 42.0
    noise.inputs['Detail'].default_value = 6.0
    noise.inputs['Roughness'].default_value = 0.55

    ramp_r.inputs['From Min'].default_value = 0.28
    ramp_r.inputs['From Max'].default_value = 0.74
    ramp_r.inputs['To Min'].default_value = 0.26
    ramp_r.inputs['To Max'].default_value = 0.44

    bump.inputs['Strength'].default_value = 0.032
    bump.inputs['Distance'].default_value = 0.006

    bsdf.inputs['Metallic'].default_value = 0.68
    bsdf.inputs['Specular'].default_value = 0.70

    nt.links.new(ao.outputs['AO'], mix_ao.inputs['Color2'])
    nt.links.new(mix_ao.outputs['Color'], bsdf.inputs['Base Color'])
    nt.links.new(tc.outputs['Object'], noise.inputs['Vector'])
    nt.links.new(noise.outputs['Fac'], ramp_r.inputs['Value'])
    nt.links.new(ramp_r.outputs['Result'], bsdf.inputs['Roughness'])
    nt.links.new(noise.outputs['Fac'], bump.inputs['Height'])
    nt.links.new(bump.outputs['Normal'], bsdf.inputs['Normal'])
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
    mats['obsidian'] = m_obs

    # 2. Deep Obsidian Inset Bevel
    m_deep = bpy.data.materials.new("Mat_Obsidian_Deep")
    m_deep.use_nodes = True
    nt = m_deep.node_tree
    nt.nodes.clear()
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf.inputs['Base Color'].default_value = hex_to_linear_rgba(OBSIDIAN_DEEP_HEX)
    bsdf.inputs['Metallic'].default_value = 0.52
    bsdf.inputs['Specular'].default_value = 0.45
    bsdf.inputs['Roughness'].default_value = 0.48
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
    mats['obsidian_deep'] = m_deep

    # 3. Celestial Divine Gold (with AO antique patina in crevices)
    m_gold = bpy.data.materials.new("Mat_Divine_Gold")
    m_gold.use_nodes = True
    nt = m_gold.node_tree
    nt.nodes.clear()
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    ao = nt.nodes.new('ShaderNodeAmbientOcclusion')
    mix_col = nt.nodes.new('ShaderNodeMixRGB')
    tc = nt.nodes.new('ShaderNodeTexCoord')
    noise = nt.nodes.new('ShaderNodeTexNoise')
    ramp_r = nt.nodes.new('ShaderNodeMapRange')
    bump = nt.nodes.new('ShaderNodeBump')

    ao.samples = 16
    ao.inputs['Distance'].default_value = 0.16

    mix_col.blend_type = 'MIX'
    mix_col.inputs['Color1'].default_value = hex_to_linear_rgba(ANTIQUE_GOLD_HEX)
    mix_col.inputs['Color2'].default_value = hex_to_linear_rgba(DIVINE_GOLD_HEX)

    noise.inputs['Scale'].default_value = 55.0
    noise.inputs['Detail'].default_value = 5.0
    noise.inputs['Roughness'].default_value = 0.5

    ramp_r.inputs['From Min'].default_value = 0.25
    ramp_r.inputs['From Max'].default_value = 0.78
    ramp_r.inputs['To Min'].default_value = 0.18
    ramp_r.inputs['To Max'].default_value = 0.30

    bump.inputs['Strength'].default_value = 0.02
    bump.inputs['Distance'].default_value = 0.004

    bsdf.inputs['Metallic'].default_value = 0.90
    bsdf.inputs['Specular'].default_value = 0.85

    nt.links.new(ao.outputs['AO'], mix_col.inputs['Fac'])
    nt.links.new(mix_col.outputs['Color'], bsdf.inputs['Base Color'])
    nt.links.new(tc.outputs['Object'], noise.inputs['Vector'])
    nt.links.new(noise.outputs['Fac'], ramp_r.inputs['Value'])
    nt.links.new(ramp_r.outputs['Result'], bsdf.inputs['Roughness'])
    nt.links.new(noise.outputs['Fac'], bump.inputs['Height'])
    nt.links.new(bump.outputs['Normal'], bsdf.inputs['Normal'])
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
    mats['gold'] = m_gold

    # 4. Antique Dark Gold (25/50/75% tactical notches & recessed channels)
    m_agold = bpy.data.materials.new("Mat_Antique_Gold")
    m_agold.use_nodes = True
    nt = m_agold.node_tree
    nt.nodes.clear()
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf.inputs['Base Color'].default_value = hex_to_linear_rgba(ANTIQUE_GOLD_HEX)
    bsdf.inputs['Metallic'].default_value = 0.84
    bsdf.inputs['Specular'].default_value = 0.75
    bsdf.inputs['Roughness'].default_value = 0.30
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
    mats['antique_gold'] = m_agold

    # 5. Runic Crystal Micro-Accent (#7EE8FA, subtle contained glow)
    m_cry = bpy.data.materials.new("Mat_Runic_Crystal")
    m_cry.use_nodes = True
    nt = m_cry.node_tree
    nt.nodes.clear()
    bsdf = nt.nodes.new('ShaderNodeBsdfPrincipled')
    out = nt.nodes.new('ShaderNodeOutputMaterial')
    bsdf.inputs['Base Color'].default_value = hex_to_linear_rgba(RUNIC_CRYSTAL_HEX)
    bsdf.inputs['Metallic'].default_value = 0.12
    bsdf.inputs['Specular'].default_value = 0.92
    bsdf.inputs['Roughness'].default_value = 0.08
    bsdf.inputs['Emission'].default_value = hex_to_linear_rgba(RUNIC_CRYSTAL_HEX)
    bsdf.inputs['Emission Strength'].default_value = 0.55
    nt.links.new(bsdf.outputs['BSDF'], out.inputs['Surface'])
    mats['crystal'] = m_cry

    return mats


def build_pure_white_material():
    mat = bpy.data.materials.new("Mat_Pure_White_Emit")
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
# BMesh geometry primitives
# ---------------------------------------------------------------------------
def create_mesh_object(name: str, bm: bmesh.types.BMesh, material, col, smooth=False):
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    if smooth:
        for p in mesh.polygons:
            p.use_smooth = True
    obj = bpy.data.objects.new(name, mesh)
    obj.data.materials.append(material)
    link_to_collection(obj, col)
    return obj


def add_profile_extrude_x(bm, x0, x1, yz_profile):
    """Extrude a closed 2D (y, z) polygon profile along X from x0 to x1."""
    v0 = [bm.verts.new((x0, y, z)) for (y, z) in yz_profile]
    v1 = [bm.verts.new((x1, y, z)) for (y, z) in yz_profile]
    n = len(yz_profile)
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([v0[i], v1[i], v1[j], v0[j]])
    bm.faces.new(list(reversed(v0)))
    bm.faces.new(v1)


def ensure_ccw(pts_xy):
    area2 = 0.0
    n = len(pts_xy)
    for i in range(n):
        x0, y0 = pts_xy[i]
        x1, y1 = pts_xy[(i + 1) % n]
        area2 += x0 * y1 - x1 * y0
    return list(reversed(pts_xy)) if area2 < 0 else list(pts_xy)


def add_beveled_polygon_prism(bm, pts_xy, z_bottom, z_top, bevel_inset, bevel_height=None, mirror_x=False, mirror_y=False):
    """Create a crisp 3D beveled flat-top plate from a 2D polygon (auto-oriented CCW)."""
    if bevel_height is None:
        bevel_height = bevel_inset
    pts_xy = ensure_ccw(pts_xy)
    sx_list = [1.0, -1.0] if mirror_x else [1.0]
    sy_list = [1.0, -1.0] if mirror_y else [1.0]

    # Compute centroid for stable inward offset
    cx = sum(p[0] for p in pts_xy) / len(pts_xy)
    cy = sum(p[1] for p in pts_xy) / len(pts_xy)

    # Compute inward normal offset per vertex
    n = len(pts_xy)
    top_pts = []
    for i in range(n):
        p_prev = Vector(pts_xy[(i - 1) % n])
        p_curr = Vector(pts_xy[i])
        p_next = Vector(pts_xy[(i + 1) % n])
        e1 = (p_curr - p_prev).normalized()
        e2 = (p_next - p_curr).normalized()
        n1 = Vector((-e1.y, e1.x))
        n2 = Vector((-e2.y, e2.x))
        bis = n1 + n2
        if bis.length < 1e-5:
            inward = n1
        else:
            bis.normalize()
            denom = max(0.35, bis.dot(n1))
            inward = bis / denom
        # Check orientation relative to centroid
        if (Vector((cx, cy)) - p_curr).dot(inward) < -0.001 and n == 4:
            pass
        tp = p_curr + inward * bevel_inset
        top_pts.append((tp.x, tp.y))

    for sx in sx_list:
        for sy in sy_list:
            flip = (sx * sy) < 0
            vb = [bm.verts.new((sx * x, sy * y, z_bottom)) for (x, y) in pts_xy]
            vm = [bm.verts.new((sx * x, sy * y, z_top - bevel_height)) for (x, y) in pts_xy]
            vt = [bm.verts.new((sx * x, sy * y, z_top)) for (x, y) in top_pts]
            for i in range(n):
                j = (i + 1) % n
                if flip:
                    bm.faces.new([vb[j], vb[i], vm[i], vm[j]])
                    bm.faces.new([vm[j], vm[i], vt[i], vt[j]])
                else:
                    bm.faces.new([vb[i], vb[j], vm[j], vm[i]])
                    bm.faces.new([vm[i], vm[j], vt[j], vt[i]])
            if flip:
                bm.faces.new(list(reversed(vt)))
                bm.faces.new(vb)
            else:
                bm.faces.new(vt)
                bm.faces.new(list(reversed(vb)))


def add_faceted_diamond_gem(bm, cx, cy, rx, ry, z_base, z_peak, mirror_x=False, mirror_y=False):
    """Create a crisp 4-facet rhombic crystal or gold stud."""
    sx_list = [1.0, -1.0] if mirror_x else [1.0]
    sy_list = [1.0, -1.0] if mirror_y else [1.0]
    for sx in sx_list:
        for sy in sy_list:
            v_r = bm.verts.new((sx * (cx + rx), sy * cy, z_base))
            v_t = bm.verts.new((sx * cx, sy * (cy + ry), z_base))
            v_l = bm.verts.new((sx * (cx - rx), sy * cy, z_base))
            v_b = bm.verts.new((sx * cx, sy * (cy - ry), z_base))
            v_p = bm.verts.new((sx * cx, sy * cy, z_peak))
            bm.faces.new([v_r, v_t, v_p])
            bm.faces.new([v_t, v_l, v_p])
            bm.faces.new([v_l, v_b, v_p])
            bm.faces.new([v_b, v_r, v_p])
            bm.faces.new([v_b, v_l, v_t, v_r])


def add_ridged_poly_plate(bm, base_pts, ridge_pts, z_base, z_ridge, mirror_x=False, mirror_y=False):
    """Build a crisp symmetrical 3D ridged armor blade / spearhead."""
    sx_list = [1.0, -1.0] if mirror_x else [1.0]
    sy_list = [1.0, -1.0] if mirror_y else [1.0]
    for sx in sx_list:
        for sy in sy_list:
            vb = [bm.verts.new((sx * x, sy * y, z_base)) for (x, y) in base_pts]
            vr = [bm.verts.new((sx * x, sy * y, z_ridge)) for (x, y) in ridge_pts]
            nb = len(vb)
            nr = len(vr)
            # Connect outer rim to ridge spine cleanly
            if nr == nb:
                for i in range(nb):
                    j = (i + 1) % nb
                    bm.faces.new([vb[i], vb[j], vr[j], vr[i]])
                bm.faces.new(vr)
            elif nr == 2:
                # Triangular fan from ridge segment (vr[0], vr[1])
                bm.faces.new([vb[0], vb[1], vr[1], vr[0]])
                bm.faces.new([vb[1], vb[2], vr[1]])
                bm.faces.new([vb[2], vb[3], vr[0], vr[1]])
                bm.faces.new([vb[3], vb[0], vr[0]])


def add_2d_ring(bm, r_inner, r_outer, segments=220, z=0.0):
    verts_in = []
    verts_out = []
    for i in range(segments):
        ang = (2.0 * math.pi * i) / segments
        ca, sa = math.cos(ang), math.sin(ang)
        verts_in.append(bm.verts.new((ca * r_inner, sa * r_inner, z)))
        verts_out.append(bm.verts.new((ca * r_outer, sa * r_outer, z)))
    for i in range(segments):
        j = (i + 1) % segments
        bm.faces.new([verts_in[i], verts_out[i], verts_out[j], verts_in[j]])


def add_2d_arc(bm, r_inner, r_outer, a_start, a_end, segments=48, z=0.0):
    verts_in = []
    verts_out = []
    for i in range(segments + 1):
        t = i / segments
        ang = a_start + (a_end - a_start) * t
        ca, sa = math.cos(ang), math.sin(ang)
        verts_in.append(bm.verts.new((ca * r_inner, sa * r_inner, z)))
        verts_out.append(bm.verts.new((ca * r_outer, sa * r_outer, z)))
    for i in range(segments):
        bm.faces.new([verts_in[i], verts_out[i], verts_out[i + 1], verts_in[i + 1]])


def add_2d_line(bm, p0, p1, width, z=0.0):
    v0 = Vector(p0)
    v1 = Vector(p1)
    d = v1 - v0
    length = d.length
    if length < 1e-6:
        return
    n = Vector((-d.y / length, d.x / length)) * (width * 0.5)
    va = bm.verts.new((v0.x - n.x, v0.y - n.y, z))
    vb = bm.verts.new((v0.x + n.x, v0.y + n.y, z))
    vc = bm.verts.new((v1.x + n.x, v1.y + n.y, z))
    vd = bm.verts.new((v1.x - n.x, v1.y - n.y, z))
    bm.faces.new([va, vb, vc, vd])


def add_2d_hollow_polygon(bm, pts_outer, width, z=0.0):
    n = len(pts_outer)
    for i in range(n):
        add_2d_line(bm, pts_outer[i], pts_outer[(i + 1) % n], width, z)


def add_2d_filled_poly(bm, pts, z=0.0):
    verts = [bm.verts.new((x, y, z)) for (x, y) in pts]
    bm.faces.new(verts)


def add_2d_hollow_diamond(bm, cx, cy, rx, ry, rot_angle, width, z=0.0):
    ca, sa = math.cos(rot_angle), math.sin(rot_angle)
    local = [(rx, 0.0), (0.0, ry), (-rx, 0.0), (0.0, -ry)]
    pts = [(cx + x * ca - y * sa, cy + x * sa + y * ca) for (x, y) in local]
    add_2d_hollow_polygon(bm, pts, width, z)


def add_2d_circle_outline(bm, cx, cy, radius, width, segments=64, z=0.0):
    r_in = radius - width * 0.5
    r_out = radius + width * 0.5
    v_in = []
    v_out = []
    for i in range(segments):
        ang = (2.0 * math.pi * i) / segments
        ca, sa = math.cos(ang), math.sin(ang)
        v_in.append(bm.verts.new((cx + ca * r_in, cy + sa * r_in, z)))
        v_out.append(bm.verts.new((cx + ca * r_out, cy + sa * r_out, z)))
    for i in range(segments):
        j = (i + 1) % segments
        bm.faces.new([v_in[i], v_out[i], v_out[j], v_in[j]])


def add_2d_crescent(bm, cx, cy, r_outer, r_inner, offset, rot_angle, segments=48, z=0.0):
    """Add a bold vector crescent moon oriented along rot_angle (positive offset cuts the +X inner side)."""
    ca_r, sa_r = math.cos(rot_angle), math.sin(rot_angle)
    d = abs(offset)
    x_int = (d * d + r_outer * r_outer - r_inner * r_inner) / (2.0 * d)
    if x_int * x_int >= r_outer * r_outer - 1e-8:
        return
    a1 = math.acos(max(-1.0, min(1.0, x_int / r_outer)))
    a2 = math.acos(max(-1.0, min(1.0, (x_int - d) / r_inner)))
    pts_out = []
    pts_in = []
    for i in range(segments + 1):
        t = i / segments
        ang1 = a1 + (2.0 * math.pi - 2.0 * a1) * t
        ang2 = a2 + (2.0 * math.pi - 2.0 * a2) * t
        ox = r_outer * math.cos(ang1)
        oy = r_outer * math.sin(ang1)
        ix = d + r_inner * math.cos(ang2)
        iy = r_inner * math.sin(ang2)
        pts_out.append((cx + ox * ca_r - oy * sa_r, cy + ox * sa_r + oy * ca_r))
        pts_in.append((cx + ix * ca_r - iy * sa_r, cy + ix * sa_r + iy * ca_r))
    vo = [bm.verts.new((x, y, z)) for (x, y) in pts_out]
    vi = [bm.verts.new((x, y, z)) for (x, y) in pts_in]
    for i in range(segments):
        bm.faces.new([vo[i], vo[i + 1], vi[i + 1], vi[i]])


# ---------------------------------------------------------------------------
# ASSET 1 (v1.1): Relic Bar Frame 9-Slice (1024 x 256, ortho_scale = 10.24)
# Interior cutout: X in [-3.86, +3.86] (772 px), Y in [-0.46, +0.46] (92 px)
# ZERO baked divider notches (ticks exported separately as relic_bar_divider_tick.png)
# Compact finials <= 14% per side (x in [18..140] and [884..1006])
# Recommended SliceCenter: Rect.new(142, 84, 882, 172)
# ---------------------------------------------------------------------------
def build_relic_bar_frame():
    scene = reset_scene()
    bpy.context.preferences.filepaths.save_version = 0
    setup_metal_render_and_world(scene)
    setup_ortho_camera(scene, 1024, 256, 10.24)
    setup_studio_lights(scene, scale_factor=1.0)
    mats = build_metal_materials()
    col = ensure_collection("RelicBarFrame")

    # 1. Sleeker Forged Obsidian Main Rails (straight uniform region X in [-3.92, +3.92])
    bm_obs = bmesh.new()
    top_profile = [
        (0.47, 0.00),
        (0.71, 0.00),
        (0.71, 0.13),
        (0.66, 0.21),
        (0.605, 0.21),
        (0.585, 0.17),  # recessed Art-Deco channel
        (0.565, 0.17),
        (0.545, 0.21),
        (0.51, 0.21),
        (0.47, 0.14),
    ]
    bot_profile = [(-y, z) for (y, z) in reversed(top_profile)]
    add_profile_extrude_x(bm_obs, -3.92, 3.92, top_profile)
    add_profile_extrude_x(bm_obs, -3.92, 3.92, bot_profile)

    # Compact sculpted shoulder guards framing cutout ends (|X| in [3.74..4.40], |Y| <= 0.82)
    shoulder_upper = [
        (3.74, 0.44),
        (3.98, 0.44),
        (4.30, 0.62),
        (4.42, 0.74),
        (4.16, 0.83),
        (3.86, 0.79),
        (3.72, 0.70),
    ]
    add_beveled_polygon_prism(bm_obs, shoulder_upper, -0.02, 0.23, bevel_inset=0.045, bevel_height=0.07, mirror_x=True, mirror_y=True)

    # Compact side collar housing behind the gem & spearhead base (|X| in [3.86..4.44])
    collar_plate = [
        (3.86, -0.46),
        (4.34, -0.46),
        (4.50, -0.24),
        (4.50, 0.24),
        (4.34, 0.46),
        (3.86, 0.46),
    ]
    add_beveled_polygon_prism(bm_obs, collar_plate, -0.02, 0.21, bevel_inset=0.05, bevel_height=0.075, mirror_x=True, mirror_y=False)

    # Compact Spearhead Finial extending cleanly to X = ±4.94 (18px safe margin, <=13.7% per side)
    spear_base = [
        (4.32, -0.28),
        (4.94, 0.00),
        (4.32, 0.28),
        (4.18, 0.00),
    ]
    spear_ridge = [(4.28, 0.00), (4.90, 0.00)]
    add_ridged_poly_plate(bm_obs, spear_base, spear_ridge, -0.02, 0.24, mirror_x=True, mirror_y=False)

    # Swept subtle upper/lower rune blades flanking the spearhead
    wing_blade = [
        (4.10, 0.22),
        (4.56, 0.26),
        (4.74, 0.48),
        (4.36, 0.44),
    ]
    add_beveled_polygon_prism(bm_obs, wing_blade, -0.03, 0.15, bevel_inset=0.03, bevel_height=0.045, mirror_x=True, mirror_y=True)

    create_mesh_object("Bar_Obsidian_Body", bm_obs, mats['obsidian'], col)

    # 2. Deep Obsidian Inset Bevel around transparent cutout [-3.86, 3.86] x [-0.46, 0.46]
    bm_deep = bmesh.new()
    top_inset = [(0.46, -0.05), (0.52, -0.05), (0.52, 0.14), (0.46, 0.07)]
    bot_inset = [(-y, z) for (y, z) in reversed(top_inset)]
    add_profile_extrude_x(bm_deep, -3.86, 3.86, top_inset)
    add_profile_extrude_x(bm_deep, -3.86, 3.86, bot_inset)
    for sx in (-1.0, 1.0):
        xi = sx * 3.86
        xo = sx * 3.94
        v_in_b_bot = bm_deep.verts.new((xi, -0.46, -0.05))
        v_in_b_top = bm_deep.verts.new((xi, -0.46, 0.08))
        v_in_t_bot = bm_deep.verts.new((xi, 0.46, -0.05))
        v_in_t_top = bm_deep.verts.new((xi, 0.46, 0.08))
        v_ou_b_top = bm_deep.verts.new((xo, -0.52, 0.16))
        v_ou_t_top = bm_deep.verts.new((xo, 0.52, 0.16))
        if sx > 0:
            bm_deep.faces.new([v_in_b_top, v_in_t_top, v_ou_t_top, v_ou_b_top])
            bm_deep.faces.new([v_in_b_bot, v_in_t_bot, v_in_t_top, v_in_b_top])
        else:
            bm_deep.faces.new([v_in_t_top, v_in_b_top, v_ou_b_top, v_ou_t_top])
            bm_deep.faces.new([v_in_t_bot, v_in_b_bot, v_in_b_top, v_in_t_top])
    create_mesh_object("Bar_Obsidian_Inset", bm_deep, mats['obsidian_deep'], col)

    # 3. Celestial Divine Gold Filigree & Sculpted Compact Finial Trim
    bm_gold = bmesh.new()
    gold_outer_top = [(0.675, 0.15), (0.735, 0.15), (0.725, 0.24), (0.69, 0.248)]
    gold_inner_top = [(0.468, 0.12), (0.518, 0.12), (0.51, 0.225), (0.476, 0.22)]
    add_profile_extrude_x(bm_gold, -3.90, 3.90, gold_outer_top)
    add_profile_extrude_x(bm_gold, -3.90, 3.90, gold_inner_top)
    add_profile_extrude_x(bm_gold, -3.90, 3.90, [(-y, z) for (y, z) in reversed(gold_outer_top)])
    add_profile_extrude_x(bm_gold, -3.90, 3.90, [(-y, z) for (y, z) in reversed(gold_inner_top)])

    # Fine center thread inside recessed obsidian groove
    thread_top = [(0.568, 0.165), (0.582, 0.165), (0.579, 0.195), (0.571, 0.195)]
    add_profile_extrude_x(bm_gold, -3.90, 3.90, thread_top)
    add_profile_extrude_x(bm_gold, -3.90, 3.90, [(-y, z) for (y, z) in reversed(thread_top)])

    # Compact Art-Deco clamp brackets at cutout ends (|X| in [3.74..3.94])
    clamp_pts = [
        (3.74, 0.44),
        (3.92, 0.44),
        (3.95, 0.78),
        (3.83, 0.81),
        (3.72, 0.71),
    ]
    add_beveled_polygon_prism(bm_gold, clamp_pts, 0.08, 0.275, bevel_inset=0.02, bevel_height=0.035, mirror_x=True, mirror_y=True)

    # Vertical gold inner framing bars sealing exact X = ±3.86 cutout edge
    end_cap = [
        (3.86, -0.49),
        (3.95, -0.49),
        (3.95, 0.49),
        (3.86, 0.49),
    ]
    add_beveled_polygon_prism(bm_gold, end_cap, 0.06, 0.265, bevel_inset=0.018, bevel_height=0.03, mirror_x=True, mirror_y=False)

    # Sleek golden shoulder crests (peak at |Y| = 0.85, crisp silhouette)
    wing_gold_trim = [
        (3.92, 0.75),
        (4.18, 0.85),
        (4.46, 0.72),
        (4.36, 0.65),
        (4.16, 0.75),
        (3.94, 0.69),
    ]
    add_beveled_polygon_prism(bm_gold, wing_gold_trim, 0.13, 0.285, bevel_inset=0.016, bevel_height=0.03, mirror_x=True, mirror_y=True)

    # Fine golden chevron wing accents
    chevron_pts = [
        (4.30, 0.19),
        (4.62, 0.25),
        (4.78, 0.46),
        (4.67, 0.43),
        (4.53, 0.29),
        (4.32, 0.25),
    ]
    add_beveled_polygon_prism(bm_gold, chevron_pts, 0.08, 0.21, bevel_inset=0.012, bevel_height=0.025, mirror_x=True, mirror_y=True)

    # Golden spearhead central spine rib
    spine_base = [
        (4.36, -0.09),
        (4.92, 0.00),
        (4.36, 0.09),
        (4.28, 0.00),
    ]
    spine_ridge = [(4.32, 0.00), (4.88, 0.00)]
    add_ridged_poly_plate(bm_gold, spine_base, spine_ridge, 0.13, 0.295, mirror_x=True, mirror_y=False)

    # Raised golden diamond bezel framing micro-gem at (X = ±4.16, Y = 0)
    bezel_pts = [
        (3.99, 0.00),
        (4.16, 0.23),
        (4.33, 0.00),
        (4.16, -0.23),
    ]
    add_beveled_polygon_prism(bm_gold, bezel_pts, 0.11, 0.28, bevel_inset=0.025, bevel_height=0.04, mirror_x=True, mirror_y=False)

    add_faceted_diamond_gem(bm_gold, 4.00, 0.58, 0.044, 0.06, 0.20, 0.285, mirror_x=True, mirror_y=True)
    create_mesh_object("Bar_Divine_Gold_Trim", bm_gold, mats['gold'], col)

    # 4. Runic Crystal Micro-Gems (#7EE8FA — contained accent)
    bm_cry = bmesh.new()
    add_faceted_diamond_gem(bm_cry, 4.16, 0.00, 0.095, 0.145, 0.25, 0.34, mirror_x=True, mirror_y=False)
    create_mesh_object("Bar_Runic_Crystal_Gems", bm_cry, mats['crystal'], col)

    # NO baked divider notches inside SliceCenter! Exported separately as relic_bar_divider_tick.png.
    blend_path = os.path.join(BLEND_DIR, "relic_bar_frame.blend")
    png_path = os.path.join(EXPORT_DIR, "relic_bar_frame_9slice.png")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    scene.render.filepath = png_path
    bpy.ops.render.render(write_still=True)
    print(f"[OK] Saved {blend_path} -> {png_path}")


# ---------------------------------------------------------------------------
# ASSET 1B (v1.1): Independent Tactical Divider Tick (32 x 128, ortho_scale = 0.32)
# Placed in Roblox via UDim2.fromScale(0.25 / 0.50 / 0.75, 0.5) so thickness never stretches
# ---------------------------------------------------------------------------
def build_relic_bar_divider_tick():
    scene = reset_scene()
    bpy.context.preferences.filepaths.save_version = 0
    setup_metal_render_and_world(scene)
    setup_ortho_camera(scene, 32, 128, 0.32)
    setup_studio_lights(scene, scale_factor=0.35)
    mats = build_metal_materials()
    col = ensure_collection("RelicBarDividerTick")

    # Subtle obsidian recessed backing spine
    bm_obs = bmesh.new()
    spine_pts = [(-0.032, -0.56), (0.032, -0.56), (0.032, 0.56), (-0.032, 0.56)]
    add_beveled_polygon_prism(bm_obs, spine_pts, -0.02, 0.13, bevel_inset=0.008, bevel_height=0.025)
    create_mesh_object("Tick_Obsidian_Backing", bm_obs, mats['obsidian_deep'], col)

    # Forged antique-gold vertical rod
    bm_agold = bmesh.new()
    rod_pts = [(-0.020, -0.54), (0.020, -0.54), (0.020, 0.54), (-0.020, 0.54)]
    add_beveled_polygon_prism(bm_agold, rod_pts, 0.06, 0.22, bevel_inset=0.006, bevel_height=0.03)
    create_mesh_object("Tick_Antique_Gold_Rod", bm_agold, mats['antique_gold'], col)

    # Divine gold sculpted chevron teeth (top & bottom) + delicate center diamond
    bm_gold = bmesh.new()
    for sy in (-1.0, 1.0):
        tooth_pts = [
            (-0.105, sy * 0.58),
            (0.105, sy * 0.58),
            (0.0, sy * 0.39),
        ]
        add_beveled_polygon_prism(bm_gold, tooth_pts, 0.10, 0.285, bevel_inset=0.016, bevel_height=0.035)
    add_faceted_diamond_gem(bm_gold, 0.0, 0.0, 0.048, 0.082, 0.14, 0.295)
    create_mesh_object("Tick_Divine_Gold_Accent", bm_gold, mats['gold'], col)

    blend_path = os.path.join(BLEND_DIR, "relic_bar_divider_tick.blend")
    png_path = os.path.join(EXPORT_DIR, "relic_bar_divider_tick.png")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    scene.render.filepath = png_path
    bpy.ops.render.render(write_still=True)
    print(f"[OK] Saved {blend_path} -> {png_path}")


# ---------------------------------------------------------------------------
# ASSET 1C (v1.1): Sculpted Octagonal Astrolabe Crest Medallion (256 x 256, ortho_scale = 2.56)
# Hollow octagonal window r_in = 0.70 BU (140 px clear diameter for active element glyph)
# ---------------------------------------------------------------------------
def make_octagon_pts(radius: float, angle_offset_deg: float = 22.5):
    pts = []
    for i in range(8):
        ang = math.radians(i * 45.0 + angle_offset_deg)
        pts.append((math.cos(ang) * radius, math.sin(ang) * radius))
    return pts


def add_octagonal_beveled_ring(bm, r_in, r_out, z_bot, z_mid, z_top, b_in, b_out):
    p_ib = make_octagon_pts(r_in)
    p_il = make_octagon_pts(r_in + b_in)
    p_ol = make_octagon_pts(r_out - b_out)
    p_ob = make_octagon_pts(r_out)
    rings = [
        (p_ib, z_bot),
        (p_ib, z_mid),
        (p_il, z_top),
        (p_ol, z_top),
        (p_ob, z_mid),
        (p_ob, z_bot),
    ]
    n = 8
    v_rings = [[bm.verts.new((x, y, z)) for (x, y) in pts] for (pts, z) in rings]
    nr = len(v_rings)
    for k in range(nr):
        r0 = v_rings[k]
        r1 = v_rings[(k + 1) % nr]
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new([r0[i], r1[i], r1[j], r0[j]])


def build_relic_crest_medallion():
    scene = reset_scene()
    bpy.context.preferences.filepaths.save_version = 0
    setup_metal_render_and_world(scene)
    setup_ortho_camera(scene, 256, 256, 2.56)
    setup_studio_lights(scene, scale_factor=0.52)
    mats = build_metal_materials()
    col = ensure_collection("RelicCrestMedallion")

    # 1. Forged Obsidian Octagonal Body
    bm_obs = bmesh.new()
    add_octagonal_beveled_ring(
        bm_obs,
        r_in=0.75, r_out=1.01,
        z_bot=0.00, z_mid=0.14, z_top=0.23,
        b_in=0.045, b_out=0.055,
    )
    # 4 cardinal obsidian spear bases peeking behind the gold prongs
    for i in range(4):
        ang = math.radians(i * 90.0)
        ca, sa = math.cos(ang), math.sin(ang)
        px, py = -sa, ca
        pts = [
            (ca * 0.90 + px * 0.16, sa * 0.90 + py * 0.16),
            (ca * 1.18, sa * 1.18),
            (ca * 0.90 - px * 0.16, sa * 0.90 - py * 0.16),
            (ca * 0.80, sa * 0.80),
        ]
        add_beveled_polygon_prism(bm_obs, pts, -0.02, 0.21, bevel_inset=0.022, bevel_height=0.05)
    create_mesh_object("Medallion_Obsidian_Body", bm_obs, mats['obsidian'], col)

    # 2. Deep Obsidian Inset Bevel around hollow center window (r_in = 0.70 BU)
    bm_deep = bmesh.new()
    add_octagonal_beveled_ring(
        bm_deep,
        r_in=0.70, r_out=0.77,
        z_bot=-0.05, z_mid=0.06, z_top=0.14,
        b_in=0.032, b_out=0.01,
    )
    create_mesh_object("Medallion_Obsidian_Inset", bm_deep, mats['obsidian_deep'], col)

    # 3. Antique gold recessed groove ring
    bm_agold = bmesh.new()
    add_octagonal_beveled_ring(
        bm_agold,
        r_in=0.865, r_out=0.905,
        z_bot=0.19, z_mid=0.228, z_top=0.24,
        b_in=0.008, b_out=0.008,
    )
    create_mesh_object("Medallion_Antique_Groove", bm_agold, mats['antique_gold'], col)

    # 4. Celestial Divine Gold rims, cardinal astrolabe prongs & diagonal clasps
    bm_gold = bmesh.new()
    add_octagonal_beveled_ring(
        bm_gold,
        r_in=0.985, r_out=1.045,
        z_bot=0.10, z_mid=0.19, z_top=0.26,
        b_in=0.014, b_out=0.014,
    )
    add_octagonal_beveled_ring(
        bm_gold,
        r_in=0.73, r_out=0.785,
        z_bot=0.09, z_mid=0.18, z_top=0.245,
        b_in=0.012, b_out=0.012,
    )
    # 4 Cardinal sculpted gold diamond finials & bezels (tip at r = 1.20 BU -> 8px safe margin)
    for i in range(4):
        ang = math.radians(i * 90.0)
        ca, sa = math.cos(ang), math.sin(ang)
        px, py = -sa, ca
        fin_pts = [
            (ca * 0.80 + px * 0.135, sa * 0.80 + py * 0.135),
            (ca * 1.20, sa * 1.20),
            (ca * 0.80 - px * 0.135, sa * 0.80 - py * 0.135),
            (ca * 0.72, sa * 0.72),
        ]
        add_beveled_polygon_prism(bm_gold, fin_pts, 0.11, 0.30, bevel_inset=0.025, bevel_height=0.05)

    # 4 Diagonal sculpted gold corner clasps (45, 135, 225, 315 deg)
    for i in range(4):
        ang = math.radians(i * 90.0 + 45.0)
        ca, sa = math.cos(ang), math.sin(ang)
        px, py = -sa, ca
        clasp_pts = [
            (ca * 0.88 + px * 0.085, sa * 0.88 + py * 0.085),
            (ca * 1.07 + px * 0.045, sa * 1.07 + py * 0.045),
            (ca * 1.11, sa * 1.11),
            (ca * 1.07 - px * 0.045, sa * 1.07 - py * 0.045),
            (ca * 0.88 - px * 0.085, sa * 0.88 - py * 0.085),
        ]
        add_beveled_polygon_prism(bm_gold, clasp_pts, 0.12, 0.285, bevel_inset=0.018, bevel_height=0.04)

    create_mesh_object("Medallion_Divine_Gold_Trim", bm_gold, mats['gold'], col)

    # 5. 4 Micro Runic Crystal gems seated on the 4 cardinal prongs
    bm_cry = bmesh.new()
    for i in range(4):
        ang = math.radians(i * 90.0)
        cx, cy = math.cos(ang) * 0.94, math.sin(ang) * 0.94
        add_faceted_diamond_gem(bm_cry, cx, cy, 0.058, 0.058, 0.25, 0.36)
    create_mesh_object("Medallion_Runic_Crystal_Gems", bm_cry, mats['crystal'], col)

    blend_path = os.path.join(BLEND_DIR, "relic_crest_medallion.blend")
    png_path = os.path.join(EXPORT_DIR, "relic_crest_medallion.png")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    scene.render.filepath = png_path
    bpy.ops.render.render(write_still=True)
    print(f"[OK] Saved {blend_path} -> {png_path}")


# ---------------------------------------------------------------------------
# ASSET 2: Relic Slot Frame 1:1 (512 x 512, ortho_scale = 5.12)
# Interior cutout: chamfered square inside X,Y in [-1.72, +1.72] (344x344 px)
# ---------------------------------------------------------------------------
def make_chamfered_square_pts(half: float, chamfer: float):
    h = half
    c = chamfer
    return [
        (h - c, -h),
        (h, -h + c),
        (h, h - c),
        (h - c, h),
        (-h + c, h),
        (-h, h - c),
        (-h, -h + c),
        (-h + c, -h),
    ]


def add_frame_ring_3d(bm, outer_pts, inner_pts, z_bottom, z_top):
    """Build a closed 3D ring connecting matching outer and inner polygon loops (CCW)."""
    n = len(outer_pts)
    v_ob = [bm.verts.new((x, y, z_bottom)) for (x, y) in outer_pts]
    v_ot = [bm.verts.new((x, y, z_top)) for (x, y) in outer_pts]
    v_ib = [bm.verts.new((x, y, z_bottom)) for (x, y) in inner_pts]
    v_it = [bm.verts.new((x, y, z_top)) for (x, y) in inner_pts]
    for i in range(n):
        j = (i + 1) % n
        bm.faces.new([v_ob[i], v_ob[j], v_ot[j], v_ot[i]])  # outer wall
        bm.faces.new([v_it[i], v_it[j], v_ib[j], v_ib[i]])  # inner wall
        bm.faces.new([v_ot[i], v_ot[j], v_it[j], v_it[i]])  # top face
        bm.faces.new([v_ib[i], v_ib[j], v_ob[j], v_ob[i]])  # bottom face


def add_beveled_frame_ring_3d(bm, r_in, r_out, ch_in, ch_out, z_bot, z_mid, z_top, b_in, b_out):
    """Build a sculpted chamfered-square metal frame with crisp top inner & outer bevels."""
    # Order rings radially from inner bottom -> inner top -> outer top -> outer bottom
    p_in_bot = make_chamfered_square_pts(r_in, ch_in)
    p_in_lip = make_chamfered_square_pts(r_in + b_in, ch_in + b_in * 0.65)
    p_out_lip = make_chamfered_square_pts(r_out - b_out, ch_out + b_out * 0.65)
    p_out_bot = make_chamfered_square_pts(r_out, ch_out)

    rings = [
        (p_in_bot, z_bot),
        (p_in_bot, z_mid),
        (p_in_lip, z_top),
        (p_out_lip, z_top),
        (p_out_bot, z_mid),
        (p_out_bot, z_bot),
    ]
    n = len(p_in_bot)
    v_rings = [[bm.verts.new((x, y, z)) for (x, y) in pts] for (pts, z) in rings]
    nr = len(v_rings)
    for k in range(nr):
        r0 = v_rings[k]
        r1 = v_rings[(k + 1) % nr]
        for i in range(n):
            j = (i + 1) % n
            bm.faces.new([r0[i], r1[i], r1[j], r0[j]])


def build_relic_slot_frame():
    scene = reset_scene()
    setup_metal_render_and_world(scene)
    setup_ortho_camera(scene, 512, 512, 5.12)
    setup_studio_lights(scene, scale_factor=0.68)
    mats = build_metal_materials()
    col = ensure_collection("RelicSlotFrame")

    # 1. Main sculpted Obsidian frame (cutout inner edge = 1.72, outer edge = 2.14)
    bm_obs = bmesh.new()
    add_beveled_frame_ring_3d(
        bm_obs,
        r_in=1.74, r_out=2.14,
        ch_in=0.14, ch_out=0.22,
        z_bot=0.00, z_mid=0.13, z_top=0.22,
        b_in=0.055, b_out=0.065,
    )
    create_mesh_object("Slot_Obsidian_Frame", bm_obs, mats['obsidian'], col)

    # 2. Deep Obsidian Inset Bevel around cutout [1.70, 1.78]
    bm_deep = bmesh.new()
    add_beveled_frame_ring_3d(
        bm_deep,
        r_in=1.70, r_out=1.78,
        ch_in=0.13, ch_out=0.14,
        z_bot=-0.05, z_mid=0.05, z_top=0.13,
        b_in=0.035, b_out=0.01,
    )
    create_mesh_object("Slot_Obsidian_Inset", bm_deep, mats['obsidian_deep'], col)

    # 3. Celestial Divine Gold perimeter filigree rings (inner & outer)
    bm_gold = bmesh.new()
    # Outer crisp gold bezel line
    add_beveled_frame_ring_3d(
        bm_gold,
        r_in=2.09, r_out=2.17,
        ch_in=0.21, ch_out=0.23,
        z_bot=0.10, z_mid=0.19, z_top=0.255,
        b_in=0.016, b_out=0.016,
    )
    # Inner gold lip line framing the transparent icon window
    add_beveled_frame_ring_3d(
        bm_gold,
        r_in=1.725, r_out=1.79,
        ch_in=0.135, ch_out=0.145,
        z_bot=0.09, z_mid=0.175, z_top=0.24,
        b_in=0.014, b_out=0.014,
    )

    # Subtle antique-gold groove thread centered on the straight obsidian rail
    bm_agold = bmesh.new()
    add_beveled_frame_ring_3d(
        bm_agold,
        r_in=1.93, r_out=1.965,
        ch_in=0.17, ch_out=0.18,
        z_bot=0.19, z_mid=0.225, z_top=0.235,
        b_in=0.006, b_out=0.006,
    )
    create_mesh_object("Slot_Antique_Gold_Channel", bm_agold, mats['antique_gold'], col)

    # 4 Sculpted Art-Deco Corner Brackets + Protruding Golden Diamonds (all 4 quadrants)
    # Straight mid segments [-1.32, +1.32] remain untouched for clean 9-Slice stretching.
    arm_h = [
        (1.36, 1.72),
        (1.94, 1.72),
        (1.94, 2.20),
        (1.66, 2.20),
        (1.60, 2.02),
        (1.36, 2.02),
    ]
    arm_v = [(y, x) for (x, y) in reversed(arm_h)]
    add_beveled_polygon_prism(bm_gold, arm_h, 0.08, 0.28, bevel_inset=0.025, bevel_height=0.04, mirror_x=True, mirror_y=True)
    add_beveled_polygon_prism(bm_gold, arm_v, 0.08, 0.28, bevel_inset=0.025, bevel_height=0.04, mirror_x=True, mirror_y=True)

    # Protruding faceted gold corner diamond clasp (peak tip reaches 2.34 BU -> 22px safe margin)
    corner_dia = [
        (1.66, 2.00),
        (2.00, 2.34),
        (2.34, 2.00),
        (2.00, 1.66),
    ]
    add_beveled_polygon_prism(bm_gold, corner_dia, 0.06, 0.305, bevel_inset=0.055, bevel_height=0.065, mirror_x=True, mirror_y=True)

    # Inner diamond cradle frame at corner
    add_faceted_diamond_gem(bm_gold, 2.00, 2.00, 0.21, 0.21, 0.22, 0.33, mirror_x=True, mirror_y=True)
    create_mesh_object("Slot_Divine_Gold_Trim", bm_gold, mats['gold'], col)

    # 4 Micro Runic Crystal corner gems (#7EE8FA — contained accent)
    bm_cry = bmesh.new()
    add_faceted_diamond_gem(bm_cry, 2.00, 2.00, 0.115, 0.115, 0.27, 0.37, mirror_x=True, mirror_y=True)
    create_mesh_object("Slot_Runic_Crystal_Gems", bm_cry, mats['crystal'], col)

    blend_path = os.path.join(BLEND_DIR, "relic_slot_frame.blend")
    png_path = os.path.join(EXPORT_DIR, "relic_slot_frame.png")
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)
    scene.render.filepath = png_path
    bpy.ops.render.render(write_still=True)
    print(f"[OK] Saved {blend_path} -> {png_path}")


# ---------------------------------------------------------------------------
# ASSETS 3 & 4: Arcane Loading Rings Outer & Inner (1024 x 1024, pure #FFFFFF)
# ---------------------------------------------------------------------------
def build_arcane_loading_rings():
    scene = reset_scene()
    scene.render.engine = 'BLENDER_EEVEE'
    scene.eevee.taa_render_samples = 64
    scene.eevee.use_bloom = False
    scene.eevee.use_gtao = False

    # CRITICAL: Standard transform with 0 exposure so pure emission outputs exact #FFFFFF
    scene.view_settings.view_transform = 'Standard'
    scene.view_settings.look = 'None'
    scene.view_settings.exposure = 0.0
    scene.view_settings.gamma = 1.0

    setup_ortho_camera(scene, 1024, 1024, 10.24)
    white_mat = build_pure_white_material()

    col_outer = ensure_collection("Ring_Outer")
    col_inner = ensure_collection("Ring_Inner")

    # -------- OUTER RING (r in [3.62, 4.94], hollow center r < 3.45) --------
    bm_out = bmesh.new()
    # Concentric primary & fine astrolabe rings
    add_2d_ring(bm_out, 4.72 - 0.026, 4.72 + 0.026, 256, z=0.001)
    add_2d_ring(bm_out, 4.54 - 0.010, 4.54 + 0.010, 256, z=0.002)
    add_2d_ring(bm_out, 3.86 - 0.021, 3.86 + 0.021, 256, z=0.003)
    add_2d_ring(bm_out, 3.70 - 0.009, 3.70 + 0.009, 256, z=0.004)

    # 64 precision astrolabe tick marks between r=3.70 and r=3.86
    for i in range(64):
        ang = (2.0 * math.pi * i) / 64.0
        ca, sa = math.cos(ang), math.sin(ang)
        is_major = (i % 8 == 0)
        is_mid = (i % 4 == 0)
        r0 = 3.63 if is_major else (3.68 if is_mid else 3.71)
        r1 = 3.93 if is_major else (3.88 if is_mid else 3.85)
        w = 0.026 if is_major else (0.016 if is_mid else 0.010)
        add_2d_line(bm_out, (ca * r0, sa * r0), (ca * r1, sa * r1), w, z=0.005)

    # 8 Celestial Compass Spear Points (4 cardinal up to r=4.96, 4 intercardinal up to r=4.84)
    for i in range(8):
        ang = (math.pi * 0.25) * i
        is_card = (i % 2 == 0)
        r_tip = 4.96 if is_card else 4.84
        r_base = 4.54
        hw = 0.14 if is_card else 0.095
        ca, sa = math.cos(ang), math.sin(ang)
        px, py = -sa, ca
        tip = (ca * r_tip, sa * r_tip)
        left = (ca * r_base + px * hw, sa * r_base + py * hw)
        right = (ca * r_base - px * hw, sa * r_base - py * hw)
        base_in = (ca * (r_base - 0.06), sa * (r_base - 0.06))
        # Crisp hollow spear contour + central spine line
        add_2d_hollow_polygon(bm_out, [left, tip, right, base_in], 0.022 if is_card else 0.018, z=0.006 + i * 0.0005)
        add_2d_line(bm_out, (ca * r_base, sa * r_base), tip, 0.014, z=0.011 + i * 0.0005)

    # 4 Cardinal double-ring medallions centered on r=4.20 + connecting dashed arc
    for i in range(4):
        ang = (math.pi * 0.5) * i
        cx, cy = math.cos(ang) * 4.20, math.sin(ang) * 4.20
        add_2d_circle_outline(bm_out, cx, cy, 0.25, 0.024, 64, z=0.016)
        add_2d_circle_outline(bm_out, cx, cy, 0.18, 0.012, 48, z=0.017)
        add_2d_hollow_diamond(bm_out, cx, cy, 0.13, 0.13, ang, 0.016, z=0.018)
        # Fine outer connecting arc bridging adjacent medallions
        add_2d_arc(bm_out, 4.192, 4.208, ang + 0.095, ang + math.pi * 0.5 - 0.095, 48, z=0.015)

    # 16 Abstract Sacred Runic Glyphs evenly spaced between r=3.95 and r=4.44 (NO text/letters)
    for i in range(16):
        ang = (2.0 * math.pi * i) / 16.0
        if i % 4 == 0:
            continue  # reserve cardinal slots for medallions
        ca, sa = math.cos(ang), math.sin(ang)
        cx, cy = ca * 4.20, sa * 4.20
        glyph_type = i % 3
        if glyph_type == 1:
            # Nested sacred diamond rune
            add_2d_hollow_diamond(bm_out, cx, cy, 0.19, 0.11, ang, 0.018, z=0.020 + i * 0.0005)
            add_2d_hollow_diamond(bm_out, cx, cy, 0.08, 0.045, ang, 0.013, z=0.021 + i * 0.0005)
        elif glyph_type == 2:
            # Bold celestial crescent moon rune + centered diamond star
            add_2d_crescent(bm_out, cx, cy, 0.165, 0.125, 0.068, ang, 48, z=0.020 + i * 0.0005)
            add_2d_hollow_diamond(bm_out, ca * 4.24, sa * 4.24, 0.055, 0.055, ang, 0.013, z=0.022 + i * 0.0005)
        else:
            # Astrolabe double-chevron sigil
            px, py = -sa, ca
            p_tip = (ca * 4.40, sa * 4.40)
            p_l = (ca * 4.08 + px * 0.13, sa * 4.08 + py * 0.13)
            p_r = (ca * 4.08 - px * 0.13, sa * 4.08 - py * 0.13)
            add_2d_line(bm_out, p_l, p_tip, 0.018, z=0.020 + i * 0.0005)
            add_2d_line(bm_out, p_r, p_tip, 0.018, z=0.020 + i * 0.0005)
            add_2d_circle_outline(bm_out, ca * 4.06, sa * 4.06, 0.06, 0.014, 32, z=0.022 + i * 0.0005)

    # Outer fine filigree wave arcs connecting the 8 compass points
    for i in range(8):
        a0 = (math.pi * 0.25) * i + 0.055
        a1 = (math.pi * 0.25) * (i + 1) - 0.055
        add_2d_arc(bm_out, 4.43, 4.452, a0, a1, 36, z=0.025)
        add_2d_arc(bm_out, 3.95, 3.972, a0, a1, 36, z=0.025)

    create_mesh_object("Arcane_Ring_Outer", bm_out, white_mat, col_outer)

    # -------- INNER RING (r in [1.88, 3.50], hollow center r < 1.80) --------
    bm_in = bmesh.new()
    # Concentric crisp rings
    add_2d_ring(bm_in, 3.46 - 0.018, 3.46 + 0.018, 256, z=0.001)
    add_2d_ring(bm_in, 3.34 - 0.008, 3.34 + 0.008, 256, z=0.002)
    add_2d_ring(bm_in, 2.94 - 0.012, 2.94 + 0.012, 256, z=0.003)
    add_2d_ring(bm_in, 2.08 - 0.018, 2.08 + 0.018, 256, z=0.004)
    add_2d_ring(bm_in, 1.92 - 0.009, 1.92 + 0.009, 256, z=0.005)

    # 12-point sacred star (4 inscribed equilateral triangles rotated 0, 30, 60, 90 deg)
    r_star = 3.42
    for t_idx in range(4):
        base_ang = math.radians(t_idx * 30.0)
        pts = [
            (math.cos(base_ang + k * 2.0 * math.pi / 3.0) * r_star,
             math.sin(base_ang + k * 2.0 * math.pi / 3.0) * r_star)
            for k in range(3)
        ]
        add_2d_hollow_polygon(bm_in, pts, 0.018, z=0.008 + t_idx * 0.001)

    # Crisp 12-sided dodecagon linking r=2.94 nodes
    dodec_pts = [
        (math.cos(math.radians(k * 30.0)) * 2.94,
         math.sin(math.radians(k * 30.0)) * 2.94)
        for k in range(12)
    ]
    add_2d_hollow_polygon(bm_in, dodec_pts, 0.012, z=0.014)

    # 12 Diamond nodes at r=3.46 and smaller accents at r=2.94
    for k in range(12):
        ang = math.radians(k * 30.0)
        ca, sa = math.cos(ang), math.sin(ang)
        add_2d_hollow_diamond(bm_in, ca * 3.46, sa * 3.46, 0.095, 0.07, ang, 0.018, z=0.016 + k * 0.0004)
        add_2d_filled_poly(bm_in, [
            (ca * (2.94 + 0.065), sa * (2.94 + 0.065)),
            (ca * 2.94 - sa * 0.045, sa * 2.94 + ca * 0.045),
            (ca * (2.94 - 0.065), sa * (2.94 - 0.065)),
            (ca * 2.94 + sa * 0.045, sa * 2.94 - ca * 0.045),
        ], z=0.022 + k * 0.0004)
        # Short inner radial tick between r=1.92 and r=2.08
        add_2d_line(bm_in, (ca * 1.92, sa * 1.92), (ca * 2.08, sa * 2.08), 0.016, z=0.028)

    # 6 Bold geometric crescent moons orbiting cleanly in the star pockets at r=2.48
    for k in range(6):
        ang = math.radians(k * 60.0 + 15.0)
        cx, cy = math.cos(ang) * 2.48, math.sin(ang) * 2.48
        add_2d_crescent(bm_in, cx, cy, 0.165, 0.122, 0.068, ang + math.pi, 48, z=0.030 + k * 0.0005)
        add_2d_circle_outline(bm_in, cx, cy, 0.215, 0.012, 48, z=0.035 + k * 0.0005)

    # Delicate inner 24-tick scale along r=2.08
    for i in range(24):
        ang = math.radians(i * 15.0)
        ca, sa = math.cos(ang), math.sin(ang)
        if i % 2 == 1:
            add_2d_line(bm_in, (ca * 1.98, sa * 1.98), (ca * 2.08, sa * 2.08), 0.009, z=0.040)

    create_mesh_object("Arcane_Ring_Inner", bm_in, white_mat, col_inner)

    blend_path = os.path.join(BLEND_DIR, "arcane_loading_rings.blend")
    outer_png = os.path.join(EXPORT_DIR, "arcane_loading_ring_outer.png")
    inner_png = os.path.join(EXPORT_DIR, "arcane_loading_ring_inner.png")

    # Save master .blend with both collections visible
    col_outer.hide_render = False
    col_inner.hide_render = False
    bpy.ops.wm.save_as_mainfile(filepath=blend_path)

    # Render Outer Ring only
    col_outer.hide_render = False
    col_inner.hide_render = True
    scene.render.filepath = outer_png
    bpy.ops.render.render(write_still=True)

    # Render Inner Ring only
    col_outer.hide_render = True
    col_inner.hide_render = False
    scene.render.filepath = inner_png
    bpy.ops.render.render(write_still=True)

    # Restore visibility
    col_outer.hide_render = False
    col_inner.hide_render = False
    print(f"[OK] Saved {blend_path} -> {outer_png}, {inner_png}")


def main():
    v11_only = bool(globals().get("PILOT_V11_ONLY", False))
    build_relic_bar_frame()
    build_relic_bar_divider_tick()
    build_relic_crest_medallion()
    if not v11_only:
        build_relic_slot_frame()
        build_arcane_loading_rings()
    print("=== MAGEIA REALMS UI PILOT PACK COMPLETE ===")


if __name__ == "__main__":
    main()
