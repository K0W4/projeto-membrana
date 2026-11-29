# Art guide

Decided 2026-11-29 (M1). Every contributor follows these rules so art from different people fits together.

## Resolution
- The game renders at **640×360** and scales only by whole numbers (2× at 1280×720, 3× at 1920×1080). No smoothing.
- Base sprite size: **16×16 px**. Small creatures can be smaller, big creatures 32×32, bosses up to 64×64.
- Draw at 1×. Never upscale before exporting.

## Palette
- **Resurrect 64** by Kerrie Lake: https://lospec.com/palette-list/resurrect-64 (copy in `docs/art/resurrect-64.hex`).
- Use only these 64 colors. Tests fail if code or data uses any other color.
- Element hues so far: Sangue uses the reds (`b33831 e83b3b ae2334 cf657f f68181 831c5d`); Morte uses greys and sand (`9babb2 625565 ab947a`) with `a884f3` for its evolution glow. The other Elements get their hues in M4.

## Export
- PNG with transparent background. One sheet per creature or effect, frames left to right, all frames the same size.
- File names in lowercase kebab-case, e.g. `assets/sprites/enemies/clot-walk.png`.
- Every file gets a row in `assets/manifest.csv` (author, license, ai yes/no, authorization) in the same commit.

## Engine settings (already set in `project.godot`)
- Stretch mode `viewport`, aspect `keep`, scale mode `integer`.
- Default canvas texture filter: **Nearest**.

## M1 placeholders
- M1 draws circles and polygons in code with palette colors. No image assets ship in M1.
- M1 uses Godot's default font. A pixel font is chosen in M2.
