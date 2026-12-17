---
id: M4
titulo: "Persistencia (PlayerDataService con Session-Lock), Drops de Shards y Modal de Selección de Elementos"
estado: backlog
depende_de: ["M3"]
---

# M4 — DataStore con Session-Lock, Economía de Shards y `ElementSelectModal`

## Entregables
- [ ] `src/Server/PlayerDataService.luau` (carga, guardado en `PlayerRemoving` y `BindToClose`, session-locking).
- [ ] `src/Client/UI/ElementSelectModal.luau` (apertura con `Enum.EasingStyle.Back` + `Lighting.BlurEffect`).
