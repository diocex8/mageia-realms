# 🧪 Sistema de Testing y Auditoría de los 3 Sub-tests (`Mageia Realms`)

> Basado en la Regla de Oro de `std agent` y `auto-cotization`, adaptada a Luau `--!strict`, seguridad anti-exploit de Roblox y diseño UI/UX anti-genérico.

---

## 1. Los 3 Sub-tests Automatizados (`python main.py --check`)

### Sub-test 1: Contratos Luau (`--!strict`), Datos de Hechizos y Casos Borde
- Verifica que el 100% de los archivos `.luau` en `src/` declaren `--!strict` en su primera línea.
- Verifica que todo `ModuleScript` en `src/Shared/` retorne una tabla tipada o congelada (`table.freeze`).
- Valida la integridad cruzada entre `SpellDefinitions.luau`, `UITheme.luau`, `ElementVFXProfile.luau` y `AssetManifest.luau`:
  - Todo elemento en `SpellDefinitions` tiene su paleta en `UITheme.Elements` y su perfil de 4 fases (`Windup`, `Release`, `Travel`, `Impact`) en `ElementVFXProfile`.
  - Todo hechizo tiene `manaCost > 0`, `cooldownSeconds > 0`, `baseDamage >= 0` y `slot` entre `1` y `5`.

### Sub-test 2: Seguridad Roblox Anti-Exploit (Server-Authoritative)
- Escanea todos los scripts de `src/Server/`:
  - **Prohibición absoluta de `InvokeClient`:** Falla si aparece `:InvokeClient(` en cualquier archivo del proyecto.
  - **Validación obligatoria de `OnServerEvent`:** Todo manejador de `OnServerEvent` debe incluir validación de tipos (`typeof`) y protección anti-`NaN` o delegar al validador central de payloads.
  - **Cero efectos visuales pesados en servidor:** Falla si un script en `src/Server/` instancia `TweenService:Create` sobre propiedades visuales o llama a `:Emit(` directamente en el servidor.

### Sub-test 3: Auditoría de Legibilidad Humana (`clean-code`) y Anti-UI Genérica
- **Límites estructurales para lectura humana en < 2 minutos:**
  - Máximo **220 líneas** por archivo `.luau`.
  - Máximo **30 líneas** por función `function ... end`.
  - Máximo **4 parámetros** por función.
  - Prohibidos los nombres crípticos (`x`, `tmp`, `data2`, `proc`, `tbl`, `val1`).
- **Reglas Anti-UI Genérica:**
  - Ningún archivo fuera de `src/Shared/UITheme.luau` y `src/Shared/ElementVFXProfile.luau` puede contener llamadas crudas a `Color3.fromRGB(` o `Enum.Font.`.
  - Todo módulo de vista en `src/Client/UI/` debe referenciar `UITheme` y `UIAnimator`.

---

## 2. Matriz de Pruebas en Roblox Studio (Antes de Cerrar Cada Fase M1–M6)

| # | Escenario de Prueba | Herramienta en Studio | Resultado Esperado |
|---|---|---|---|
| 1 | **Spam de Teclas 1–5 en Ráfaga (20 pulsaciones/s)** | Play Solo + Output | `InputController` filtra localmente; `CombatService` aplica rate-limit sin errores ni doble cobro de maná. |
| 2 | **Payload Malicioso desde Cliente (`NaN`, `math.huge`, `spellId` inexistente)** | Command Bar / MCP | `CombatService` rechaza el paquete en silencio o registra intento inválido sin dañar el estado del servidor. |
| 3 | **Casteo bajo Estado Alterado (`Stun` / `Freeze`)** | 2-Player Local Server | El servidor bloquea el lanzamiento aunque el cliente intente forzar `FireServer`. |
| 4 | **Escalado en Móvil (iPhone 14 / Android 360x800)** | Device Simulator | `DeviceSafeInsets` evita el notch; `ScreenScaler` mantiene botones ≥ 48px; los iconos conservan proporción 1:1. |
| 5 | **Escalado en 4K / Ultrawide (2560x1440)** | Device Simulator | `UIScale` escala `UIStroke.Thickness` y textos proporcionalmente; la hotbar permanece centrada. |
| 6 | **Latencia Alta (`200 ms` Ping)** | Network Simulator | El `Windup` local inicia al instante; la confirmación del servidor llega sin tirones bruscos de cámara. |
| 7 | **Desconexión a Mitad de un Hechizo (`PlayerRemoving`)** | Local Server | El servidor limpia el estado del jugador, cancela proyectiles pendientes y libera el session-lock del `DataStore`. |
