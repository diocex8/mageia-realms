---
name: clean-code
description: "This skill embodies the principles of \"Clean Code\" by Robert C. Martin (Uncle Bob) plus the project's mandatory Human Readability Self-Audit. Use it to transform \"code that works\" into \"code that is clean and readable by humans in under 2 minutes.\""
---

# Clean Code & Human Readability Skill

> "Code is clean if it can be read, and enhanced by a developer other than its original author." — Grady Booch

## Mandatory Human Readability Self-Audit (Before Committing Any Module)

Every module in this project MUST pass these 5 questions in its test/review cycle:
1. **¿Este código es legible para un humano en < 2 minutos?** (Top-down narrative, zero arcane one-liners or over-engineered metaprogramming).
2. **¿Estoy usando buenos nombres y filtros?** (Functions use explicit verbs: `filtrar_contexto_por_cliente`, `clasificar_tamano_pedido`; variables reveal domain meaning: `volumen_m3`, `es_pedido_mayorista`).
3. **¿Es fácil de entender para los demás?** (Each function does ONE thing, <= 25 lines, max 3 arguments or a clear `dataclass`/`TypedDict`/`Pydantic` model).
4. **¿Es eficiente este código?** (O(1)/indexed lookups, parameterized SQL, zero N+1 queries, async I/O without blocking).
5. **¿Se puede mejorar o simplificar?** (KISS, YAGNI: remove dead code, premature abstractions, and redundant wrappers).
