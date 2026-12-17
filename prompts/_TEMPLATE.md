# Plantilla de Autobrief (Uso Obligatorio — `AGENTS.md §8.4`)

```xml
<rol>
<Perspectiva experta en UNA frase — arquitecto Luau, diseñador UI/UX, auditor de seguridad, etc.>
</rol>

<contexto>
- Tarea/origen: <ticket o instrucción>
- Archivos leídos: <rutas reales>
- Rama actual: <git branch --show-current>
- Estado del gate antes de empezar: <verde/rojo + salida>
</contexto>

<objetivo>
<Resultado observable en 1-2 frases; qué debe existir al terminar>
</objetivo>

<entregables>
1. <ruta/exacta/archivo> — responsabilidad única, <= 220 líneas, funciones <= 30 líneas
2. <prueba o documento> — cómo se verifica
</entregables>

<restricciones>
- MUST: <obligatorio, con razón técnica>
- SHOULD: <deseable>
- MUST NOT: <prohibido — incluye anti-UI genérica y anti-exploit si aplica>
</restricciones>

<ejemplo_contraste>
- PATRÓN REQUERIDO: <cómo SÍ se hace>
- ANTI-PATRÓN: <cómo NO se hace>
</ejemplo_contraste>

<criterios_aceptacion>
1. `python main.py --check` → 4/4 PASS, exit 0
2. `python main.py --test` → N/N OK, exit 0
3. <comportamiento observable en Studio o documento cerrado>
</criterios_aceptacion>

<incertidumbre>
<Qué no está definido; preguntar o marcar como supuesto explícito. No inventar valores mágicos.>
</incertidumbre>

<resultado_real>
<!-- Completar SOLO al cerrar: comando → salida real. Nunca afirmar verde sin esto. -->
</resultado_real>
```
