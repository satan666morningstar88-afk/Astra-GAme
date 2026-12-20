# Godot 4 + Blender Project Rules
- Engine: Godot 4 (GDScript only, no C#).
- Scene files (`.tscn`) must use `format=3`.
- Never hand-write complex 3D meshes in `.tscn`; load `.glb` models from `res://assets/models/`.
- Keep scripts clean, typed (`var speed: float = 5.0`), and stored in `res://scripts/`.
- After every code or scene change, run `godot4 --headless --quit --path .` to verify there are zero errors.

## Project continuity
This folder contains Relic Caravan, published at https://github.com/satan666morningstar88-afk/Astra-GAme on main. At the start of a new thread, read README.md, check git status and recent commits, and compare with origin/main when online. Preserve local work. The current game has continuous exploration, a movable safe base, a day-night cycle without a day counter, trading, and four abandoned towns. Keep README.md current when gameplay changes.
