# Projeto Membrana (codename)

Free fan-made bullet heaven set in the Ordem Paranormal universe, built with Godot 4 for web and desktop.

> Este é um conteúdo não oficial, publicado sob a Licença da Comunidade de Ordem Paranormal.
> This is unofficial content, published under the Ordem Paranormal Community License.
> Not affiliated with, approved or endorsed by Rafael "Cellbit" Lange or Jambô Editora.

Play (draft, not public yet): https://gabriel-kowaleski.itch.io/projeto-membrana

Design spec: [docs/superpowers/specs/2026-11-28-projeto-membrana-design.md](docs/superpowers/specs/2026-11-28-projeto-membrana-design.md)

## Versions

- Godot **4.7.2-stable** (GL Compatibility renderer)
- GUT **v9.7.1** (vendored in `addons/gut`)

## Run tests

    godot --headless --import
    tools/test.sh

GUT exits 0 when a test file fails to parse, so `tools/test.sh` also fails on script load errors.

## License

Code: MIT (see `LICENSE`). Assets are **not** covered by MIT. Each asset follows the terms recorded in `assets/manifest.csv`.


## Dev flags

Web: add to the URL, e.g. `index.html?speed=4&fps`. Desktop: `godot --path . -- --speed=4 --fps`.

- `stress`: 300-enemy fps test (prints `STRESS_RESULT` to the console)
- `speed=N`: game speed multiplier (0.1–10)
- `fps`: show fps and enemy count
