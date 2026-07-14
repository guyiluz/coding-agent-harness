# Test Matrix: Behavior-to-Proof

Done means proven. This matrix maps behavior types to required proof. Projects adapt the
Command column in `TOOL_REGISTRY.md`; the proof obligations stay.

| Behavior type | Required proof | Command source |
|---|---|---|
| Pure logic / unit behavior | Unit test, red→green shown | TOOL_REGISTRY.md → `test:unit` |
| API / contract behavior | Integration test or recorded request/response | TOOL_REGISTRY.md → `test:integration` |
| UI behavior | E2E test or screenshot/recording of the flow | TOOL_REGISTRY.md → `test:e2e` |
| Bugfix | Failing repro test first, passing after | same as behavior type |
| Config / infra change | Boot/deploy in isolated env + health check output | TOOL_REGISTRY.md → `run:dev` |
| Docs-only change | Links resolve, referenced commands exist | link check |

## Rules

- Evidence is raw command output, captured in a validation report
  (`templates/validation-report.md`). Paraphrased success is not evidence.
- A proof command missing from `TOOL_REGISTRY.md` → validator emits **FLAGGED**, names
  the gap, and stops. FLAGGED is never argued into PASS.
- Tests live adjacent to the code they prove, not in distant global suites, so agents
  can infer boundary conditions locally.
