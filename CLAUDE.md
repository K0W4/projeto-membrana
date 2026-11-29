# Projeto Membrana — project rules

- Source of truth for scope and milestones: `docs/superpowers/specs/2026-11-28-projeto-membrana-design.md`.
- Before adding any name, asset or text, check it against spec §2 (Ordem Paranormal Community License): no "Ordem Paranormal" brand, no canon proper names (except Ordo Realitas), no official art/music/text, no monetization.
- Every file added under `assets/` gets a row in `assets/manifest.csv` (author, license, ai yes/no, authorization).
- All player-facing strings go in `locale/strings.csv` (pt_BR + en), never hardcoded.
- Run GUT tests before saying a task is done.
- After opening the Godot editor, run `git status` and review changes to `project.godot` and `*.uid` files before committing.

## Workflow (from M1 on)
- Work on branch `dev`. Never commit milestone work directly on `main`.
- Merge `dev` into `main` only at the end of each milestone, after its exit criterion passes and Kowa approves; `main` always holds the last finished milestone.
- One Opus chat per milestone. When a milestone ends, close its chat and start the next milestone in a new one.
- Opus does the thinking: writes the milestone plan, rules on ambiguities, reviews every task. Implementation tasks are dispatched to Sonnet subagents (superpowers:subagent-driven-development).
- Keep the roadmap tracker current: its source is `docs/tracker/roadmap.html`, published at https://claude.ai/artifact/J4i8mY9c34FtF8naoGDcjm. After every task (and whenever Kowa has a new manual step), edit that file and republish it with the Artifact tool, passing that URL as `url` (read it first in a new chat). When a milestone's plan is written, replace its draft tasks with the real ones.
- Before marking a milestone done, every item in its tracker section must be done, moved to a named later milestone, or removed with Kowa's OK.
