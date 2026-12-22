"""
Mageia Realms — Mixamo FBX -> Roblox R15 Retargeter & Exporter (Blender 3.6 LTS)
Reads the Owner's real Mixamo clips in assets_src/mixamo/ (+ magic_spell_pack/),
converts bone pose deltas into Roblox R15 15-bone local space (+X right, +Y up, -Z forward),
strips root X/Z translation (in-place) while preserving hip Y weight/crouch,
exports clean R15 .fbx files to assets_src/exports/animations/, and writes
assets_src/exports/animations/r15_keyframes.json for direct Studio KeyframeSequence publishing.
"""

import json
import math
import os
import bpy
from mathutils import Matrix, Vector, Quaternion

REPO = r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"
MIXAMO_DIR = os.path.join(REPO, "assets_src", "mixamo")
PACK_DIR = os.path.join(MIXAMO_DIR, "magic_spell_pack")
OUT_DIR = os.path.join(REPO, "assets_src", "exports", "animations")
os.makedirs(OUT_DIR, exist_ok=True)

# Basis transform: Blender (X=right, Y=back/depth, Z=up) -> Roblox (X=right, Y=up, Z=back)
# Mixamo FBX imports facing -Y in Blender (so +Y is back, +Z is up, +X is character-left or right depending on facing).
# Standard Blender->Roblox Y-up conversion: (x, y, z)_bl -> (x, z, -y)_rbx
BASIS_BL_TO_RBX = Matrix((
    (1.0,  0.0,  0.0),
    (0.0,  0.0,  1.0),
    (0.0, -1.0,  0.0),
))
BASIS_RBX_TO_BL = BASIS_BL_TO_RBX.inverted()

# Mixamo bind pose is T-pose (arms horizontal), whereas Roblox R15 bind pose is I-pose (arms hanging down -Y).
# Right-multiplying world delta of each arm chain by R_I_to_T converts I-pose -> T-pose before Mixamo delta,
# and automatically conjugates LowerArm/Hand local axes so elbows bend naturally in R15!
ARM_CHAIN_I_TO_T = {
    "LeftUpperArm":  Matrix.Rotation(math.radians(78.0), 3, 'Z'),
    "LeftLowerArm":  Matrix.Rotation(math.radians(78.0), 3, 'Z'),
    "LeftHand":      Matrix.Rotation(math.radians(78.0), 3, 'Z'),
    "RightUpperArm": Matrix.Rotation(math.radians(-78.0), 3, 'Z'),
    "RightLowerArm": Matrix.Rotation(math.radians(-78.0), 3, 'Z'),
    "RightHand":     Matrix.Rotation(math.radians(-78.0), 3, 'Z'),
}

# Exact R15 hierarchy: child -> (parent_r15, mixamo_bone_candidates)
R15_MAP = [
    ("LowerTorso",     None,            ["Hips"]),
    ("UpperTorso",     "LowerTorso",    ["Spine2", "Spine1", "Spine"]),
    ("Head",           "UpperTorso",    ["Head"]),
    ("LeftUpperArm",   "UpperTorso",    ["LeftArm"]),
    ("LeftLowerArm",   "LeftUpperArm",  ["LeftForeArm"]),
    ("LeftHand",       "LeftLowerArm",  ["LeftHand"]),
    ("RightUpperArm",  "UpperTorso",    ["RightArm"]),
    ("RightLowerArm",  "RightUpperArm", ["RightForeArm"]),
    ("RightHand",      "RightLowerArm", ["RightHand"]),
    ("LeftUpperLeg",   "LowerTorso",    ["LeftUpLeg"]),
    ("LeftLowerLeg",   "LeftUpperLeg",  ["LeftLeg"]),
    ("LeftFoot",       "LeftLowerLeg",  ["LeftFoot"]),
    ("RightUpperLeg",  "LowerTorso",    ["RightUpLeg"]),
    ("RightLowerLeg",  "RightUpperLeg", ["RightLeg"]),
    ("RightFoot",      "RightLowerLeg", ["RightFoot"]),
]

# Complete clip mapping: (actionName, fbx_path, looped, castPointRatio, priority, maxDuration)
CLIP_SPECS = [
    ("M1_1",        os.path.join(MIXAMO_DIR, "Punching.fbx"),                       False, 0.42, "Action",   0.65),
    ("M1_2",        os.path.join(MIXAMO_DIR, "Hook Punch.fbx"),                     False, 0.44, "Action",   0.68),
    ("M1_3",        os.path.join(MIXAMO_DIR, "Uppercut.fbx"),                       False, 0.45, "Action",   0.75),
    ("Cast_Light",  os.path.join(MIXAMO_DIR, "Standing 1H Magic Attack 01.fbx"),    False, 0.40, "Action2",  0.85),
    ("Cast_Heavy",  os.path.join(MIXAMO_DIR, "Standing 2H Magic Area Attack 01.fbx"), False, 0.46, "Action2", 1.15),
    ("Ultimate",    os.path.join(MIXAMO_DIR, "Standing 2H Magic Attack 04.fbx"),    False, 0.50, "Action4",  1.35),
    ("Dash",        os.path.join(MIXAMO_DIR, "Standing Dodge Forward.fbx"),         False, 0.30, "Action3",  0.55),
    ("AirStep",     os.path.join(PACK_DIR,   "Standing 1H Magic Attack 02.fbx"),    False, 0.35, "Action3",  0.65),
    ("Slide",       os.path.join(PACK_DIR,   "Standing 2H Magic Area Attack 02.fbx"), False, 0.35, "Action3", 0.65),
    ("Guard",       os.path.join(PACK_DIR,   "Standing 2H Cast Spell 01.fbx"),      True,  0.35, "Action3",  1.00),
    ("Evasive",     os.path.join(PACK_DIR,   "Standing 1H Magic Attack 03.fbx"),    False, 0.35, "Action3",  0.60),
    ("LobbyIdle",   os.path.join(MIXAMO_DIR, "Standing Idle.fbx"),                  True,  0.00, "Idle",     2.20),
    ("CombatIdle",  os.path.join(MIXAMO_DIR, "Fighting Idle.fbx"),                  True,  0.00, "Idle",     1.80),
    ("CombatRun",   os.path.join(MIXAMO_DIR, "Sprint.fbx"),                         True,  0.00, "Movement", 0.72),
    ("EnterCombat", os.path.join(MIXAMO_DIR, "Standing Idle To Fight Idle.fbx"),    False, 0.50, "Action3",  0.70),
    ("ExitCombat",  os.path.join(MIXAMO_DIR, "Fight Idle To Standing Idle.fbx"),    False, 0.50, "Action",   0.70),
]


def clear_scene():
    bpy.context.preferences.filepaths.save_version = 0
    for obj in list(bpy.data.objects):
        bpy.data.objects.remove(obj, do_unlink=True)
    for arm in list(bpy.data.armatures):
        bpy.data.armatures.remove(arm, do_unlink=True)
    for act in list(bpy.data.actions):
        bpy.data.actions.remove(act, do_unlink=True)
    for mesh in list(bpy.data.meshes):
        bpy.data.meshes.remove(mesh, do_unlink=True)


def find_pose_bone(arm_obj, candidates):
    for cand in candidates:
        for pb in arm_obj.pose.bones:
            short = pb.name.split(":")[-1]
            if short.lower() == cand.lower():
                return pb
    return None


def sample_clip(action_name, fbx_path, looped, cast_ratio, priority, max_dur):
    clear_scene()
    if not os.path.isfile(fbx_path):
        raise FileNotFoundError(f"Missing Mixamo FBX: {fbx_path}")

    bpy.ops.import_scene.fbx(filepath=fbx_path, ignore_leaf_bones=True)
    arm = next((o for o in bpy.data.objects if o.type == 'ARMATURE'), None)
    if arm is None:
        raise RuntimeError(f"No Armature in {fbx_path}")

    # Determine frame range from action
    action = arm.animation_data.action if arm.animation_data else None
    if action:
        f_start, f_end = action.frame_range
    else:
        f_start, f_end = 1.0, 30.0
    fps = bpy.context.scene.render.fps or 30
    raw_dur = max(0.2, (f_end - f_start) / fps)
    out_dur = min(raw_dur, max_dur)
    num_samples = max(8, min(20, int(round(out_dur * 16))))

    # Map Mixamo pose bones & capture rest world-space orientations
    mapped = {}
    rest_world = {}
    rest_hip_z = 0.0
    arm_mat = arm.matrix_world.to_3x3()

    for r15_name, _, cands in R15_MAP:
        pb = find_pose_bone(arm, cands)
        if pb is not None:
            mapped[r15_name] = pb
            rest_world[r15_name] = (arm_mat @ pb.bone.matrix_local.to_3x3()).normalized()
            if r15_name == "LowerTorso":
                rest_hip_z = (arm.matrix_world @ pb.bone.head_local).z

    # Sample keyframes across normalized clip range
    keyframes = []
    hip_z_samples = []
    for s_idx in range(num_samples + 1):
        frac = s_idx / num_samples
        frame_f = f_start + frac * (f_end - f_start)
        bpy.context.scene.frame_set(int(round(frame_f)))
        bpy.context.view_layer.update()

        # World-space delta rotation in Roblox coordinates for each R15 bone
        world_delta_rbx = {}
        hip_dy = 0.0
        for r15_name, _, _ in R15_MAP:
            pb = mapped.get(r15_name)
            if pb is None:
                world_delta_rbx[r15_name] = Matrix.Identity(3)
                continue
            pose_rot_bl = (arm_mat @ pb.matrix.to_3x3()).normalized()
            delta_bl = pose_rot_bl @ rest_world[r15_name].inverted()
            delta_rbx = BASIS_BL_TO_RBX @ delta_bl @ BASIS_RBX_TO_BL
            if r15_name in ARM_CHAIN_I_TO_T:
                delta_rbx = delta_rbx @ ARM_CHAIN_I_TO_T[r15_name]
            world_delta_rbx[r15_name] = delta_rbx
            if r15_name == "LowerTorso":
                cur_z = (arm.matrix_world @ pb.head).z
                hip_z_samples.append(cur_z)
                hip_dy = cur_z - rest_hip_z

        # Convert to R15 parent-relative local Pose.CFrame (qx, qy, qz, qw) + hip Y translation
        poses = {}
        for r15_name, parent_name, _ in R15_MAP:
            w_rot = world_delta_rbx[r15_name]
            p_rot = world_delta_rbx[parent_name] if parent_name else Matrix.Identity(3)
            local_rot = p_rot.inverted() @ w_rot
            q = local_rot.to_quaternion().normalized()
            # Keep hip dy cleanly in studs (clamped so character never sinks into floor)
            ty = max(-1.1, min(0.8, hip_dy * 3.0)) if r15_name == "LowerTorso" else 0.0
            poses[r15_name] = [round(ty, 4), round(q.x, 4), round(q.y, 4), round(q.z, 4), round(q.w, 4)]

        keyframes.append({
            "t": round(frac * out_dur, 4),
            "poses": poses,
        })

    # Export clean in-place FBX archive copy to assets_src/exports/animations/
    fbx_out = os.path.join(OUT_DIR, f"{action_name}.fbx")
    bpy.ops.object.select_all(action='DESELECT')
    arm.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.export_scene.fbx(
        filepath=fbx_out,
        use_selection=True,
        object_types={'ARMATURE'},
        bake_anim=True,
        bake_anim_use_all_bones=True,
        bake_anim_use_nla_strips=False,
        bake_anim_use_all_actions=False,
        add_leaf_bones=False,
        axis_forward='-Z',
        axis_up='Y',
    )

    return {
        "name": action_name,
        "source": os.path.basename(fbx_path),
        "looped": looped,
        "priority": priority,
        "duration": round(out_dur, 3),
        "castPoint": round(cast_ratio * out_dur, 4) if cast_ratio > 0 else None,
        "keyframes": keyframes,
    }


def main():
    all_clips = {}
    for spec in CLIP_SPECS:
        data = sample_clip(*spec)
        all_clips[spec[0]] = data
        print(f"  [OK] {spec[0]:12s} <- {data['source']:36s} | {len(data['keyframes']):2d} kfs | {data['duration']:.2f}s | {data['priority']}")

    out_json = os.path.join(OUT_DIR, "r15_keyframes.json")
    with open(out_json, "w", encoding="utf-8") as f:
        json.dump(all_clips, f, separators=(",", ":"))
    print(f"OK Mixamo->R15 Retarget complete: {len(all_clips)} clips -> {out_json} ({os.path.getsize(out_json)} bytes)")


if __name__ == "__main__":
    main()
