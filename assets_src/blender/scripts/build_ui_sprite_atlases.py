"""
Mageia Realms — UI Sprite Atlas Packer (1024x1024 RGBA, 128x128 cells with 8px transparent padding).
Packs all 54 Style-Locked icons (35 spells + 7 elemental crests + 5 economy + 3 branches + 4 rarity seals)
from our 3 approved Style Lock masters + 6 chroma-keyed icon sheets into 2 VRAM-optimal 1024x1024 atlases:
  - assets_src/exports/atlases/ui_atlas_spells_1024.png
  - assets_src/exports/atlases/ui_atlas_emblems_economy_1024.png
  - assets_src/exports/atlases/atlas_manifest.json
"""

import json
import os
from collections import deque
import numpy as np
from PIL import Image, ImageFilter

REPO = r"c:\Users\USER\Desktop\TRABAJOS DIOCEBAR\programacion\robloxcito"
BRAIN = r"C:\Users\USER\.gemini\antigravity\brain\a968463d-4c41-47fb-a324-b5a27d281ad5"
STYLE_DIR = os.path.join(REPO, "assets_src", "exports", "style_lock_v3")
OUT_DIR = os.path.join(REPO, "assets_src", "exports", "atlases")
os.makedirs(OUT_DIR, exist_ok=True)

CELL = 128
PAD = 8
ART = CELL - 2 * PAD  # 112x112 centered art inside 128x128 cell
ATLAS_SIZE = 1024

SHEETS = {
    "s1": (os.path.join(BRAIN, "mageia_fire_water_icons_sheet_clean_1797916487093.jpg"), 3, 3),
    "s2": (os.path.join(BRAIN, "wind_lightning_icons_sheet_1797916447417.jpg"), 3, 3),
    "s3": (os.path.join(BRAIN, "mageia_realms_ability_icons_3x3_v2_1797916463649.jpg"), 3, 3),
    "s4": (os.path.join(BRAIN, "mageia_realms_icons_sheet_2_1797916446861.jpg"), 3, 3),
    "s5": (os.path.join(BRAIN, "heraldic_crests_3x3_sheet_v2_1797916473078.jpg"), 3, 3),
    "s6": (os.path.join(BRAIN, "runes_and_rarity_icons_sheet_1797916447703.jpg"), 3, 2),
}


def key_out_magenta_crop(pil_rgb: Image.Image) -> Image.Image:
    """Flood-fill outer #FF00FF + enclosed pure magenta pockets + despill -> tightly cropped RGBA."""
    data = np.array(pil_rgb.convert("RGB"), dtype=np.float32)
    h, w, _ = data.shape
    r, g, b = data[:, :, 0], data[:, :, 1], data[:, :, 2]
    m_score = np.minimum(r, b) - g

    bg = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if m_score[y, x] > 42 and not bg[y, x]:
                bg[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if m_score[y, x] > 42 and not bg[y, x]:
                bg[y, x] = True
                q.append((y, x))
    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx]:
                if m_score[ny, nx] > 26:
                    bg[ny, nx] = True
                    q.append((ny, nx))

    # Also remove enclosed pure magenta holes (e.g. inside Master Rune / Arcane Rune rings)
    bg |= (m_score > 115) & (g < 85)

    fg = (~bg).astype(np.uint8) * 255
    alpha = np.array(Image.fromarray(fg, "L").filter(ImageFilter.GaussianBlur(radius=0.7)), dtype=np.float32)
    fringe = (alpha > 0) & (alpha < 250) & (m_score > 18)
    alpha[fringe] *= 1.0 - np.clip((m_score[fringe] - 18.0) / 75.0, 0.0, 1.0)
    alpha[bg] = 0.0

    # Despill residual magenta edge tint (preserve genuine violet/purple interiors by limiting to semi-transparent edge)
    edge = (alpha > 0) & (alpha < 235) & (m_score > 10)
    if np.any(edge):
        excess = np.maximum(0.0, np.minimum(r[edge], b[edge]) - g[edge])
        data[edge, 0] = np.clip(r[edge] - excess * 0.55, 0, 255)
        data[edge, 2] = np.clip(b[edge] - excess * 0.55, 0, 255)

    out = Image.fromarray(np.dstack([data.astype(np.uint8), alpha.astype(np.uint8)]), "RGBA")
    bbox = out.getbbox()
    return out.crop(bbox) if bbox else out


def slice_sheet(key: str):
    path, cols, rows = SHEETS[key]
    im = Image.open(path).convert("RGB")
    w, h = im.size
    cw, ch = w / cols, h / rows
    cells = {}
    for r in range(rows):
        for c in range(cols):
            box = (int(round(c * cw)), int(round(r * ch)), int(round((c + 1) * cw)), int(round((r + 1) * ch)))
            cells[(r, c)] = key_out_magenta_crop(im.crop(box))
    return cells


def place_in_cell(atlas: Image.Image, icon_rgba: Image.Image, grid_col: int, grid_row: int):
    bbox = icon_rgba.getbbox()
    cropped = icon_rgba.crop(bbox) if bbox else icon_rgba
    cw, ch = cropped.size
    scale = min(ART / max(cw, 1), ART / max(ch, 1))
    nw, nh = max(1, int(round(cw * scale))), max(1, int(round(ch * scale)))
    resized = cropped.resize((nw, nh), Image.Resampling.LANCZOS)
    cell_x = grid_col * CELL
    cell_y = grid_row * CELL
    px = cell_x + PAD + (ART - nw) // 2
    py = cell_y + PAD + (ART - nh) // 2
    atlas.paste(resized, (px, py), resized)
    return {"offset": [cell_x + PAD, cell_y + PAD], "size": [ART, ART]}


def main():
    sliced = {k: slice_sheet(k) for k in SHEETS}
    fire1_master = Image.open(os.path.join(STYLE_DIR, "Fire_1.png")).convert("RGBA")
    elem_fire_master = Image.open(os.path.join(STYLE_DIR, "Element_Fire.png")).convert("RGBA")
    essences_master = Image.open(os.path.join(STYLE_DIR, "Currency_Essences.png")).convert("RGBA")

    # Atlas 1: 35 Spells (7 elements x 5 slots -> cols 0..6, rows 0..4)
    spells_atlas = Image.new("RGBA", (ATLAS_SIZE, ATLAS_SIZE), (0, 0, 0, 0))
    spell_sources = {
        "Fire_1": fire1_master,
        "Fire_2": sliced["s1"][(0, 0)],
        "Fire_3": sliced["s1"][(0, 1)],
        "Fire_4": sliced["s1"][(0, 2)],
        "Fire_5": sliced["s1"][(1, 0)],
        "Water_1": sliced["s1"][(1, 1)],
        "Water_2": sliced["s1"][(1, 2)],
        "Water_3": sliced["s1"][(2, 0)],
        "Water_4": sliced["s1"][(2, 1)],
        "Water_5": sliced["s1"][(2, 2)],
        "Wind_1": sliced["s2"][(0, 0)],
        "Wind_2": sliced["s2"][(0, 1)],
        "Wind_3": sliced["s2"][(0, 2)],
        "Wind_4": sliced["s2"][(1, 0)],
        "Wind_5": sliced["s2"][(1, 1)],
        "Lightning_1": sliced["s2"][(1, 2)],
        "Lightning_2": sliced["s2"][(2, 0)],
        "Lightning_3": sliced["s2"][(2, 1)],
        "Lightning_4": sliced["s2"][(2, 2)],
        "Lightning_5": sliced["s3"][(0, 0)],
        "Ice_1": sliced["s3"][(0, 1)],
        "Ice_2": sliced["s3"][(0, 2)],
        "Ice_3": sliced["s3"][(1, 0)],
        "Ice_4": sliced["s3"][(1, 1)],
        "Ice_5": sliced["s3"][(1, 2)],
        "Mist_1": sliced["s3"][(2, 0)],
        "Mist_2": sliced["s3"][(2, 1)],
        "Mist_3": sliced["s3"][(2, 2)],
        "Mist_4": sliced["s4"][(0, 0)],
        "Mist_5": sliced["s4"][(0, 1)],
        "Storm_1": sliced["s4"][(0, 2)],
        "Storm_2": sliced["s4"][(1, 0)],
        "Storm_3": sliced["s4"][(1, 1)],
        "Storm_4": sliced["s4"][(1, 2)],
        "Storm_5": sliced["s4"][(2, 0)],
    }
    elements = ["Fire", "Water", "Wind", "Lightning", "Ice", "Mist", "Storm"]
    manifest = {"spells": {}, "emblems": {}, "economy": {}, "branches": {}, "rarities": {}}
    for col, elem in enumerate(elements):
        for slot in range(1, 6):
            sid = f"{elem}_{slot}"
            manifest["spells"][sid] = place_in_cell(spells_atlas, spell_sources[sid], col, slot - 1)

    spells_path = os.path.join(OUT_DIR, "ui_atlas_spells_1024.png")
    spells_atlas.save(spells_path, "PNG", optimize=True)
    print(f"Saved Spells Atlas: {spells_path} ({spells_atlas.size}, {os.path.getsize(spells_path)} bytes, 35/35 spells)")

    # Atlas 2: 7 Emblems (row 0) + 5 Economy (row 1) + 3 Branches (row 2) + 4 Rarities (row 3)
    emblems_atlas = Image.new("RGBA", (ATLAS_SIZE, ATLAS_SIZE), (0, 0, 0, 0))
    emblem_list = [
        ("Fire", elem_fire_master),
        ("Water", sliced["s5"][(0, 0)]),
        ("Wind", sliced["s5"][(0, 1)]),
        ("Lightning", sliced["s5"][(0, 2)]),
        ("Ice", sliced["s5"][(1, 0)]),
        ("Mist", sliced["s5"][(1, 1)]),
        ("Storm", sliced["s5"][(1, 2)]),
    ]
    for col, (k, img) in enumerate(emblem_list):
        manifest["emblems"][k] = place_in_cell(emblems_atlas, img, col, 0)

    economy_list = [
        ("Essences", essences_master),
        ("Basic", sliced["s6"][(0, 0)]),
        ("Intermediate", sliced["s6"][(0, 1)]),
        ("Master", sliced["s6"][(0, 2)]),
        ("Arcane", sliced["s6"][(1, 0)]),
    ]
    for col, (k, img) in enumerate(economy_list):
        manifest["economy"][k] = place_in_cell(emblems_atlas, img, col, 1)

    branch_list = [
        ("Offensive", sliced["s4"][(2, 1)]),
        ("Tactical", sliced["s4"][(2, 2)]),
        ("Kinetic", sliced["s5"][(2, 0)]),
    ]
    for col, (k, img) in enumerate(branch_list):
        manifest["branches"][k] = place_in_cell(emblems_atlas, img, col, 2)

    rarity_list = [
        ("Common", sliced["s5"][(2, 1)]),
        ("Rare", sliced["s5"][(2, 2)]),
        ("Epic", sliced["s6"][(1, 1)]),
        ("Mythic", sliced["s6"][(1, 2)]),
    ]
    for col, (k, img) in enumerate(rarity_list):
        manifest["rarities"][k] = place_in_cell(emblems_atlas, img, col, 3)

    emblems_path = os.path.join(OUT_DIR, "ui_atlas_emblems_economy_1024.png")
    emblems_atlas.save(emblems_path, "PNG", optimize=True)
    print(f"Saved Emblems/Economy Atlas: {emblems_path} ({emblems_atlas.size}, {os.path.getsize(emblems_path)} bytes, 19 icons)")

    mf_path = os.path.join(OUT_DIR, "atlas_manifest.json")
    with open(mf_path, "w", encoding="utf-8") as f:
        json.dump(manifest, f, indent=2)
    print(f"Saved manifest: {mf_path}")


if __name__ == "__main__":
    main()
