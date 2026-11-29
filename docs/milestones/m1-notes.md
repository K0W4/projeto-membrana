# M1 notes

## Stress test (spec §5.4)

Scene: `scenes/main/stress_test.tscn` (300 unkillable enemies, invulnerable player, Pistola + Faca + Cinza Lenta + Ampulheta at max level). Measured over 30 s after a 5 s warmup.

| Date | Build | Where | avg fps | min fps | enemies |
|---|---|---|---|---|---|
| 2026-11-29 | web release, local server | Claude app browser pane, MacBook Air M4 (Mac16,1) | 120.0 | 120 | 300 |
| 2026-11-29 | desktop headless (smoke only, no rendering) | same Mac | 144.9 | 144 | 300 |
| 2026-11-29 | web release, local server | Kowa's Chrome, same Mac (tab in front) | 119.9 | 111 | 300 |

120 fps is the display refresh cap (vsync), so the real headroom is higher. Gate (≥ 60 fps) passed.

A first Chrome run gave avg 91.1 / min 1 because the tab was in the background for part of the window (Chrome throttles hidden tabs); discarded. The result also shows on screen, in the stress label at the top.

## Dev flags

- `?stress` — stress scene. `?speed=4` — 4× game speed (reach the boss in ~5 min). `?fps` — fps and enemy count in the HUD.
- Desktop: `godot --path . -- --stress --speed=4 --fps`.

## Exit check

- 2026-11-29, Kowa, web build at normal speed: "fun so far", died at 7:00. Tried `?speed=4`: too hard to reach the boss.
- 2026-11-29, headless bot run (scratch script, not committed): 10× speed, invulnerable player, always picks the first level-up choice, never moves.
  - Boss spawned at 18:00 (6000 PV); **victory at 23:41**; 12,832 kills; reached level 13 by 06:00 and stayed there (the bot stands still, so drops pile up out of reach; the 400-drop cap held).
  - Live enemies peaked around 160.
- Verdict: the run is playable start to boss and the victory/defeat paths work. Difficulty is too high for a human without healing → M1.5 adds healing, clarity and a balance pass.
- Gamepad: not tested yet; Kowa expects a PS5 controller around 2026-12-01 (test on the Mac).
- Element cycle confirmed by Kowa against the book: Morte > Sangue > Conhecimento > Energia > Morte.
- Ritual names "Cinza Lenta", "Ampulheta", "Hora Final" confirmed by Kowa as not official rituals.
