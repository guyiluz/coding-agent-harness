# coding-agent-harness

A repository harness for coding agents. Turn any repo into an agent-ready workspace
for **Cursor** and **Claude Code**.

The app is what users touch. The harness is what agents touch: where to start, how work
is classified, what proof "done" requires, and which decisions future agents inherit.

## Why This Exists

Coding agents fail in predictable ways when dropped into a repo built for humans:

- **They edit before understanding intent.** The product contract lives in someone's
  head or a chat thread, so the agent optimizes for the literal prompt, not the product.
- **They claim "done" without proof.** Absent an explicit proof obligation, a
  plausible-looking diff and a confident summary pass for completion — silent
  hallucination.
- **They re-derive (or contradict) old decisions.** Tradeoffs settled months ago get
  relitigated because nothing in the repo records them.
- **They drown in context.** Bulk-reading docs and history dilutes attention exactly
  when precision matters most; reasoning quality drops as the window fills.
- **Constraints in prompts drift.** A rule stated in chat is gone next session. Only
  the repo persists.

The fix is not better prompts — it is a better repository. This project packages that
fix as an installable layer: a map, a constitution, a set of role-separated subagents,
and a knowledge base that makes the repo itself the system of record.

## How It Works

Three mechanisms, layered:

**1. Progressive disclosure.** `AGENTS.md` (≤100 lines) is the single entry point — a
table of contents, never an encyclopedia. It points into `docs/`, where each concern
lives in its own file (intake classification, proof matrix, architecture boundaries,
allowed commands, glossary). Agents open only what the task needs, keeping context
sharp instead of saturated.

**2. A constitution with 7 gates.** One always-applied rule (Cursor: `.cursor/rules/harness.mdc`;
Claude Code: a managed block in `CLAUDE.md`) binds every session:

| # | Gate | Stops |
|---|---|---|
| 1 | Read order — map first, fetch on demand | context flooding |
| 2 | Intake before code — classify tiny / normal / high-risk | editing before understanding |
| 3 | Route by phase — separate agent per role | self-review blindness |
| 4 | Proof before done — validation report, raw output only | silent hallucination |
| 5 | Capture decisions — ADR per durable tradeoff | relitigating the past |
| 6 | Doc sync — behavior change updates docs in same change | knowledge rot |
| 7 | No auto-merge — PRs only, humans arbitrate | unsupervised landing |

**3. Role-separated subagents.** Execution, critique, and verification run in separate
contexts so failures surface as explicit states instead of smooth narratives:

- `intake-planner` — classifies work, writes the story packet. Never edits code.
- `executor` — implements exactly what the packet says.
- `reviewer` (read-only) — adversarial; must end with `VERDICT: APPROVED` or `REJECTED`.
- `validator` (read-only) — runs the proof commands, records raw output; a missing
  command is `FLAGGED`, never improvised around.
- `doc-gardener` (background) — sweeps for doc drift and golden-principle violations.

The loop: `/intake` → story packet → executor → reviewer loop until APPROVED →
validator report (PASS / FAIL / FLAGGED) → human merges. Agents never merge.

## The Workflow, End to End

The working model this harness adopts: **humans steer, agents execute.** You stop
writing code directly; you specify intent, answer judgment calls, and merge. The
agents do everything else — inside the gates. A feature request walks through like
this:

1. **Intake** (`/intake`): you describe the work in one or two sentences. The
   intake-planner restates it, classifies risk (tiny / normal / high-risk), and writes
   a story packet — testable acceptance criteria plus a proof plan naming the exact
   commands that will demonstrate each one. Ambiguity surfaces here as open questions
   for you, not as guesses buried in code. High-risk work stops for your design
   approval before anything executes.
2. **Execute**: the executor implements the packet — no more, no less — inside the
   architecture boundaries, recording progress and decisions in the packet file (not
   chat, so any future session can resume).
3. **Review loop**: the read-only reviewer attacks the diff against the acceptance
   criteria, the gates, and the golden principles. REJECTED verdicts go back to the
   executor; the loop runs until APPROVED. You are not the linter anymore.
4. **Validate**: the read-only validator runs the proof plan and writes a report with
   raw command output. PASS closes the story; FAIL loops back; FLAGGED means "could
   not prove" and stops — it is never talked into a pass.
5. **Merge**: you read a packet, a verdict, and a report — minutes, not an
   afternoon of diff-reading — and merge. Meanwhile `/garden` and `/document` keep
   docs matching reality and grow a nested `AGENTS.md` map in each substantial area.

## What You Gain

- **Verification instead of vibes.** "Done" is a validation report with raw output,
  not an agent's confident summary. Failure states are explicit (REJECTED / FAIL /
  FLAGGED), so hallucinated success has nowhere to hide.
- **Your time moves up the stack.** Human attention goes to intent, judgment calls,
  and merge decisions — the parts only you can do. Review effort shifts agent-to-agent.
- **Compounding memory.** Decisions, packets, and area maps accumulate in the repo.
  Every future agent session — and every new teammate — inherits them instead of
  rediscovering them.
- **Throughput without decay.** Boundaries and golden principles are enforced on every
  change, so speed doesn't rot the architecture; drift gets swept continuously instead
  of in painful cleanup bursts.
- **Portability.** The same workflow runs in Cursor and Claude Code from one shared
  core — switching tools doesn't reset your process.

## Why It's Built This Way

- **Prompt-level gates, v1.** Deliberate scope cut: ship the workflow as config only.
  v2 adds mechanical enforcement (CI checks, lint-injected remediation) — tracked in
  `docs/HARNESS_BACKLOG.md`. Prompts drift; CI doesn't. Until then the constitution is
  the contract.
- **Shared core, thin adapters.** Agent bodies are byte-identical between Cursor and
  Claude Code; only frontmatter and constitution packaging differ (ADR 0001). One
  source of truth, no fork drift, cheap to add more tools (Codex is a frontmatter swap).
- **Marker-managed files.** Installs never clobber your `AGENTS.md`/`CLAUDE.md` — the
  harness owns only its `<!-- harness:begin/end -->` block; your content survives
  installs and updates.
- **Manifest-driven installer.** One file (`scripts/harness-install-files.txt`) defines
  what ships; bash and PowerShell installers both read it, so the file set can't
  diverge between platforms.
- **State in files, not chat.** Story packets, plans, decisions, and validation reports
  are versioned repo artifacts. Any session — or any future agent — can pick up where
  the last one stopped.

## What You Get

- `AGENTS.md` — a ≤100-line map (table of contents, not encyclopedia)
- `docs/` — knowledge base: intake classification, test matrix, architecture boundaries,
  context rules, decisions, story packets, templates
- **Cursor adapter** — strict `alwaysApply` constitution (7 gates), 5 subagents
  (intake-planner, executor, reviewer, validator, doc-gardener), 6 slash commands,
  `.cursorignore`
- **Claude Code adapter** — same agents/commands; constitution as a managed `CLAUDE.md`
  block
- Installer with `--tool cursor|claude|both`, `--merge`, `--override`; existing
  `AGENTS.md`/`CLAUDE.md` preserved via `<!-- harness:begin/end -->` markers

## Install

From your project directory (local clone):

```bash
git clone https://github.com/<owner>/coding-agent-harness /tmp/cah
bash /tmp/cah/scripts/install-harness.sh --tool cursor --yes
```

Existing harness files? `--merge` adds only missing files; `--override` backs up and
replaces. Windows: `scripts/install-harness.ps1` with `-Tool/-Merge/-Override/-Yes`.

After install: fill the marked sections in `docs/TOOL_REGISTRY.md`,
`docs/ARCHITECTURE.md`, and the product paragraph in `AGENTS.md`.

## Background

Built on the ideas in [OpenAI's harness engineering write-up](reference/openai-harness-engineering-codex.md)
and [the AI-ready repository analysis](reference/harness-engineering-ai-ready-repository.md),
modeled after [hoangnb24/repository-harness](https://github.com/hoangnb24/repository-harness).

v2 (planned): mechanical gate enforcement — harness-check script, CI templates,
remediation-injecting lints. See `docs/HARNESS_BACKLOG.md`.
