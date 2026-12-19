![Dead Frequency. An orange submarine lights a breach in a sunken freighter.](assets/brand/repo-header.png)

# Dead Frequency

Pilot a submarine through silent wrecks where every sonar pulse can give you away.

**Single-player** · Godot 4.8 · GDScript · Desktop first · [MIT](LICENSE)

> **Development status — M1**
> First dive is playable. Hunter behavior, expanded life support and tape playback are future milestones. There is no published build yet.

The chart ends at the wreck. One ping could reveal the gap in the hull. It could also tell whatever is circling the ship exactly where to find you.

[Design guide](DESIGN.md) · [First dive concept](assets/brand/first-dive.png) · [Social card](assets/brand/dead-frequency-social.png)

## Planned campaign

1. Descend from a support vessel and navigate a wreck with a dim lamp and intermittent sonar.
2. Balance battery, oxygen and hull damage while deciding when to ping and when to drift silently.
3. Recover recordings from abandoned facilities and return to the vessel to hear what happened.

## Feel and controls

Green phosphor returns, scratched instrument glass, distant hull knocks and lights just beyond visual range. Make every critical warning available visually.

**W/S** thrust forward or reverse, **A/D** turn, **Q** rises and **E** dives. **Space** sends a ping. Press **F** within 1.6 m of a sampled recorder before the diamond clears. **Esc** pauses or resumes. **B** aborts while paused. **R** retries after success, failure or abort. Losing focus pauses the dive.

## Run First dive

Install the standard Godot 4.8 stable editor and put `godot` on PATH. From the repository root run

```sh
godot --editor --path .
# Or run directly
godot --path .
scripts/accept.sh
```

`scripts/accept.sh` imports the project, checks sonar and flies a headless route and boots the main scene for a few frames. Test controls and packaging separately.

Open the [sonar study](assets/brand/sonar.html) locally in a browser. Send a ping or scrub the timeline to see a recorded contact age and clear. The scene is an illustration with a fixed camera.

## First playable build

Follow the wreck arrow, dive to the hold and ping. The range stays fixed as you move. Use the diamond and measured depth to approach. After recovery, return to the buoy and surface within 120 seconds of launch. See the [repeatable route and verification notes](docs/FIRST-DIVE.md).

## Roadmap

- **M1** · First dive
- **M2** · Silent running
- **M3** · Life support
- **M4** · Lost recordings

See the [build plan](docs/PLAN.md) for dependencies, the [issue tracker](https://github.com/Kodade/dead-frequency/issues) for active work and the [orchestrator handoff](docs/HANDOFF.md) to start development.

## Technical direction

Use a 3D dive volume with a collision hull and fixed-step thrust. Keep sonar returns, audible events and creature awareness separate. A ping reveals a historical contact at its measured range.

Target macOS, Windows and Linux. A later web edition at `frequency.kodade.com` depends on measured browser performance. Keep saves and records on the player's device. No sign-in, multiplayer, telemetry or game server. Bundle runtime resources locally.

## Contributing and license

Read [AGENTS.md](AGENTS.md) for the project layout and checks. Include a repeatable test and describe the playtest in each gameplay PR.

Original project code and assets use the [MIT license](LICENSE). Use original designs, sounds and names. Document imported material, sources and redistribution terms in [credits](CREDITS.md).
