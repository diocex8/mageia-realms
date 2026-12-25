"""
Mageia Realms M7 Fase 3 — Replaces BlockHold with a true defensive high-guard loop.
Pose: crossed/raised forearms guarding chest & face, grounded wide stance, gentle breathing (t=0 == t=dur).
Includes hard FK assertions ensuring defensive arms stay close and upward (never cast-extended).
"""

import json
import math
import os
import sys
import bpy
from mathutils import Matrix, Quaternion, Vector

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

import retarget_mixamo_to_r15 as base

OUT_DIR = base.OUT_DIR
SCRATCH_DIR = r"C:\Users\USER\.gemini\antigravity\brain\5e160a40-e8db-43d1-a685-7a641a86bd20\scratch"
os.makedirs(OUT_DIR, exist_ok=True)
os.makedirs(SCRATCH_DIR, exist_ok=True)


def make_guard_pose(breath: float):
    # breath in [-1, 1] gives subtle alive rise/fall without breaking the guard silhouette
    return base._pose_from_eulers(-0.22 + 0.025 * breath, {
        "LowerTorso": (-6 + 1.0 * breath, 0, 0),
        "UpperTorso": (-10 + 1.8 * breath, 0, 0),
        "Head": (12 - 1.5 * breath, 0, 0),
        # Arms raised close in front of torso/chest in crossed boxing/arcane guard
        "LeftUpperArm": (58 + 2.0 * breath, 28, -22),
        "LeftLowerArm": (94 + 1.5 * breath, 12, 24),
        "LeftHand": (10, 0, 12),
        "RightUpperArm": (62 + 2.0 * breath, -28, 22),
        "RightLowerArm": (98 + 1.5 * breath, -12, -24),
        "RightHand": (10, 0, -12),
        # Solid athletic wide stance rooted on floor
        "LeftUpperLeg": (18, -10, -10),
        "LeftLowerLeg": (-30, 0, 0),
        "LeftFoot": (12, 6, 0),
        "RightUpperLeg": (18, 10, 10),
        "RightLowerLeg": (-30, 0, 0),
        "RightFoot": (12, -6, 0),
    })


def fk_positions(pose_dict):
    # Compute simplified FK forearm/hand vector relative to shoulder
    world = {}
    for r15_name, parent_name, _ in base.R15_MAP:
        _, qx, qy, qz, qw = pose_dict[r15_name]
        local_m = Quaternion((qw, qx, qy, qz)).to_matrix()
        p_m = world[parent_name] if parent_name else Matrix.Identity(3)
        world[r15_name] = p_m @ local_m
    dirs = {}
    for limb in ("LeftUpperArm", "LeftLowerArm", "RightUpperArm", "RightLowerArm"):
        dirs[limb] = (world[limb] @ Vector((0.0, -1.0, 0.0))).normalized()
    return dirs


def build_block_hold():
    dur = 1.20
    samples = 13
    keyframes = []
    for i in range(samples):
        u = i / (samples - 1)
        t = u * dur
        breath = math.sin(u * math.tau)
        keyframes.append({"t": round(t, 4), "poses": make_guard_pose(breath)})

    # Guarantee exact seamless loop endpoints
    keyframes[-1]["poses"] = dict(keyframes[0]["poses"])

    # Hard FK check: both forearms point UPWARD (+Y) guarding face/chest, NOT straight forward (-Z)
    mid_dirs = fk_positions(keyframes[0]["poses"])
    lu_z, ru_z = mid_dirs["LeftUpperArm"].z, mid_dirs["RightUpperArm"].z
    lf_y, rf_y = mid_dirs["LeftLowerArm"].y, mid_dirs["RightLowerArm"].y
    print(f"  [FK] UpperArms.z=({lu_z:.3f}, {ru_z:.3f}) [must be < -0.35 forward] | ForeArms.y=({lf_y:.3f}, {rf_y:.3f}) [must be > 0.35 upward guard]")
    assert lu_z < -0.35 and ru_z < -0.35, f"Upper arms not raised forward in guard: {lu_z}, {ru_z}"
    assert lf_y > 0.35 and rf_y > 0.35, f"Forearms not folded upward protecting chest/face: {lf_y}, {rf_y}"

    # Build Blender armature and export FBX
    base.clear_scene()
    arm_data = bpy.data.armatures.new("MageiaBlockHoldRig")
    arm_obj = bpy.data.objects.new("MageiaBlockHoldRig", arm_data)
    bpy.context.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode='EDIT')
    heads = {
        "LowerTorso": (0, 0, 0.9), "UpperTorso": (0, 0, 1.0), "Head": (0, 0, 1.55),
        "LeftUpperArm": (-0.42, 0, 1.42), "LeftLowerArm": (-0.42, 0, 1.16), "LeftHand": (-0.42, 0, 0.90),
        "RightUpperArm": (0.42, 0, 1.42), "RightLowerArm": (0.42, 0, 1.16), "RightHand": (0.42, 0, 0.90),
        "LeftUpperLeg": (-0.18, 0, 0.9), "LeftLowerLeg": (-0.18, 0, 0.48), "LeftFoot": (-0.18, 0, 0.08),
        "RightUpperLeg": (0.18, 0, 0.9), "RightLowerLeg": (0.18, 0, 0.48), "RightFoot": (0.18, 0, 0.08),
    }
    tails = {
        "LowerTorso": (0, 0, 1.0), "UpperTorso": (0, 0, 1.55), "Head": (0, 0, 1.85),
        "LeftUpperArm": (-0.42, 0, 1.16), "LeftLowerArm": (-0.42, 0, 0.90), "LeftHand": (-0.42, 0, 0.78),
        "RightUpperArm": (0.42, 0, 1.16), "RightLowerArm": (0.42, 0, 0.90), "RightHand": (0.42, 0, 0.78),
        "LeftUpperLeg": (-0.18, 0, 0.48), "LeftLowerLeg": (-0.18, 0, 0.08), "LeftFoot": (-0.18, -0.15, 0.05),
        "RightUpperLeg": (0.18, 0, 0.48), "RightLowerLeg": (0.18, 0, 0.08), "RightFoot": (0.18, -0.15, 0.05),
    }
    ebones = {}
    for r15_name, parent_name, _ in base.R15_MAP:
        eb = arm_data.edit_bones.new(r15_name)
        eb.head = heads[r15_name]
        eb.tail = tails[r15_name]
        if parent_name:
            eb.parent = ebones[parent_name]
        ebones[r15_name] = eb

    bpy.ops.object.mode_set(mode='POSE')
    fps = 24
    bpy.context.scene.render.fps = fps
    for kf in keyframes:
        frame = 1 + int(round(kf["t"] * fps))
        for r15_name, _, _ in base.R15_MAP:
            pb = arm_obj.pose.bones[r15_name]
            pb.rotation_mode = 'QUATERNION'
            ty, qx, qy, qz, qw = kf["poses"][r15_name]
            q_rbx = Quaternion((qw, qx, qy, qz))
            pb.rotation_quaternion = (base.BASIS_RBX_TO_BL @ q_rbx.to_matrix() @ base.BASIS_BL_TO_RBX).to_quaternion()
            pb.keyframe_insert(data_path="rotation_quaternion", frame=frame)
            if r15_name == "LowerTorso":
                pb.location = (0, 0, ty * 0.28)
                pb.keyframe_insert(data_path="location", frame=frame)

    bpy.ops.object.mode_set(mode='OBJECT')
    fbx_out = os.path.join(OUT_DIR, "BlockHold.fbx")
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.export_scene.fbx(
        filepath=fbx_out, use_selection=True, object_types={'ARMATURE'},
        bake_anim=True, bake_anim_use_all_bones=True, add_leaf_bones=False,
        axis_forward='-Z', axis_up='Y',
    )

    clip = {
        "name": "BlockHold", "source": "ProceduralR15_BlockHold_HighGuard_m7f3",
        "looped": True, "priority": "Action3",
        "duration": dur, "castPoint": 0.0, "keyframes": keyframes,
    }
    pack_path = os.path.join(SCRATCH_DIR, "anim_m7_f3_block.json")
    base.pack_clips({"BlockHold": clip}, ["BlockHold"], pack_path)
    print(f"OK BlockHold high-guard loop exported -> {fbx_out} & {pack_path}")


if __name__ == "__main__":
    build_block_hold()
