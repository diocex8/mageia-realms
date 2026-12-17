---
tipo: referencia
estado: validada
origen: "Roblox/creator-docs — art/modeling/specifications.md, art/modeling/export-requirements.md, parts/meshes.md, studio/importer.md"
creado: 2026-12-17
---

# Referencia Técnica: Blender → Roblox Studio (Restricciones Verificadas)

> Fuente primaria: documentación oficial de Roblox Creator Docs (CC-BY 4.0). Ver `kb/docs/roblox/SOURCES.md`.

| Tema | Regla oficial verificada | Implicación para `Mageia Realms` |
|---|---|---|
| **Presupuesto de malla** | Un `MeshPart` individual **no puede superar 20.000 triángulos**. | Un tornado o un pilar se exporta como malla separada; nunca fusionar todo el VFX en una sola malla. |
| **Formato de exportación** | Exportar `.fbx` (también acepta `.gltf`/`.obj`). **Path Mode = Copy** + **Embed Textures** activado. | Las texturas viajan dentro del FBX; se evitan texturas rotas al importar. |
| **Escala** | En Blender: **Transform → Apply Scalings = FBX Unit Scale**. | Evita que el hechizo llegue 100× más grande a Studio. |
| **Armatura** | Desactivar **Add Leaf Bones**. Congelar transformaciones: escala `1,1,1` y rotación `0,0,0`; hueso raíz en `0,0,0`. | Necesario para que los huesos importados sean poseables en Studio. |
| **Influencias de vértice** | Máximo **4 huesos por vértice**; **sin influencias en el hueso Root**. | Limita el peso de la malla en pases de skinning. |
| **Animación** | Solo **1 pista de animación por export FBX**; para varias, exportar archivos separados. Activar **Bake Animation** solo si se exporta animación. | Un archivo FBX por hechizo/pose; se reproducen desde Luau con `Animator:LoadAnimation`. |
| **Huesos en Studio** | Los huesos importados se representan como instancias `Class.Bone` y afectan **solo la apariencia, no la colisión**. | La hitbox la calcula `HitboxService` en el servidor; nunca confiar en la malla animada para daño. |
| **Texturas / PBR** | Studio permite una textura en `MeshPart.TextureID` o hasta 4 mapas PBR (color, rugosidad, reflectividad, normal). | Define el look de cada elemento sin depender de luces caras en Studio. |
| **Importador** | El **Importer** de Studio acepta mallas con PBR, rigging, skinning y animación. El **Asset Manager** (importación masiva) **no** soporta esas mallas. | Usar siempre el Importer para VFX y rigs; el Asset Manager solo para imágenes/audio. |
| **Moderación** | Los assets importados pasan revisión antes de ser visibles en juegos publicados. | Prototipar en.place privado; publicar solo cuando el arte esté cerrado. |
