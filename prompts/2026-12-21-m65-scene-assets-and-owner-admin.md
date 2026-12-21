# Autobrief — Escena `default.project.json` + Assets HUD v1.2 + Panel Admin de Dueño (`2026-12-21`)

## ROL
Arquitecto de Sistemas Roblox / Desarrollador Luau (`--!strict`, Server-Authoritative, `roblox-security`, `MagitecKit`).

## CONTEXTO
- Rama activa: `feat/m65-scene-assets-and-owner-admin` desde `main` (`e1b29da`).
- Auditoría real de `build.rbxlx` detectó:
  1. Faltan `Lighting/Sky`, `Lighting/Blur` y `SoundService/Master` (`SFX_Combat`, `SFX_UI`, `Ambience`, `Music`) definidos en `PLANNING.md §1` y `AGENTS.md §3.2`.
  2. Los 5 PNGs HUD nuevos (`assets_src/exports/hud_*.png`) requieren subida en `Mageia Realms Dev` (`placeId: 81626108076219`) para sustituir los 4 `"rbxassetid://0"` y el viejo `OctagonMedallion` en `src/Shared/AssetManifest.luau`.
  3. El Dueño (`UserId = 11951841447`) requiere un **Owner Admin Panel** seguro y autoritativo para probar todos los elementos, logos, rangos de maestría (`Lv. 1→50`), economía, boons, drops y estados sin romper `19/19` remotos de combate ni exponer privilegios a jugadores normales.

## OBJETIVO
1. Completar `default.project.json` con `Lighting/Sky`, `Lighting/Blur`, `SoundService` (`SoundGroups`) y `ReplicatedStorage/AdminRemotes`.
2. Implementar el Owner Admin Panel (`OwnerAdminRules`, `OwnerAdminService`, `OwnerAdminModal`) con validación estricta server-authoritative, 0 privilegios para usuarios no autorizados y estética 100% `MagitecKit`/`ModalKit`/`UITheme`.
3. Subir los 5 PNGs `hud_*.png` en `Mageia Realms Dev` (`placeId: 81626108076219`), actualizar `AssetManifest.UI`, sincronizar el código y reconstruir `build.rbxlx`.

## ENTREGABLES
1. `default.project.json` + `build.rbxlx` regenerado.
2. `src/Shared/Logic/OwnerAdminRules.luau` (pura en Lune, `table.freeze`).
3. `src/Server/OwnerAdminService.luau` + helper `CombatService.refillPlayer` + hook en `src/Server/Init.server.luau`.
4. `src/Client/UI/OwnerAdminModal.luau` + hook en `src/Client/Init.client.luau`.
5. `tests/luau/m65_owner_admin.spec.luau` (pruebas unitarias de seguridad y autorización en Lune).
6. `src/Shared/AssetManifest.luau` actualizado con los 5 `rbxassetid://...` tras abrir `Mageia Realms Dev`.

## RESTRICCIONES
- MUST: `--!strict`, `<= 220` lín./archivo, `<= 30` lín./función, `<= 4` params, `table.freeze`, `.Destroying`, 100% inglés en UI (`ADR-004`).
- MUST: Validación server-authoritative en cada `OnServerEvent` (`isAuthorized`, `typeof`, anti-`NaN`, rate-limit, whitelist de comandos).
- MUST: Conservar `ReplicatedStorage/Remotes` en `19/19` exactos (el remoto admin va en `ReplicatedStorage/AdminRemotes`).
- MUST NOT: Modificar `tests/test_*.py` (`ADR-004`), editar scripts en Studio vía MCP (`ADR-001`), ni usar primitivas UI fuera de `MagitecKit`/`ModalKit` (`ARCH-02`).

## CRITERIOS DE ACEPTACIÓN
1. `python main.py --check` (`4/4 PASS`), `python main.py --check-arch` (`5/5 PASS`), `python main.py --test` (`93/93 OK`).
2. `stylua --check src/ tests/luau/` (0 diffs), `selene src/` (`0/0/0`), `lune` `8/8` specs `100% PASS` (incluyendo `m65_owner_admin.spec.luau`).
3. `rojo build default.project.json -o build.rbxlx` (EXIT 0) + Play Solo Studio MCP `tools/qa_play_solo_matrix.lua` (`0 FAIL`) + verificación real de `OwnerAdminModal` + `AdminCommandRequest`.
4. Subida de 5 PNGs HUD en `Mageia Realms Dev` (`placeId: 81626108076219`) y merge `--no-ff` a `origin/main`.

## INCERTIDUMBRE
- La subida de los 5 PNGs vía Open Cloud requiere que el Dueño abra `Mageia Realms Dev` (`placeId: 81626108076219`) en Roblox Studio (ya que `build.rbxlx` local devuelve `PLACE_NOT_PUBLISHED` y `close_place` bloquea Studio).
