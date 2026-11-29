# M1 notes

## Stress test (spec §5.4)

Scene: `scenes/main/stress_test.tscn` (300 unkillable enemies, invulnerable player, Pistola + Faca + Cinza Lenta + Ampulheta at max level). Measured over 30 s after a 5 s warmup.

| Date | Build | Where | avg fps | min fps | enemies |
|---|---|---|---|---|---|
| 2026-11-29 | web release, local server | Claude app browser pane, MacBook Air M4 (Mac16,1) | 120.0 | 120 | 300 |
| 2026-11-29 | desktop headless (smoke only, no rendering) | same Mac | 144.9 | 144 | 300 |

120 fps is the display refresh cap (vsync), so the real headroom is higher. Gate (≥ 60 fps) passed.

Kowa adds a row from his own Chrome (open `http://localhost:8060/?stress`).

## Dev flags

- `?stress` — stress scene. `?speed=4` — 4× game speed (reach the boss in ~5 min). `?fps` — fps and enemy count in the HUD.
- Desktop: `godot --path . -- --stress --speed=4 --fps`.
