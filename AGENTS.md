# 3d-models

Public repository of useful 3D models, mostly OpenSCAD (`.scad`). Other formats (e.g. STL, STEP, 3MF) are possible.

## Structure

- All models live under `models/`. Each model has its own folder: `models/<model-name>/`.
- Folder names: lowercase, kebab-case, descriptive (e.g. `models/cable-clip/`).
- Typical model folder contents:
  - `<model-name>.scad` – main source file
  - `README.md` – what the model is, parameters, print settings/hints, license note if it deviates
  - `LICENSE` – only if the model deviates from the repo default (see below)
  - Optional: exported files (`.stl`, `.3mf`), preview images, helper `.scad` files, `libs/`
- Models must be self-contained: do not reference files from other model folders. Shared code should be copied or, if it is truly common, discussed first before introducing a shared directory.

## License

- Default license: Creative Commons Attribution-ShareAlike 4.0 (CC BY-SA 4.0). The full text lives in the root `LICENSE` file.
- A model may use a different license (e.g. a derivative of a work under another license). In that case the model folder MUST contain its own `LICENSE` file and its `README.md` MUST state the license and the origin/attribution.
- A model folder without its own `LICENSE` is under the repo default.
- When adding a derivative of third-party work, keep the original attribution and respect the original license's terms.

## OpenSCAD conventions

- Expose adjustable values as top-level variables with a short comment; use the Customizer annotations (`/* [Section] */`) where helpful.
- Units are millimetres.
- Use named parameters and small modules; avoid magic numbers.
- Set `$fn` (or `$fa`/`$fs`) explicitly for curved parts; keep preview fast and allow a higher quality value for rendering.
- Models must render without errors/warnings with a current stable OpenSCAD release.
- Keep generated artifacts (STL etc.) in the repo only if they are intended for direct download; they must be regenerable from the source.

## Workflow

- Adding a model: create `models/<model-name>/`, add the source and a `README.md`; add a `LICENSE` only if deviating from the default.
- Keep the root `README.md` index of models up to date when adding or removing a model.
- Commit messages follow Conventional Commits, e.g. `feat(cable-clip): add initial model`, `fix(cable-clip): correct clip thickness`, `docs: update readme`.

## Tooling

- OpenSCAD is installed via the system package manager (e.g. `dnf install openscad`) or Flatpak (`org.openscad.OpenSCAD`); mise cannot manage it (not in the mise registry). `scripts/openscad.sh` finds and runs it: `$OPENSCAD` if set, else `openscad` in PATH, else the Flatpak app.
- `mise.toml` only defines tasks; their logic lives in `scripts/`. `mise run export [model]` (`scripts/export.sh`) renders `models/<name>/<name>.scad` to `build/<name>.stl` (all models if no model is given; folder name or path like `models/<name>/`). `build/` is gitignored.
- The main source file of a model MUST be named after its folder for the task to find it.
