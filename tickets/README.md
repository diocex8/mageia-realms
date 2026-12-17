# 🎫 tickets/ — Tablero de Ejecución (`Mageia Realms`)

> Flujo obligatorio: `backlog/ → hacer/ → done/`.
> Cada ticket ejecuta una fase de `PLANNING.md §6`. Ningún ticket pasa a `done/` sin superar los **3 Sub-tests (`python main.py --check`)** y actualizar `kb/output/` + `ESTADO_SINCRONIZACION.md`.

## Convención
- 1 ticket = 1 fase (`F0`, `M1`–`M6`).
- No iniciar un ticket hasta que su `depende_de` esté en `done/`.
- Si durante la implementación surge una contradicción con `PLANNING.md` → **detenerse, discutir y actualizar `PLANNING.md` primero**.
