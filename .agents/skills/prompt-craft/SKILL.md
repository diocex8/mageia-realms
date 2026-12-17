---
name: prompt-craft
description: "Reglas y plantillas para escribir prompts de élite basadas en la guía oficial de prompting de Claude (Anthropic), adaptadas al desarrollo profesional en Roblox Studio (Luau --!strict, UI/UX reactiva, combate Server-Authoritative, VFX/Audio y ForgeGUI). Úsala siempre al delegar tareas, orquestar subagentes o revisar una instrucción."
version: 2.0.0
---

# Prompt Craft — MAGEIA REALMS (Claude Prompt Engineering + Orquestador Roblox)

> Basado en la documentación oficial de Anthropic:
> - Prompting best practices: `https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/claude-prompting-best-practices`
> - Best practices for prompt engineering: `https://claude.com/blog/best-practices-for-prompt-engineering`
> - Prompt engineering overview: `https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/overview`

## Principio Central
Un prompt no es un deseo vago ("haz una UI de elementos bonita"): es un **contrato de ingeniería y diseño verificable**. Trata al agente o subagente como un ingeniero senior recién incorporado que domina Luau y Roblox Studio pero no conoce tus decisiones de proyecto: si no le especificas el servicio del `DataModel`, el archivo de tokens (`UITheme.luau`), las prohibiciones de seguridad y el comando que prueba el éxito, inventará el promedio genérico de internet.

---

## 1. Las 10 Leyes del Prompt Eficiente
1. **Criterio de éxito primero:** Define cómo se comprueba que el resultado es correcto (`python main.py --check` en verde + comportamiento observable en Studio).
2. **Claro y directo:** Inicia con verbo de acción + ruta exacta (`Implementa en src/Client/UI/HUDView.luau...`).
3. **Contexto y el *porqué*:** Explica por qué existe cada restricción (*"Usa `UnreliableRemoteEvent` para VFX porque animar en el servidor satura la red a >50 KB/s"*).
4. **Especificidad de Roblox Studio:** Nombra los servicios (`ReplicatedStorage`, `ServerScriptService`, `StarterPlayerScripts`), instancias (`CanvasGroup`, `UIScale`, `UIStroke`, `UIGradient`, `OverlapParams`) y tipos (`Types.luau`).
5. **Ejemplo bueno + Anti-ejemplo:** Muestra el patrón requerido junto al antipatrón prohibido.
6. **Estructura en bloques o XML:** `<rol>`, `<contexto>`, `<objetivo>`, `<entregables>`, `<restricciones>`, `<ejemplo_contraste>`, `<criterios_aceptacion>`.
7. **Rol de una frase:** Focaliza la perspectiva experta sin caricaturas.
8. **Permiso explícito para la incertidumbre:** *"Si falta un token en `UITheme.luau` o un campo en `SpellDefinitions.luau`, detente y pregúntalo o decláralo como supuesto explícito; no inventes valores mágicos."*
9. **Encadena tareas complejas (Chain of Tasks):** Nunca pidas en un solo prompt "UI + Combate Server + DataStore + VFX". Separa: (1) Tipos/Catálogo → (2) Servidor + Seguridad → (3) Cliente/UI + `UIAnimator` → (4) Gate de 3 Sub-tests.
10. **Exige autoverificación:** El agente debe contrastar su entrega contra los 3 Sub-tests y pegar la salida real del comando.

---

## 2. Plantilla Maestra para el Orquestador / Delegador

```xml
<rol>
Arquitecto de Sistemas Roblox / Desarrollador Luau (--!strict) / Diseñador UI-UX.
</rol>

<contexto>
- Proyecto: Mageia Realms (Arena Elemental Server-Authoritative)
- Rama activa: feat/m<N>-<tema>
- Contratos fuente de verdad: src/Shared/Types.luau, src/Shared/UITheme.luau, src/Shared/SpellDefinitions.luau
- Servicios DataModel: <ReplicatedStorage | ServerScriptService | StarterPlayerScripts | PlayerGui | Workspace>
</contexto>

<objetivo>
<Resultado observable en 1-2 frases>
</objetivo>

<entregables>
1. <src/ruta/Modulo.luau> (<= 220 líneas, funciones <= 30 líneas, <= 4 parámetros)
2. <tests/test_modulo.py> (verificación en los 3 Sub-tests)
</entregables>

<restricciones>
- MUST: Iniciar con `--!strict` y tipar todas las firmas y tablas exportadas.
- MUST: Consumir colores/tipografías/sonidos únicamente desde `UITheme.luau` y animaciones desde `UIAnimator.luau`.
- MUST: En el servidor, validar `typeof()`, anti-`NaN` (`v == v`), magnitud finita, rate-limit y estado autoritativo.
- MUST NOT: Hardcodear `Color3.fromRGB`, `Enum.Font` o `UDim2.fromOffset` en contenedores raíz de UI.
- MUST NOT: Usar `RemoteFunction:InvokeClient` ni ejecutar `TweenService` visuales en el servidor.
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: Contenedor `CanvasGroup` con `UIScale`, `UIAspectRatioConstraint`, borde `UIStroke` con `UIGradient` elemental y `UIAnimator.bindInteractiveButton`.
- ANTI-PATRÓN PROHIBIDO: `Frame` negro semitransparente plano con `UDim2.fromOffset(200, 50)` y botones sin estado hover/press.
</ejemplo_contraste>

<criterios_aceptacion>
1. `python main.py --check` devuelve 0 errores en los 3 Sub-tests.
2. Reporte en orden: Qué cambió → Por qué → Trade-offs → Salida real del gate → Dudas abiertas.
</criterios_aceptacion>
```

---

## 3. Checklist Antes de Enviar o Ejecutar un Prompt
- [ ] ¿El objetivo es un resultado observable en un archivo o instancia del `DataModel`?
- [ ] ¿Cité los contratos reales (`Types.luau`, `UITheme.luau`, `SpellDefinitions.luau`)?
- [ ] ¿Separé `MUST` / `SHOULD` / `MUST NOT`?
- [ ] ¿Incluí el ejemplo requerido y el antipatrón prohibido si toca UI/UX o VFX?
- [ ] ¿Es una sola rama y una sola responsabilidad?
- [ ] ¿Exigí `python main.py --check` con salida real?
