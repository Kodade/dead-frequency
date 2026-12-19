# Dead Frequency

Pilot a submarine through silent wrecks where every sonar pulse can give you away. [First dive](docs/FIRST-DIVE.md) is playable. Start with [the handoff](docs/HANDOFF.md) and verify the [milestone plan](docs/PLAN.md) against current issues and source.

## Local workflow

Install the standard Godot 4.8 stable editor and put `godot` on PATH.

```sh
godot --editor --path .
# Or run directly
godot --path .
scripts/accept.sh
```

`scripts/accept.sh` imports the project, runs a headless scene test and boots the main scene for a few frames. Test controls and packaging separately.

## Architecture

Use the [design guide](DESIGN.md) and [sonar study](assets/brand/sonar.html) for visual reference. Keep promotional artwork and browser studies excluded from Godot imports.

`project.godot` boots `scenes/main.tscn`. Keep scene composition in `scenes/`, simulation math and rules in `scripts/` and headless tests in `tests/`. Use the physics tick for forces.

Use a 3D dive volume with a collision hull and fixed-step thrust. Keep sonar returns, audible events and creature awareness separate. A ping reveals a historical contact at its measured range.

## Review

- Test the near and far edges of a pulse, stale returns, silent drift and an extraction with the last oxygen reserve.
- Extend `scripts/accept.sh` as behavior lands. Keep checks reproducible on a clean clone.
- Record actual devices, resolution, performance and playtest observations separately from automated results.
- Preserve single-player offline operation, local saves and MIT distribution. Keep runtime assets local and record their provenance.
- Work in this repository alone. Keep credentials, signing, hosting and releases out of gameplay changes.
