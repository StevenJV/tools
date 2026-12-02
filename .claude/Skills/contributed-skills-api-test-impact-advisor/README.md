# scope-api-test-coverage

An AI skill (for Claude Code / the Claude Agent SDK) that decides **whether and what API tests
a change needs** — *before* any test is written. Point it at a change and it produces a
risk-ranked **coverage-decision memo**.

> This README is the human front door. The agent-facing instructions live in
> [`SKILL.md`](SKILL.md); Triforce-specific context the skill leans on is in
> [`references/triforce-context.md`](references/triforce-context.md).

## What it produces

A memo that, per slice of the change's blast area, says one of:
- **ADD** — a real gap; a new test is warranted (with the oracle to use and "what it catches").
- **UPDATE** — a test exists but its assertion/oracle is too weak for the risk; strengthen it.
- **NO-TEST** — already covered adequately by regression.
- **documented NO-TEST** — a real risk that *shouldn't* get a test here, with the reason
  (e.g. not caller-forceable, wrong test type), so the decision is revisitable.

Everything is risk-ranked (blast radius × likelihood), and each ADD/UPDATE answers "what does
this catch that nothing else does?"

## What it does

- **Triages first** and tells you when a change isn't an API-test job — routing perf/timeout
  fixes to monitors, batch-job changes to integration tests, etc., instead of inventing tests.
- Treats the **AC / spec as the statement of intended behavior** — that's what it tests *for*.
- **Builds the blast area with you**: proposes what it can see, then runs a flow-category
  checklist (events/fan-out, downstream calls, conditional branches, caller scope, adjacent-
  regression) so habitual-but-unstated things (like "of course I'd check the event") aren't
  missed.
- **Reads your actual test code** to judge coverage *adequacy*, not just presence — flags
  "covered but weak" and that coverage is operation-specific (tested on update ≠ on create).
- Only proposes tests a caller can actually **force** through real inputs.
- **Audits for invisible side effects** on chores, upgrades, refactors, reverts, and removed
  dependencies or validations — the changes where the diff doesn't name what breaks.
- **Parity mode** for migrations and "does new match legacy" asks: compares both
  implementations and classifies every difference as regression, intentional, or unresolved.
- **Lifecycle-aware** (pre-dev, branch, merged, lower-env → UAT promotion) and **spec-driven aware**
  (reads `spec.md` / `plan.md` and linked docs as the source of intent).
- **Traces before it asks** — questions that one more hop of code reading answers are findings,
  not questions.

## What it does NOT do

- **Does not write test code.** It decides *what* to test and seeds scenarios; you (or a
  follow-on design step) write the actual tests.
- **Does not blindly trust *current-state* claims.** An OpenAPI spec can drift from what the
  service really does, and a doc (or an AC bullet) claiming "there's already a test for this"
  gets checked against the real test code. *Intended behavior in the AC/spec is the thing
  under test; only the "what currently exists" claims get verified against reality.*
- **Does not invent flows** from the spec or assume existing tests list every flow — it asks.
- **Does not propose tests** for failure modes a caller can't trigger.

## How to use

1. **Install:** copy this folder into your skills directory:
   ```
   cp -R scope-api-test-coverage ~/.claude/skills/
   ```
2. **Invoke** in a session by describing the work, e.g.:
   - "what should I test for US1234567?"
   - "do we need new/updated tests for this PR?"
   - "scope the test coverage for this change"
3. **Have ready** (it'll ask if missing):
   - the change — a Rally ID (it fetches via the Rally MCP), a PR, or a description
   - where the tests live (repo path / location)
   - your domain knowledge of the change's flows and side effects — it will interview you

## Notes

- **Team-agnostic by design.** It's tuned with Triforce context (gateways, event fan-out,
  oracle conventions in `references/triforce-context.md`) but reads your repo's `CLAUDE.md` /
  conventions and asks where it doesn't know. Other teams: adapt the reference file.
- **Degraded mode:** if it can't read the tests (e.g. another team's repo), it produces
  *candidate* scenarios and clearly marks coverage as "not verified" rather than guessing.

## Provenance

Designed and pressure-tested against 5 real Rally cards.
Repo: https://ghe.coxautoinc.com/Andrew-Spell/api-test-skills
