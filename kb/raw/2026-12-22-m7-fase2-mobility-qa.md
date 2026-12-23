# Play Solo QA — M7 Fase 2: Movilidad PvP 8-Dir (`2026-12-22`)

> Rama: `feat/m7-fase2-movilidad-pvp-8dir` · Place: `Mageia Realms Dev` (`v34`) · Verificación con `user_keyboard_input`, Remotes reales y capturas `1280×720` (`assets_src/exports/qa_m7_f2/`).

## Resultados Tests E–H

### Test E — Front-Dash (`W+Q`) + `LinearVelocity` `Exponential/Out` + Dash-Attack
- `sawLV = true`, `ForceLimitMode = PerAxis`, `MaxAxesForce = (120000, 0, 120000)` (`Y = 0` preserva gravedad).
- Curva horizontal medida en vivo cada `~50 ms`:
  - `72.3(req=68.7) -> 41.4(req=42.1) -> 29.3(req=29.4) -> 23.7(req=23.8) -> 21.5(req=21.5)`
- Desplazamiento suave `(0, 3.5, -4) -> (2.8, 3.2, -15.3)` (~`11.6` studs, `0` teletransporte).
- Animación `Dash` (`93233553756773`, `loop=false`, `Action3`).
- `DashAttack` (`BasicAttackRequest` `isDashAttack=true`): **`M1_Fire_1 = 10`** (`8` base + `+2` bonus exacto).
- Captura: `assets_src/exports/qa_m7_f2/f2_front_dash_attack.jpg` (`1280×720`).

### Test F — Side-Dash (`A+Q` / `D+Q`) y Back-Dash (`S+Q`)
- `Dash_Right` (`116450942893354`, `loop=false`, `Action3`), `Dash` (`93233553756773`, `loop=false`, `Action3`), `Slide` (`89332525599040`, `loop=false`, `Action3`).
- `Back-Dash` displacement: `(0.4, 0.8, 8.9)` (+`8.9` studs `+Z` atrás).
- Captura: `assets_src/exports/qa_m7_f2/f2_side_dash_evasive.jpg` (`1280×720`).
- **Observación visual para Fase 3:** En `f2_side_dash_evasive.jpg` aparece un **cuadrado blanco sólido** en la partícula del burst de dash (`SmokePuff`/`WindSlash`/`ArcaneImpact` fallback texture). Se abordará en el overhaul VFX de **Fase 3**.

### Test G — Colisión contra Pilar Sólido (`RunicPillar_06`)
- Inicio: `(-22.4, 3.0, -44.5)` mirando hacia `RunicPillar_06 @ (-22.39, -54.05)`, cara frontal `Z = -50.72` (half-width `3.35`).
- Tras `W+Q`: `endPos = (-30.51, 3.00, -56.41)`, `distToCenter = 8.46`, **`clippedThrough = false`** (desviado alrededor del pilar, `0` atravesamiento).
- Captura: `assets_src/exports/qa_m7_f2/f2_wall_collision_check.jpg` (`1280×720`, re-capturada tras un primer frame blanco DX11).

### Test H — Edge Cases + Consola
- `Slide (C) + Jump (Space) + Air-Dash (Q)` ejecutados sin errores.
- `ApplyTestStun` + `EvasiveRequest` → **`EVASIVE_BROKE_STUN`** confirmado vía `ReplicateSpellVFX`.
- Respawn forzado (`HP=0`) → `respawned = true`, `hp = 100`, `maxHp = 100`.
- **Consola final:** **`0` errores Lua** y **`0` warnings `ContentId`** (solo aviso esperado `StudioAccessToApisNotAllowed`).

## Bug Detectado y Corregido en Blender 3.6
- `verify_fk_m7_f2()` detectó signo invertido en `Dash_Back` (`z = -0.643` en vez de `> +0.25`) antes de exportar. Corregido en `generate_m7_f2_r15_clips.py` (`+24/+16/-24` en `Dash_Back` y `+18/+24/-22` en `GuardBreakStun`), logrando `Dash_Left.x = -0.539`, `Dash_Right.x = +0.539`, `Dash_Back.z = +0.643`, `M1_4.z = -0.987`, `DashAttack.z = -0.944`.
