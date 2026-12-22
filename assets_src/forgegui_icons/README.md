# ForgeGUI Icons Drop-In Pipeline (`Mageia Realms`)

Deposita aquí los **54 iconos PNG exportados de ForgeGUI** (transparentes o sobre fondo magenta `#FF00FF` / sólido uniforme) respetando exactamente estos nombres de archivo. Luego ejecuta un solo comando para re-empaquetar los 2 atlases `1024×1024` (celda `128×128`, padding `8 px`) y regenerar `atlas_manifest.json`.

## Comando Único de Empaquetado

```bash
python assets_src/blender/scripts/build_ui_sprite_atlases.py --from-forgegui
```

Opcionalmente puedes indicar otra carpeta fuente:

```bash
python assets_src/blender/scripts/build_ui_sprite_atlases.py --from-forgegui --forgegui-dir path/to/icons
```

Salidas generadas en `assets_src/exports/atlases/`:
- `ui_atlas_spells_1024.png` (35 iconos de hechizos: 7 columnas × 5 filas)
- `ui_atlas_emblems_economy_1024.png` (19 iconos: emblemas, divisas, ramas, rarezas)
- `atlas_manifest.json` (coordenadas `offset`/`size` actualizadas)

Después sube los 2 PNGs a Roblox Open Cloud (`AssetType = Image`) y actualiza las URIs en:
- `src/Shared/AssetManifest.luau` (`Icons` y `EconomyIcons`)
- `src/Shared/UI/SpriteAtlasCatalog.luau`

## Convención Exacta de Nombres (54 archivos)

### 1. Hechizos (`35`)
- **Fire:** `Fire_1.png`, `Fire_2.png`, `Fire_3.png`, `Fire_4.png`, `Fire_5.png`
- **Water:** `Water_1.png`, `Water_2.png`, `Water_3.png`, `Water_4.png`, `Water_5.png`
- **Wind:** `Wind_1.png`, `Wind_2.png`, `Wind_3.png`, `Wind_4.png`, `Wind_5.png`
- **Lightning:** `Lightning_1.png`, `Lightning_2.png`, `Lightning_3.png`, `Lightning_4.png`, `Lightning_5.png`
- **Ice:** `Ice_1.png`, `Ice_2.png`, `Ice_3.png`, `Ice_4.png`, `Ice_5.png`
- **Mist:** `Mist_1.png`, `Mist_2.png`, `Mist_3.png`, `Mist_4.png`, `Mist_5.png`
- **Storm:** `Storm_1.png`, `Storm_2.png`, `Storm_3.png`, `Storm_4.png`, `Storm_5.png`

### 2. Emblemas Elementales (`7`)
- `Element_Fire.png`, `Element_Water.png`, `Element_Wind.png`, `Element_Lightning.png`, `Element_Ice.png`, `Element_Mist.png`, `Element_Storm.png`

### 3. Divisas / Economía (`5`)
- `Currency_Essences.png`, `Currency_Basic.png`, `Currency_Intermediate.png`, `Currency_Master.png`, `Currency_Arcane.png`

### 4. Ramas de Maestría (`3`)
- `Branch_Offensive.png`, `Branch_Tactical.png`, `Branch_Kinetic.png`

### 5. Rarezas de Reliquias (`4`)
- `Rarity_Common.png`, `Rarity_Rare.png`, `Rarity_Epic.png`, `Rarity_Mythic.png`

> Nota: si algún archivo aún no está presente en esta carpeta, el script `--from-forgegui` conserva automáticamente el icono provisional Style-Lock existente e informa cuántos iconos reales se cargaron (`Loaded X/54`).
