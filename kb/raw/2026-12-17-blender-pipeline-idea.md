---
tipo: raw
estado: crudo
tema: [blender, vfx, animacion, mapas, arte, ideas]
fuente: "idea.txt del dueño + mensaje del dueño en sesión 2026-12-17"
creado: 2026-12-17
validado: null
---

# Nota Cruda: Pipeline Blender para `Mageia Realms` (Ideas del Dueño)

## Idea / hallazgo
El dueño quiere usar **Blender** antes de diseñar los elementos y el mapa, con tres usos concretos:
1. **VFX de habilidades (Mesh VFX):** tornados, cortes de viento, ondas expansivas, esferas de energía y pilares de roca se modelan como mallas 3D deformadas en Blender; se importan a Roblox Studio y se animan por código (tamaño, rotación, transparencia) junto con partículas.
2. **Animaciones fluidas:** poses de lanzamiento de hechizos, combos cuerpo a cuerpo y vuelos se animan en Blender con cinemática inversa (IK), más rápido y expresivo que el editor nativo de Studio.
3. **Optimización y mapas:** arenas destruibles, estructuras elementales y objetos decorativos con muchos menos polígonos que `Parts` o `Unions`, para evitar lag con muchos jugadores lanzando ataques simultáneos.

Además (`idea.txt`): ForgeGUI puede ser sponsor; modelos tipo GPT 6.3 Astra generan assets sobresalientes por código y se pueden mezclar con Blender (el dueño lo hace en un juego de fútbol físico).

## Contexto
El dueño pidió leer `idea.txt`, añadirlo a `kb/ideas/`, asesorar sobre Blender y **todavía no definir el diseño de elementos ni el mapa** (viene después).

## Detalle paso a paso
- Registrado en [[ideas/BACKLOG]] como **IDEA-109**, **IDEA-110**, **IDEA-111** e **IDEA-112**.
- Restricciones técnicas verificadas contra fuentes oficiales en [[referencias/blender]].

## Relación con el proyecto
Afecta a `docs/ART_DIRECTION.md`, `src/Shared/ElementVFXProfile.luau`, `src/Client/VFXController.luau` y al diseño de la arena en `Workspace`.

## Siguiente paso
El dueño enviará la idea del mapa; con ella se cierra la dirección de arte y luego se ejecuta M1 como esqueleto lógico.
