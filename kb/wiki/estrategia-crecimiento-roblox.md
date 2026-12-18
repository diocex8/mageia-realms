---
tipo: wiki
estado: validada
tema: [crecimiento, roblox, algoritmo, retencion, monetizacion, liveops, kpis]
fuente: "Roblox Creator Hub (Home Recommendations / RFY 28-day window) + benchmarks ecosistema Roblox (2025-2026)"
creado: 2026-12-17
validado: 2026-12-17
---

# Estrategia de Crecimiento, Algoritmo de Recomendados y Monetización (`Mageia Realms`)

> **Resumen en 1 línea:** Cómo diseña y opera *Mageia Realms* sus sistemas de onboarding, retención, social co-play, LiveOps y monetización para entrar y escalar en el algoritmo **Recommended for You (RFY)** de Roblox (ventana de 28 días).

---

## 1. Cómo funciona el Algoritmo de Recomendados de Roblox (Verificado)
El sistema **Recommended for You (RFY)** evalúa en dos fases (**Retrieval → Ranking**) sobre una **ventana móvil de 28 días** (anteriormente 7 días), contabilizando **únicamente tráfico orgánico desde Home Recommendations** (el tráfico pagado/ads/enlaces externos se filtra del puntaje de ranking para evitar comprar posiciones).

### Señales exactas del algoritmo y cómo las atacamos en *Mageia Realms*
| Señal RFY | Qué mide | Cómo la maximiza *Mageia Realms* |
|---|---|---|
| **QPTR** *(Qualified Play-Through Rate)* | % de usuarios que ven la miniatura en Home, hacen clic y juegan una sesión real. | Miniaturas limpias de alto contraste (Fantasía Arcana luminosa + círculo mágico + acción clara, sin texto amontonado) + A/B testing de thumbnails. |
| **First Play Bounce Rate** | % de jugadores que salen en los primeros segundos/minutos. | **Onboarding de 60 segundos:** el nuevo jugador entra con **`100 Runas Básicas` + `100 Esencias`**, elige su 1er Elemento en SafeZone, desbloquea 2 hechizos al instante y prueba su magia contra un Cristal de Práctica con recompensa inmediata. Protección anti-spawnkill hasta Nv. 5 (opcional/salible). |
| **Playtime / User** *(tope diario de beneficio: **60 min/día**)* | Profundidad de sesión. | Bucle diseñado para sesiones gratificantes de **25–45 min** (NO farmeo AFK infinito): **Anomalías de Maná / Eventos de Mapa** cada 6–8 min (Lluvia de Runas, Guardián Elemental, Clima Arcano). |
| **Play Days / User** *(en 28 días)* | Cuántos días distintos regresa el jugador. | Misiones diarias cortas (10 min), racha semanal de Runas, árbol de Dominio Elemental (Nv. 1→50), Fusiones bifurcadas y **actualizaciones quincenales** (nuevo elemento, variación, mapa o evento). |
| **Intentional Co-Play Days** | Días en los que el jugador entra y juega con amigos. | Sistema de **Escuadrón/Party** (sin fuego amigo, +15% Esencias en grupo), portales **2v2**, jefes cooperativos en el mapa central y **regalar Gamepasses** a amigos. |
| **Spend Days & Robux Spent** | Frecuencia y valor económico por usuario (pesa una vez cubierta la retención base). | Matriz escalonada sin Pay-to-Win tóxico: micro-compras cosméticas, Gamepasses de comodidad/progreso, Pase de Temporada y packs de Runas (todo elemento desbloqueable jugando). |

---

## 2. Benchmarks Reales del Ecosistema Roblox y Metas de *Mageia Realms*

| Métrica | Mediana (P50) | Top 10% (P90) | Top 1% (P99) | Meta Lanzamiento *Mageia Realms* |
|---|---|---|---|---|
| **Retención Día 1 (D1)** | ~10.3% | ~15.9% | ~22.2% | **≥ 16%** (territorio Top 10%) |
| **Retención Día 7 (D7)** | ~1.6% | ~4–5% | ~9.1% | **≥ 6%** |
| **Retención Día 30 (D30)** | ~0.5% | ~2% | ~4.7% | **≥ 3%** |
| **Duración de sesión** | ~9.8 min | ~15 min | 21+ min | **≥ 20 min** (objetivo 25–45 min) |
| **Sesiones / día (activos)** | ~1.56 | ~2.5 | 3.2–8+ | **≥ 2.2 sesiones/día** |
| **Conversión a pagador** | ~3.8% *(rango sano 2–8%)* | ~5–6% | 8%+ | **≥ 4.5%** |
| **ARPPU** | ~$0.70 | ~$2.33 | $55+ | **≥ $2.50** (escalando con Season Pass + Skins) |

---

## 3. Ganchos Orgánicos (Rejugabilidad Sin Sentirse Forzado)
1. **Grimorio / Emblema Vivo (Prestigio Visual):** tu progreso de Dominio y Fusiones se refleja en el diseño del círculo mágico al castear y en un grimorio/aura visible en la SafeZone. Los nuevos ven a un veterano invocar un círculo de Fusión y quieren conseguirlo de forma orgánica.
2. **Anomalías de Maná (Eventos Emergentes cada 6–8 min):** el cielo cambia con `TweenService` en `Lighting`, suena una campana rúnica y ocurre un evento vivo (caída de **Runa Intermedia/Maestra** en un templo, **Guardián Elemental** cooperativo con recompensas por contribución de daño, o tormenta elemental que potencia un elemento).
3. **Bounties y Rachas Naturales:** un jugador con racha de 5+ derrotas recibe un aura visible y un **Bounty de Esencias + Runa**, creando objetivos dinámicos en cada servidor sin pop-ups invasivos.
4. **Dojo con Medidor de DPS en SafeZone:** permite probar combinaciones mixtas de hotbar y builds del árbol contra un cristal de práctica mientras esperas amigos o planeas tu próxima Fusión.
5. **Cadencia LiveOps (Estudios Top Roblox):** lanzar el MVP pulido con **4 Elementos + 2 Fusiones** y publicar actualizaciones pequeñas/medianas **cada 2 semanas** (1 nueva Fusión, 1 variación, 1 evento de temporada o ajuste de balance) para reactivar notificaciones y sostener la ventana de 28 días.

---

## 4. Arquitectura de Monetización Sana (Alta Conversión, Cero P2W Tóxico)
| Categoría | Productos | Por qué funciona sin romper retención |
|---|---|---|
| **Gamepasses (permanentes)** | `2x Esencias`, `2x Dominio/XP`, `Ranuras Extra de Presets de Build` (3–5 loadouts guardables), `VIP` (aura + título + cofre diario), `Servidor Privado + Herramientas Dojo`. | Ahorran tiempo y dan comodidad/identidad a jugadores frecuentes sin volverlos invencibles en PvP. |
| **Dev Products (recurrentes — suben *Spend Days*)** | Packs de **Runas** (Básicas / Intermedias / Maestras), **Skins de Círculos Mágicos y Finishers**, **Auras/Títulos de Temporada**, **Pase de Temporada**, y **Regalar Gamepasses** a otro jugador. | Genera compras repetidas (cosméticos + regalos sociales), manteniendo el 100% de elementos obtenibles jugando. |

---

## Relacionadas
- `docs/GDD.md` · `PLANNING.md` · `kb/wiki/INDEX.md` · `kb/ideas/BACKLOG.md`
