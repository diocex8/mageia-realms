---
name: error-memory-guard
description: "Active error-learning and self-correction memory system. MUST be used before starting any phase/ticket and immediately whenever any mistake, test failure, bug, user correction, or unexpected behavior occurs. Records the root cause and prevention rule into kb/raw/ and kb/wiki/errores-conocidos.md so no agent (OpenCode or Google AI Studio) ever repeats the same mistake twice."
---

# Error Memory Guard (Aprender de cada error y no repetirlo jamás)

> **Propósito:** Convertir cada fallo, corrección del usuario o error técnico en una regla permanente e inquebrantable dentro de `kb/wiki/errores-conocidos.md`.

## 1. Cuándo se dispara esta Skill (Obligatorio)

1. **Antes de empezar cualquier tarea o fase (`Pre-Flight Check`):**
   - Leer `kb/wiki/errores-conocidos.md` para cargar en memoria todos los patrones que ya fallaron antes.
2. **En el instante en que ocurra cualquiera de estos eventos (`Post-Error Capture`):**
   - Un comando, build, dependencia o script falla.
   - Un test (`pytest`) o linter (`ruff` / `test_legibilidad_humana.py`) falla por un error en nuestro código.
   - El usuario corrige algo que hicimos o señala una mala práctica.
   - Descubrimos una limitación o trampa de entorno (Windows, Docker, Google AI Studio, SQLite, API de WhatsApp).

## 2. Protocolo Paso a Paso cuando ocurre un Error

Nunca parchar en silencio. Seguir estos 4 pasos:

1. **Diagnosticar la Causa Raíz:** ¿Por qué ocurrió exactamente el fallo y qué patrón mental equivocado lo causó?
2. **Registrar el incidente en `kb/raw/`:**
   - Crear o actualizar `kb/raw/YYYY-MM-DD-hallazgos-<fase>.md` con el síntoma exacto, la causa y la solución verificada.
3. **Inmortalizar la regla preventiva en `kb/wiki/errores-conocidos.md`:**
   - Añadir una regla numerada de 2 líneas:
     - **Patrón prohibido (Qué falló):** descripción exacta del error.
     - **Regla obligatoria (Cómo se hace siempre):** solución determinista verificada por test.
4. **Añadir un sub-test de regresión:**
   - Asegurar que exista un test automatizado que falle si algún agente intenta repetir ese patrón en el futuro.
