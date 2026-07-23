# GitHub Pages One-Pager — Design Spec

Date: 2026-07-23
Status: approved (brainstormed with visual mockups; direction B selected)

## Goal

A single, beautiful, hand-crafted landing page served via GitHub Pages that convinces a
developer in under a minute and routes them to install and to the in-repo docs. It is a
pitch + onboarding page, not a documentation site — deep docs remain the markdown files
in `docs/`.

Audience: developers already using Cursor or Claude Code who feel the pain of
unreliable agent output.

## Decisions

- **Format:** hybrid one-pager (pitch → how it works → install → doc links).
- **Tech:** one hand-written static `docs/index.html`. Self-contained: inline CSS,
  no build step, no frameworks, no CDN dependencies, no web fonts (system font stack;
  monospace stack for terminal blocks).
- **Hosting:** GitHub Pages, deploy-from-branch `master`, folder `/docs`.
  Add `docs/.nojekyll` to disable Jekyll processing so the markdown files in `docs/`
  are not auto-rendered. Enabling Pages is a one-time manual step in repo
  Settings → Pages (documented below for the human).
- **Doc links:** point to GitHub blob URLs
  (`https://github.com/guyiluz/coding-agent-harness/blob/master/docs/...`) where
  markdown renders properly. No attempt to serve markdown as HTML.
- **Visual direction:** "Modern SaaS" (option B of three mocked directions).
  Light theme, near-white background with soft indigo gradient accents
  (indigo `#4353ff` → purple gradient on key words), bold tight-tracked headings,
  floating white cards with soft borders/shadows, dark slate (`#0d1117`) inset
  sections for terminal blocks and the gates grid.

## Page Structure (top to bottom)

1. **Nav** — wordmark "⬡ coding-agent-harness"; anchor links (Why · How it works ·
   The loop · Install); GitHub link. Sticky, translucent.
2. **Hero** — badge "Works with Cursor + Claude Code"; headline **"Stop reviewing.
   Start steering."** with gradient accent; subline: an installable harness that turns
   any repo into an agent-ready workspace — where agents must prove their work before
   it lands. Two CTAs: "Install in one command" (anchor to install section), "View on
   GitHub". Below: decorative dark terminal card showing install + "7 gates armed ·
   5 agents ready".
3. **Problem** — label THE PROBLEM; heading "Agents fail in predictable ways";
   4 cards (edits before understanding · "done" without proof · relitigates old
   decisions · drowns in context) sourced from README "Why This Exists". Kicker line:
   **"The fix is not better prompts — it's a better repository."**
4. **Constitution** — dark section; label THE CONSTITUTION; heading "7 gates on every
   session"; 7-item grid, each gate with the failure it stops (from README table).
5. **The loop** — label THE LOOP; heading "Five roles, one pipeline"; horizontal
   pipeline: intake-planner → executor → reviewer → validator → you merge. Note on
   verdict states: APPROVED / REJECTED, PASS / FAIL / FLAGGED — raw output, never
   vibes. Humans merge; agents never do.
6. **What you gain** — cards from README "What You Gain": verification instead of
   vibes; your time moves up the stack; compounding memory; throughput without decay;
   portability (Cursor ↔ Claude Code); plus "pays for its overhead by killing
   re-exploration and rework".
7. **Install** — heading "Ready in one command"; the real command from README:
   `git clone https://github.com/guyiluz/coding-agent-harness /tmp/cah && bash
   /tmp/cah/scripts/install-harness.sh --tool cursor --yes`; copy button; notes:
   `--tool cursor|claude|both`; marker-managed (never clobbers existing
   `AGENTS.md`/`CLAUDE.md`); PowerShell installer for Windows. Secondary CTA
   "Read the docs →" (GitHub blob link to `docs/README.md`).
8. **Footer** — license note, links: GitHub · Docs · ADRs (`docs/decisions`) ·
   Backlog (`docs/HARNESS_BACKLOG.md`).

## Behavior / Interactivity

- Responsive: cards collapse to single column under ~640px; pipeline wraps.
- JS limited to: copy-to-clipboard on install command, smooth-scroll for anchors.
  No analytics, no external requests of any kind.
- Accessibility: semantic landmarks (header/main/section/footer), one `h1`,
  meaningful heading order, visible focus states, contrast ≥ WCAG AA.
- `<head>`: title, meta description, Open Graph/Twitter tags (no image required for
  v1), favicon as inline SVG data URI (⬡ glyph).

## Out of Scope (YAGNI)

Multi-page docs site, client-side markdown rendering, search, analytics, dark-mode
toggle, screenshots/video, custom domain, CI deploy workflow.

## Acceptance Criteria

1. `docs/index.html` and `docs/.nojekyll` exist on `master`; page opens correctly from
   a local file (`open docs/index.html`) with no console errors and no network
   requests to external hosts.
2. All 8 sections present in the order above; install command matches README exactly;
   copy button copies it.
3. All links resolve: GitHub repo URL, blob links to existing files
   (`docs/README.md`, `docs/decisions/`, `docs/HARNESS_BACKLOG.md`).
4. Page is readable and unbroken at 375px and 1440px widths.
5. README gains a link to the published site URL
   (`https://guyiluz.github.io/coding-agent-harness/`).

## Manual Step (human)

After merge: GitHub → repo Settings → Pages → Source: "Deploy from a branch" →
Branch `master`, folder `/docs` → Save. Site appears at
`https://guyiluz.github.io/coding-agent-harness/` within a few minutes.
