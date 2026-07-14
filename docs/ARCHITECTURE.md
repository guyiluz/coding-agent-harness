# Architecture: Discovery and Boundaries

This file is a template shell. On install, the target project fills the marked sections.
The rules section applies everywhere.

## Project Map  <!-- fill on install -->

Top-level domains/packages, one line each on responsibility. The Doc column links the
area's nested `AGENTS.md` (template: `templates/area-doc.md`) once it exists — this is
how area docs stay reachable from the root map.

| Path | Domain | Responsibility | Doc |
|---|---|---|---|
| _fill_ | | | `<path>/AGENTS.md` or — |

## Layering  <!-- fill on install -->

Allowed dependency direction between layers (e.g. Types → Config → Repo → Service → UI).
Cross-cutting concerns enter through one named interface. Anything else is disallowed.

## Boundary Rules (always apply)

- Dependencies point one direction; no cycles between domains.
- Parse and validate data at boundaries; interiors trust their inputs.
- Prefer dependencies simple enough to reason about in-repo ("boring" wins).
- Shared helpers live in shared packages — no hand-rolled duplicates per domain.
- One file, one responsibility. A file that needs scrolling to summarize is too big.
- Structural violations are review-REJECT reasons, not style suggestions.

## Discovery Procedure (for agents entering unmapped code)

1. Read this file's Project Map. Missing/stale → flag to doc-gardener, then explore.
2. Locate the domain owning your change; read only that domain's code and adjacent tests.
3. Note discovered boundaries here in the same change (doc sync gate).
