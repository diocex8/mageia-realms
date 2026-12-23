"""
Mageia Realms M7 Fase 2 — Generates 8 new R15 clips (.fbx + compact Studio upload JSON pack):
  Mixamo retargeted: M1_4, DashAttack, BlockHold
  Procedural R15:    Dash_Left, Dash_Right, Dash_Back, ParryDeflect, GuardBreakStun
Reuses exact BASIS_BL_TO_RBX + ARM_CHAIN_I_TO_T calibration and runs hard FK assertions.
"""

import json
import os
import sys
import bpy
from mathutils import Quaternion

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if SCRIPT_DIR not in sys.path:
    sys.path.insert(0, SCRIPT_DIR)

import retarget_mixamo_to_r15 as base

REPO = base.REPO
MIXAMO_PACK = os.path.join(REPO, "assets_src", "mixamo", "magic_spell_pack")
OUT_DIR = base.OUT_DIR
SCRATCH_DIR = r"C:\Users\USER\.gemini\antigravity\brain\5e160a40-e8db-43d1-a685-7a641a86bd20\scratch"
os.makedirs(OUT_DIR, exist_ok=True)
os.makedirs(SCRATCH_DIR, exist_ok=True)


def build_procedural_clip(name, dur, looped, priority, cast_point, key_specs):
    keyframes = []
    steps = 7
    for idx in range(steps + 1):
        t = (idx / steps) * dur
        for k_i in range(len(key_specs) - 1):
            t0, p0 = key_specs[k_i]
            t1, p1 = key_specs[k_i + 1]
            if t0 <= t <= t1 + 1e-6:
                a = 0.0 if t1 <= t0 else max(0.0, min(1.0, (t - t0) / (t1 - t0)))
                keyframes.append({"t": round(t, 4), "poses": base._slerp_pose(p0, p1, a)})
                break

    base.clear_scene()
    arm_data = bpy.data.armatures.new(f"Mageia{name}Rig")
    arm_obj = bpy.data.objects.new(f"Mageia{name}Rig", arm_data)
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
    fbx_out = os.path.join(OUT_DIR, f"{name}.fbx")
    bpy.ops.object.select_all(action='DESELECT')
    arm_obj.select_set(True)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.export_scene.fbx(
        filepath=fbx_out, use_selection=True, object_types={'ARMATURE'},
        bake_anim=True, bake_anim_use_all_bones=True, add_leaf_bones=False,
        axis_forward='-Z', axis_up='Y',
    )
    return {
        "name": name, "source": f"ProceduralR15_{name}_m7f2",
        "looped": looped, "priority": priority,
        "duration": round(dur, 3), "castPoint": cast_point, "keyframes": keyframes,
    }


def build_side_dash(name, sign):
    # sign = -1 leans Left (-X), sign = +1 leans Right (+X)
    # Note: bone UP vector (0,+1,0) leans toward +X under Rz(-angle) and -X under Rz(+angle)
    lean = -sign * 26
    counter = sign * 12
    neutral = base._pose_from_eulers(0.0, {})
    peak = base._pose_from_eulers(-0.34, {
        "LowerTorso": (-8, sign * 16, lean),
        "UpperTorso": (-10, -sign * 10, lean * 0.45),
        "Head": (8, -sign * 8, counter * 0.8),
        "LeftUpperArm": (-18, 0, -16 + lean * 0.35),
        "RightUpperArm": (-18, 0, 16 + lean * 0.35),
        "LeftUpperLeg": (18, 0, -10),
        "RightUpperLeg": (18, 0, 10),
        "LeftLowerLeg": (-28, 0, 0),
        "RightLowerLeg": (-28, 0, 0),
    })
    rec = base._pose_from_eulers(-0.10, {
        "LowerTorso": (-3, sign * 6, lean * 0.35),
        "UpperTorso": (-4, 0, 0),
    })
    dur = 0.28
    return build_procedural_clip(
        name, dur, False, "Action3", 0.08,
        [(0.0, neutral), (0.06, peak), (0.19, peak), (dur, rec)],
    )


def build_back_dash():
    neutral = base._pose_from_eulers(0.0, {})
    peak = base._pose_from_eulers(-0.28, {
        "LowerTorso": (24, 0, 0),
        "UpperTorso": (16, 0, 0),
        "Head": (-24, 0, 0),
        "LeftUpperArm": (38, 0, -18),
        "RightUpperArm": (38, 0, 18),
        "LeftUpperLeg": (28, 0, -6),
        "RightUpperLeg": (28, 0, 6),
        "LeftLowerLeg": (-32, 0, 0),
        "RightLowerLeg": (-32, 0, 0),
    })
    dur = 0.28
    return build_procedural_clip(
        "Dash_Back", dur, False, "Action3", 0.08,
        [(0.0, neutral), (0.06, peak), (0.20, peak), (dur, neutral)],
    )


def build_parry_deflect():
    neutral = base._pose_from_eulers(0.0, {})
    wind = base._pose_from_eulers(-0.12, {
        "UpperTorso": (6, -24, 0),
        "RightUpperArm": (72, -32, -20),
        "RightLowerArm": (28, 0, 0),
        "LeftUpperArm": (62, 22, 16),
    })
    deflect = base._pose_from_eulers(-0.14, {
        "UpperTorso": (10, 34, 0),
        "RightUpperArm": (106, 26, -32),
        "RightLowerArm": (14, 0, 0),
        "LeftUpperArm": (-28, -14, -18),
    })
    dur = 0.38
    return build_procedural_clip(
        "ParryDeflect", dur, False, "Action3", 0.10,
        [(0.0, neutral), (0.08, wind), (0.16, deflect), (dur, neutral)],
    )


def build_guard_break_stun():
    neutral = base._pose_from_eulers(0.0, {})
    recoil = base._pose_from_eulers(-0.26, {
        "LowerTorso": (18, -10, 0),
        "UpperTorso": (24, 10, 6),
        "Head": (-22, 0, -8),
        "LeftUpperArm": (52, 0, -48),
        "RightUpperArm": (52, 0, 48),
        "LeftUpperLeg": (-18, 0, -10),
        "RightUpperLeg": (14, 0, 10),
    })
    slump = base._pose_from_eulers(-0.34, {
        "LowerTorso": (-12, 0, 0),
        "UpperTorso": (-18, 0, 0),
        "Head": (-24, 0, 0),
        "LeftUpperArm": (18, 0, -28),
        "RightUpperArm": (18, 0, 28),
    })
    dur = 0.72
    return build_procedural_clip(
        "GuardBreakStun", dur, False, "Action4", 0.12,
        [(0.0, neutral), (0.14, recoil), (0.45, slump), (dur, neutral)],
    )


def fk_up_dir(pose_dict, bone="UpperTorso"):
    from mathutils import Matrix, Vector
    world = {}
    for r15_name, parent_name, _ in base.R15_MAP:
        _, qx, qy, qz, qw = pose_dict[r15_name]
        local_m = Quaternion((qw, qx, qy, qz)).to_matrix()
        p_m = world[parent_name] if parent_name else Matrix.Identity(3)
        world[r15_name] = p_m @ local_m
    return (world[bone] @ Vector((0.0, 1.0, 0.0))).normalized()


def verify_fk_m7_f2(clips):
    # Dash_Left leans toward -X; Dash_Right leans toward +X
    dl_mid = clips["Dash_Left"]["keyframes"][3]["poses"]
    dr_mid = clips["Dash_Right"]["keyframes"][3]["poses"]
    db_mid = clips["Dash_Back"]["keyframes"][3]["poses"]
    dl_x = fk_up_dir(dl_mid).x
    dr_x = fk_up_dir(dr_mid).x
    db_z = fk_up_dir(db_mid).z
    print(f"  [FK] Dash_Left.x={dl_x:.3f} (< -0.25) | Dash_Right.x={dr_x:.3f} (> 0.25) | Dash_Back.z={db_z:.3f} (> 0.25)")
    assert dl_x < -0.25, f"Dash_Left lean wrong: {dl_x}"
    assert dr_x > 0.25, f"Dash_Right lean wrong: {dr_x}"
    assert db_z > 0.25, f"Dash_Back lean wrong: {db_z}"

    # M1_4 & DashAttack forward check (at least one forearm aims forward z < -0.35)
    for cname in ("M1_4", "DashAttack"):
        kfs = clips[cname]["keyframes"]
        sl = kfs[int(len(kfs) * 0.25):int(len(kfs) * 0.80) + 1]
        min_z = min(
            min(base.fk_world_dirs(kf["poses"])["LeftLowerArm"].z, base.fk_world_dirs(kf["poses"])["RightLowerArm"].z)
            for kf in sl
        )
        print(f"  [FK] {cname} peak min ForeArm.z = {min_z:.3f} (must be < -0.35)")
        assert min_z < -0.35, f"{cname} arm aiming wrong: {min_z}"
    print("  [FK] ALL M7 FASE 2 DIRECTION ASSERTIONS PASSED!")


def main():
    clips = {}
    mixamo_specs = [
        ("M1_4",       os.path.join(MIXAMO_PACK, "Standing 2H Magic Attack 02.fbx"), False, 0.44, "Action2", 0.90),
        ("DashAttack", os.path.join(MIXAMO_PACK, "Standing 1H Magic Attack 03.fbx"), False, 0.36, "Action2", 0.60),
        ("BlockHold",  os.path.join(MIXAMO_PACK, "Standing 2H Cast Spell 01.fbx"),   True,  0.00, "Action3", 1.10),
    ]
    for spec in mixamo_specs:
        c = base.sample_clip(*spec)
        clips[spec[0]] = c
        print(f"  [OK] {spec[0]:15s} <- {c['source']} | {len(c['keyframes'])} kfs | {c['duration']}s")

    clips["Dash_Left"] = build_side_dash("Dash_Left", -1)
    clips["Dash_Right"] = build_side_dash("Dash_Right", 1)
    clips["Dash_Back"] = build_back_dash()
    clips["ParryDeflect"] = build_parry_deflect()
    clips["GuardBreakStun"] = build_guard_break_stun()
    for n in ("Dash_Left", "Dash_Right", "Dash_Back", "ParryDeflect", "GuardBreakStun"):
        c = clips[n]
        print(f"  [OK] {n:15s} <- {c['source']} | {len(c['keyframes'])} kfs | {c['duration']}s")

    verify_fk_m7_f2(clips)

    order = ["M1_4", "Dash_Left", "Dash_Right", "Dash_Back", "DashAttack", "BlockHold", "ParryDeflect", "GuardBreakStun"]
    pack_path = os.path.join(SCRATCH_DIR, "anim_m7_f2_pack.json")
    base.pack_clips(clips, order, pack_path)
    out_meta = os.path.join(OUT_DIR, "r15_keyframes_m7_f2.json")
    with open(out_meta, "w", encoding="utf-8") as f:
        json.dump(clips, f, separators=(",", ":"))
    print(f"OK M7 Fase 2 R15 pack complete: {len(clips)} clips -> {pack_path}")


if __name__ == "__main__":
    main()
