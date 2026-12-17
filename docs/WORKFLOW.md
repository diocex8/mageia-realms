# 🔄 Flujo Paso a Paso para Crear y Evolucionar el Juego (`Mageia Realms`)

> Metodología disciplinada de 8 pasos por cada sistema o fase (`M1`–`M6`) para garantizar velocidad, 0 bugs de replicación y 0 estética genérica.

> ## ⛔ REGLA 0 — ANTES DE TODO: TRABAJAR EN UNA RAMA APARTE, NUNCA EN `main`
> **No se escribe, edita, borra ni commitea nada en `main`.** Antes de leer archivos, mover tickets, crear autobriefs, invocar skills o ejecutar cualquier comando de cambio, el agente debe crear su rama. `main` solo recibe merges verificados con gate verde.
> - Features / fases: `git checkout -b feat/m<N>-<tema>`
> - Correcciones: `git checkout -b fix/<tema>`
> - Herramientas / documentación estructural: `git checkout -b chore/<tema>`
> - Excepción única: micro-ediciones de documentación (`*.md`, `kb/`, `tickets/`, `bitacora-agentes/`) pueden ir directas a `main` **solo si no tocan código**.
> - Verificación obligatoria: `git branch --show-current` debe devolver el nombre de la rama, nunca `main`.

```text
[0. RAMA APARTE] ──▶ [1. Idea / Ticket] ──▶ [2. Contrato Shared] ──▶ [3. Server Authority] ──▶ [4. Client UI / VFX]
                                                                                  │
[7. Merge + Cierre KB] ◀── [6. Playtest Studio MCP] ◀── [5. Gate 3 Sub-tests] ◀───┘
```

## Paso 0: Crear la Rama (Antes de Cualquier Otra Acción)
1. Verificar estado limpio: `git status -sb`.
2. Crear la rama con el prefijo correcto: `git checkout -b feat/m<N>-<tema>` / `fix/<tema>` / `chore/<tema>`.
3. Confirmar: `git branch --show-current` debe mostrar la rama nueva, **nunca `main`**.
4. Solo entonces continuar al Paso 1. Si ya había cambios en `main`, la nueva rama los lleva consigo y se commitean allí, nunca en `main`.

## Paso 1: Selección de Ticket y Lectura de Contexto (`< 2 min`)
1. Leer `kb/wiki/INDEX.md`, `kb/wiki/errores-conocidos.md` y `contexto-agentes/bitacora-agentes/ESTADO_SINCRONIZACION.md`.
2. Mover el ticket activo de `tickets/backlog/` a `tickets/hacer/`.
3. Confirmar otra vez que la rama activa no es `main`.

## Paso 2: Diseño de Contratos y Tokens en `src/Shared/`
1. Definir o ampliar los tipos exportados en `src/Shared/Types.luau` (`--!strict`).
2. Si es un hechizo o elemento: declararlo en `src/Shared/SpellDefinitions.luau` y su perfil visual/sonoro en `src/Shared/ElementVFXProfile.luau`.
3. Si es un componente UI: verificar que todos sus colores, gradientes, bordes y fuentes existan en `src/Shared/UITheme.luau`.

## Paso 3: Lógica Autoritativa en `src/Server/` (TDD Rojo → Verde)
1. Escribir primero la prueba en `tests/` verificando el contrato y las reglas anti-exploit (Sub-test 1 y Sub-test 2).
2. Implementar el servicio en `src/Server/` validando `typeof()`, anti-`NaN` (`v == v`), magnitud finita, rate-limit, maná, cooldown y estado no-aturdido.
3. Emitir eventos visuales a los clientes mediante `UnreliableRemoteEvent` (`ReplicateSpellVFX`), nunca animando partículas en el servidor.

## Paso 4: Presentación, UI Reactiva y VFX en `src/Client/`
1. Para UI: montar instancias usando `CanvasGroup`, `UIScale`, `UIAspectRatioConstraint`, tokens de `UITheme` y microinteracciones de `UIAnimator`.
2. Para VFX/Audio: implementar las 4 fases (`Windup`, `Release`, `Travel`, `Impact`) leyendo `ElementVFXProfile` y variando el pitch de sonido entre `0.92` y `1.08`.
3. Asegurar limpieza de conexiones y tweens en `.Destroying`.

## Paso 5: Ejecución del Gate Automatizado (`python main.py --check`)
1. Correr `python main.py --check` y `python main.py --test`.
2. Si falla cualquiera de los **3 Sub-tests** (Contratos `--!strict`, Seguridad Anti-Exploit o Legibilidad Humana ≤ 30 líneas/función y Anti-UI Genérica), refactorizar antes de continuar.

## Paso 6: Verificación Interactiva en Roblox Studio (vía MCP)
1. Sincronizar con Studio (`rojo` / MCP).
2. Probar en **Device Simulator** (PC `1920x1080` + Teléfono móvil) y **Network Simulator** (`200 ms` ping).
3. Verificar que la consola `Output` de Studio tenga 0 errores y 0 advertencias.

## Paso 7: Cierre Documental y Merge a `main` (`AGENTS.md §9`)
1. Registrar hallazgos en `kb/raw/`, promover patrones validados a `kb/wiki/` y crear el entregable en `kb/output/`.
2. Mover el ticket a `tickets/done/`, registrar entrada en `contexto-agentes/bitacora-agentes/` y actualizar `ESTADO_SINCRONIZACION.md`.
3. Hacer merge limpio a `main`: `git checkout main && git merge --no-ff feat/m<N>-<tema>`.
