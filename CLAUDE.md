# Projeto Membrana — project rules

- Source of truth for scope and milestones: `docs/superpowers/specs/2026-11-28-projeto-membrana-design.md`.
- Before adding any name, asset or text, check it against spec §2 (Ordem Paranormal Community License): no "Ordem Paranormal" brand, no canon proper names (except Ordo Realitas), no official art/music/text, no monetization.
- Every file added under `assets/` gets a row in `assets/manifest.csv` (author, license, ai yes/no, authorization).
- All player-facing strings go in `locale/strings.csv` (pt_BR + en), never hardcoded.
- Run GUT tests before saying a task is done.
- After opening the Godot editor, run `git status` and review changes to `project.godot` and `*.uid` files before committing.
