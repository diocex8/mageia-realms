# 🤝 Protocolo de Comunicación Inter-Agentes (`Mageia Realms`)

> Orquestador (Dueño / Neon-style reviewer) ↔ Implementador (OpenCode / Subagentes).

## 1. Roles
| Agente | Rol | Responsabilidad |
|---|---|---|
| **Orquestador / Dueño** | Decide alcance, dirección de arte y prioridades | Aprueba o rechaza entradas, no cierra dudas ajenas |
| **OpenCode / Implementador** | Ejecuta fases en rama con TDD y gate verde | Reporta qué, por qué, trade-offs, evidencia y dudas |

## 2. Estructura
- `ESTADO_SINCRONIZACION.md`: tablero de 1 pantalla (fase, batuta, gate real, dudas).
- Entradas numeradas: `YYYY-MM-DD-NNN-<agente>-<tema>.md`.

## 3. Reglas por cambio relevante
1. Leer `kb/wiki/INDEX.md`, `kb/wiki/errores-conocidos.md` y el último `kb/output/` antes de tocar código.
2. Toda decisión de arquitectura, red, DataStore o arte se **discute antes de implementar**.
3. Cerrar con: qué cambió, por qué, alternativas descartadas, verificación real, dudas abiertas.
4. Una duda solo se marca resuelta por otro agente o el dueño.
