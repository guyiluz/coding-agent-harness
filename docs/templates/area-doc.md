# <area path> — Area Map

<!-- This file is a nested AGENTS.md. It lives in the area's folder, next to the code.
     Copy to <area>/AGENTS.md and fill. Keep ≤60 lines — map, not manual. -->

## Purpose

One paragraph: what this area does and for whom. Product intent, not implementation.

## Public Surface

What the rest of the codebase may use from here. Everything else is internal.

| Export | Kind | Contract |
|---|---|---|
| _fill_ | function / type / endpoint | one line |

## Boundaries

- Depends on: <areas/layers this may import>
- Must not import: <forbidden edges per docs/ARCHITECTURE.md>
- Cross-cutting concerns enter via: <named interface>

## Local Commands

Only if this area has commands beyond docs/TOOL_REGISTRY.md (own test filter, dev server).

## Key Decisions

Link `docs/decisions/` entries that shaped this area. One line each on why it matters here.

## Gotchas

Non-obvious constraints future agents must know before editing here.
