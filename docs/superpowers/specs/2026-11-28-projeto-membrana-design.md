# Projeto Membrana — Design Spec

> Codename. Final name TBD (see "Renaming" below).
> Este é um conteúdo não oficial, publicado sob a Licença da Comunidade de Ordem Paranormal.

- **Date:** 2026-11-28
- **Author:** Gabriel "Kowa" Kowaleski
- **Status:** approved design; M0 done (2026-11-29); M1 done (2026-11-29)

## 1. Summary

A free, fan-made **bullet heaven / survivors-like** (auto-attacking, hordes of enemies, pick-1-of-3 level ups) set in the Ordem Paranormal universe, published under the **Ordem Paranormal Community License v1.0 (28/06/2026)**. Built in **Godot 4**, shipped on **itch.io** for **web (HTML5) and desktop (Windows/macOS/Linux)**, in **PT-BR and EN** from launch.

Goals, in priority order:
1. A fun, polished game the community enjoys, as a thank-you to the community.
2. A portfolio piece strong enough to open a conversation with Cellbit / Jambô.
3. A community project: illustrators and designers join, get full credit, and progressively replace AI placeholder art.

Non-goals: monetization of any kind, online features, accounts, analytics, mobile.

## 2. License compliance (hard constraints)

Source: https://ordemparanormal.com.br/licenca (v1.0, 28/06/2026). The license is revocable, ends automatically on any violation, and Cellbit has the final word on interpretation. It does not mention video games explicitly; **free** fan content is the defensible path. Re-read the license before every public release, since it can change and new releases follow the version current at publication.

| Rule | How we comply |
|---|---|
| Free content only | 100% free on itch.io. No price, no pay-what-you-want, no donations, no ads, no Patreon, no crowdfunding. |
| License seal on the cover | Seal on itch.io cover image and thumbnail, width ≥ 10% of the cover, 100% opacity, legible over the background. Also on the in-game title screen. Seal files: https://ordemparanormal.com.br/selo-licenca-ordem |
| AI notice | While any AI-generated asset ships, show "Contém material gerado por inteligência artificial" next to the seal, same size and visibility rules. Remove only when `ai=yes` count in the asset manifest is 0. |
| Sensitive content notice | Horror/violence warning on the itch.io page and on first launch (own wording, PT-BR + EN). |
| Unofficial disclaimer | "Este é um conteúdo não oficial, publicado sob a Licença da Comunidade de Ordem Paranormal" (and EN equivalent) on itch.io page, README, title/credits screen. |
| No trademarks | Never "Ordem Paranormal" or confusable names in the game title, repo name, itch.io URL/slug, profile names or domains. No official logos, no copying official visual identity or graphic design. |
| No official content | No official art, music, text or stat blocks. No canon proper names (characters, organizations except **Ordo Realitas**, entities, places, events, works). Creatures are original. |
| Allowed general terms | Ordo Realitas, the five Elements (Sangue, Morte, Conhecimento, Energia, Medo), Outro Lado, Membrana, NEX, PV, PE, Sanidade, classes (Combatente, Especialista, Ocultista), skills (perícias). |
| No endorsement | Never imply partnership, approval or supervision by Cellbit/Jambô. Do not announce any collaboration with them unless they confirm it in writing. |
| No gambling | No loot boxes, gacha, betting or random paid rewards. |
| Third-party rights | Every asset has a recorded license/authorization (see §5.6). No copyrighted music/fonts/assets without license. |
| LGPD | The game collects no personal data: no accounts, no analytics, no telemetry. Saves are local only. |

## 3. Game design

### 3.1 Fantasy
You play an original **agent of the Ordo Realitas** holding back waves of paranormal creatures crossing the Membrana. Three classes: **Combatente**, **Especialista**, **Ocultista**. **NEX** grows across runs as meta-progression.

### 3.2 Core loop (one run, ~20 min)
1. The player only moves (WASD / arrows / left stick). Weapons and rituals fire automatically.
2. Creatures drop **resíduo paranormal** (XP).
3. On level up, pick 1 of 3 upgrades: new weapon/ritual, upgrade an owned one, or a passive.
4. **Evolution** (decided 2026-11-29, Vampire Survivors style): weapons and rituals level up to **8**, passives to **5**. Two specific items at max level unlock an evolved form, which replaces both. Any pair can be a recipe: weapon+weapon (e.g. Pistola+Faca → Baioneta), ritual+ritual (Cinza Lenta+Ampulheta → Hora Final), weapon+ritual. **Each item belongs to at most one recipe.**
   - Weapon+ritual evolutions: the shots take the ritual's Element and get the ritual damage bonus, but don't spend SAN.
   - Build slots (decided 2026-11-29): **6 weapons/rituals + 6 passives**. When full, the level-up only offers items already owned.
   - Passives change global stats (damage, cooldown, area, amount, duration, SAN cost...). Every passive must affect at least 2 base weapons (tested), and the level-up only offers a passive that affects an owned weapon. Evolutions stay weapon/ritual only (no passive recipes).
   - Rituals of different Elements can combine (e.g. Morte+Energia), as in the lore. The evolved ritual carries both Elements and, against each target, uses the better of the two multipliers. (M4: needs a second Element on WeaponData.)
5. Difficulty ramps over time; a boss appears at the end. Defeating it ends the run as a win.
6. Death or win → results screen → NEX gained → back to the hub (the title screen until the hub exists in M5).

### 3.3 Resources
- **PV (health):** reaches 0 → run over.
- **Sanidade (SAN), mana-style:** basic weapons are free. **Rituals** spend SAN each time they fire. SAN regenerates over time (rate upgradable). With no SAN, rituals wait; basic weapons keep firing. Balance target: rituals are clearly stronger, so managing SAN matters.
- **Resíduo paranormal (XP):** collected by walking near it; pickup radius upgradable.

### 3.4 Elements and world
- One map per Element: **Sangue, Morte, Conhecimento, Energia**, with **Medo** as the final map.
- Each map has original creatures (4–6 types) and one original boss of that Element.
- Element advantages follow the lore cycle, where each Element oppresses the next: **Morte → Sangue → Conhecimento → Energia → Morte**. Medo is outside the cycle. Kowa decided this on 2026-11-29 and confirmed it against the official book the same day. We use only the relationship, never official wording or tables. The multiplier values are our own: they live in `data/element_chart.tres` and are tuned in playtests.
- Rituals are original (our names and effects). Official rituals are not used (§2: no official text or stat blocks).

### 3.4b Healing and pickups (decided 2026-11-29)
- Healing sources: a heal pickup on the map, a regeneration passive, a small heal on level-up, and rituals that heal (e.g. life steal; lore by Kowa).
- Pickups drop from breakable props (and rarely from enemies): heal, XP magnet, area explosion, freeze, coins (once the shop exists), chests from elites/boss.

### 3.5 Meta-progression
- NEX earned per run (based on time survived, kills, boss).
- NEX thresholds unlock content: classes, starting weapons/rituals, maps.
- Coins collected in runs buy permanent stat upgrades in a shop (damage, max PV, regeneration, cooldown, area, etc.; price rises per level, refundable). Decided 2026-11-29.
- Saved locally (`user://save.json`), versioned for migrations.

### 3.6 Platforms, input and languages
- Web (itch.io embed) and desktop builds of the same project.
- Keyboard and gamepad. Mouse only for menus.
- PT-BR and EN at launch; all strings come from translation files, never hardcoded.

## 4. Art and audio

- **Style:** pixel art. Decided 2026-11-29: **640×360** base resolution with integer scaling, **16 px** base sprites, **Resurrect 64** palette, nearest filter. Details live in `docs/art-guide.md` so every contributor matches.
- **M1 placeholders:** simple shapes drawn in code with palette colors (no image assets, no AI notice needed yet).
- **AI as a placeholder:** AI-generated art is allowed in the free release, with the AI notice. Every AI asset is flagged in the manifest and is a candidate to be replaced by contributor art.
- **Contributors:** illustrators/designers/musicians contribute for free with **full credit** (in-game credits, itch.io page, README). Each contribution needs a **written authorization** (a saved Discord/email message is enough) stating: the asset, permission to use it in this free game, and how they want to be credited. They keep their copyright.
- **Audio:** original or properly licensed (CC0/CC-BY with credit). No official soundtrack.

## 5. Technical architecture

### 5.1 Engine and language
- **Godot 4**, latest stable at M0 (record the exact version in README). GDScript with static typing.
- Web export **single-threaded** (no SharedArrayBuffer headers needed on itch.io).

### 5.2 Project layout
```
project.godot
scenes/
  main/        # boot, title, hub, run, results
  player/
  enemies/
  weapons/     # weapons and rituals
  ui/
scripts/       # shared logic not tied to one scene
data/          # .tres Resources: weapons, rituals, enemies, upgrades, maps, waves
assets/
  sprites/ audio/ fonts/
  manifest.csv
locale/
  strings.csv  # key,pt_BR,en
tests/         # GUT tests
docs/
```

### 5.3 Data-driven content
Weapons, rituals, enemies, upgrades, waves and Element multipliers are custom `Resource` classes saved as `.tres` in `data/`. Adding or balancing content means editing data, not code.

### 5.4 Performance
- Target: 60 fps with 300+ simultaneous enemies on a mid-range laptop browser.
- Object pooling for enemies, projectiles and XP drops (reuse instead of create/destroy).
- Start with plain nodes + simple steering. Move hot paths to lighter techniques (e.g. `PhysicsServer2D`, `MultiMeshInstance2D`) **only when the profiler shows a bottleneck**.
- Each milestone ends with a stress test scene and its fps number recorded in the milestone notes.

### 5.5 Save, settings, i18n
- `user://save.json` with a `version` field; settings (volume, language, screen shake, fullscreen) in the same file.
- Godot translation CSV in `locale/strings.csv`. Language picker in settings; default follows the OS locale (pt → PT-BR, else EN).

### 5.6 Asset manifest
`assets/manifest.csv` columns: `path,author,source_url,license,ai,authorization_ref,notes`.
- `ai` is `yes`/`no`.
- `authorization_ref` points to where the written permission is stored (e.g. `docs/authorizations/2027-01-10-artist.md`).
- The credits screen is generated from this file.
- A CI check fails if any file under `assets/` is missing from the manifest.

### 5.7 Testing
- **GUT** (Godot Unit Test) for pure logic: damage and Element multipliers, XP curve, upgrade roll (no duplicates, respects max level), evolution rules, SAN spend/regeneration, save migration.
- Manual playtest checklist per milestone (`docs/playtest-checklist.md`).

### 5.8 CI/CD (GitHub Actions)
- On every push/PR: run GUT tests, run the manifest check, export web build.
- On tag `v*`: export web + Windows + macOS + Linux, upload to itch.io with **butler** (itch.io's upload CLI). `BUTLER_API_KEY` stored as a GitHub secret, never in the repo.

### 5.9 Licensing of the repo
- Code: MIT (`LICENSE`).
- Assets: each asset's own terms, per the manifest. README states that assets are **not** covered by MIT.
- README includes the unofficial disclaimer.

### 5.10 Renaming (when the final name is chosen)
The name lives in: `project.godot` (`config/name`), `locale/strings.csv` (`GAME_TITLE`), README, this spec, the itch.io page, the CI butler target. Rename the GitHub repo in settings (GitHub redirects the old URL), then `git remote set-url`. The final name must pass §2 (no "Ordem Paranormal", nothing confusable).

## 6. Milestones

Each milestone has an exit criterion. A milestone is done only when its criterion is met and verified.

### M0 — Setup
- [x] Install Godot 4 (latest stable) and record the version in README.
- [x] Create the Godot project with the layout in §5.2.
- [x] Add `LICENSE` (MIT), README with disclaimer, `assets/manifest.csv` (header only).
- [x] Install GUT, one passing sample test.
- [x] GitHub Actions: tests + manifest check + web export.
- [x] itch.io draft page (restricted/unlisted) and butler upload from CI.
- **Exit:** a push to `main` runs CI green and updates the draft itch.io page with an empty playable scene.

### M1 — Playable core (vertical slice)
- [x] Player movement (keyboard + gamepad), camera, PV.
- [x] Sangue map (tile-based, infinite or large bounded arena).
- [x] 4 weapons/rituals (at least 2 rituals using SAN), data-driven.
- [x] SAN as mana: spend, regenerate, UI bar.
- [x] 5 original Sangue creatures + wave spawner + 1 boss.
- [x] XP drops, level up with 1-of-3 choice, 1 evolution.
- [x] Object pooling + stress test scene.
- [x] GUT tests for the logic listed in §5.7 that exists so far.
- [x] Decide pixel art resolution and palette → `docs/art-guide.md`.
- **Exit:** a full 20-minute run is playable start to boss in the web build at 60 fps with 300 enemies.

### M1.5 — Clarity and items (added 2026-11-29 after the M1 playtest)
Reference: `docs/research/2026-11-29-vampire-survivors-study.md` (§1 items 1–6, §9 decisions).
- [ ] Level-up cards show what the next level changes, generated from data.
- [ ] HUD shows owned weapons/rituals and passives with their levels (text placeholders until art).
- [ ] Pause with a full stats screen (pause itself was M2; moved here).
- [ ] Healing: heal pickup, regeneration passive, small heal on level-up.
- [ ] New passives (cooldown, area, amount, duration, SAN cost, max SAN, armor); knife and hourglass support amount; passive rule tests; 6 + 6 slots.
- [ ] Breakable props dropping pickups (heal, magnet, explosion, freeze).
- [ ] SAN review (Kowa, M1 playtest: "often out of SAN; not sure mana-style SAN works"): measure how much of a run SAN sits below the cheapest ritual cost (bot + playtest), then decide between higher base regen, SAN regained from kills/residue, lower ritual costs, or a different model. Keep mana-style SAN unless the numbers say otherwise.
- [ ] Balance pass with healing in place (enemy contact damage, boss PV, wave pacing, Baioneta range — it fires at any distance today). The M1 bot run needed ~6 min to kill the boss with a weak build, and Kowa died at 7:00.
- **Exit:** in a playtest, Kowa can tell what each level-up does, see his build and stats, and heal; a normal-speed run reaches the boss more often than not.

### M2 — Public MVP + call for artists
- [ ] Title, settings, results screens (pause moved to M1.5).
- [ ] PT-BR + EN complete.
- [ ] Seal, AI notice, sensitive-content notice, disclaimer (in game and on itch.io).
- [ ] Desktop builds (Win/macOS/Linux) on tag.
- [ ] itch.io page public, free. Re-check the license text first.
- [ ] Devlog #1 (itch.io devlog + social).
- [ ] **Call for artists:** post in the community (Discord servers, Reddit, X, TikTok): what the game is, that it's an MVP, that art is AI placeholder because you can't draw, that contributors get full credit, and what's needed (art guide link). Collect written authorizations.
- **Exit:** public itch.io page live with web + desktop builds, call for artists posted, at least one contributor conversation started.

### M3 — Community art + contact with Cellbit/Jambô
- [ ] Replace the cover, player agent and Sangue creatures with contributor art (manifest `ai=no`).
- [ ] Credits screen generated from the manifest.
- [ ] Devlog #2 showing the before/after art.
- [ ] **Pitch to Cellbit/Jambô** via https://ordemparanormal.com.br/contato and social channels: thanks to the community, playable link, what the project is, that it follows the community license, transparency about remaining AI, and that you'd love to work on Ordem Paranormal projects (portfolio). Ask whether official creatures could be used. Never present it as a partnership unless they confirm in writing.
- **Exit:** cover and main sprites are human-made; pitch sent.

### M4 — The five Elements
- [ ] Morte, Conhecimento, Energia maps with original creatures and bosses.
- [ ] Medo final map and final boss.
- [ ] Element multiplier system tuned in playtests.
- [ ] More weapons/rituals and evolutions per Element.
- **Exit:** all five maps playable and beatable.

### M5 — Meta-progression
- [ ] Hub screen, NEX gain and thresholds.
- [ ] Combatente, Especialista, Ocultista with distinct starting kits/passives.
- [ ] Unlocks and versioned save with migration test.
- **Exit:** a new save can unlock all three classes and all maps through play.

### M6 — 1.0 launch
- [ ] Balance pass, bug bash, accessibility basics (remappable keys, screen-shake toggle, readable fonts, colorblind-safe Element colors).
- [ ] Re-check license; update seal/notices (remove AI notice if manifest has no `ai=yes`).
- [ ] Final name chosen and renamed (§5.10).
- [ ] Launch devlog + community posts.
- **Exit:** v1.0 tag published on itch.io for web and desktop.

## 7. Open questions (to resolve in their milestone)
- Final game name (before M6; earlier if possible).
- ~~Pixel art resolution and palette (M1).~~ Resolved 2026-11-29 (§4).
- ~~Confirm the Element cycle (§3.4) against the official book.~~ Confirmed by Kowa 2026-11-29.
- Exact Element advantage values (M4 playtests).
- Whether official creatures can be used (depends on Cellbit's answer in M3; default is original creatures).
