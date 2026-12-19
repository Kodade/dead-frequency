# Dead Frequency build plan

[Game design](../README.md) · [Milestones](https://github.com/Kodade/dead-frequency/milestones) · [Contributor guide](../AGENTS.md)

## First decision to test

The chart ends at the wreck. One ping could reveal the gap in the hull. It could also tell whatever is circling the ship exactly where to find you.

Start with [**first dive**](FIRST-DIVE.md). Pilot from the buoy to one wreck, ping a hidden contact, recover a recorder and surface. Allow abort and retry. Use simple geometry until the central interaction is convincing. Collect a reproducible playtest before adding content.

## Delivery order

| ID | Deliverable | Depends on | Done when |
| --- | --- | --- | --- |
| M0 | Scaffold and acceptance checks | — | Run scripts/accept.sh and open the starter preview from a clean checkout. |
| M1 | [First dive · playable](FIRST-DIVE.md) | M0 | Pilot from the buoy to one wreck, ping a hidden contact, recover a recorder and surface. Allow abort and retry. |
| M2 | Silent running | M1 | Make a hunter investigate the last audible ping. Give the pilot a way to evade it by cutting thrust and changing depth. |
| M3 | Life support | M2 | Balance battery, oxygen and hull leaks. Distinguish each failure and verify a low-resource rescue route. |
| M4 | Lost recordings | M3 | Connect wrecks and a research station with recoverable recordings, transcripts, local progress and a desktop export smoke test. |

Use one issue and PR per gameplay milestone. Parallelize independent work inside a milestone after agreeing on shared data and ownership. Update the checklist and README as features become playable.

## Implementation

Godot 4.8 · GDScript · Desktop first

`project.godot` boots `scenes/main.tscn`. Keep scene composition in `scenes/`, simulation math and rules in `scripts/` and headless tests in `tests/`. Use the physics tick for forces.

Use a 3D dive volume with a collision hull and fixed-step thrust. Keep sonar returns, audible events and creature awareness separate. A ping reveals a historical contact at its measured range.

Save versioned records locally. Verify empty, corrupt and older saves without overwriting recoverable data. Pause safely on lost focus. Use original assets and maintain [credits](../CREDITS.md).

## Acceptance

Run `scripts/accept.sh` in CI and locally. M0 checks project integrity. Expand coverage alongside each feature.

**M1 regression cases** — Test the near and far edges of a pulse, stale returns, silent drift and an extraction with the last oxygen reserve.

**Playtest** — WASD for thrust and yaw, Q/E for depth, Space for a sonar pulse, F for recovery and Escape to pause. Try a fresh start, pause and resume, failure and immediate retry. Record what felt controllable, what failed and the precise steps to reproduce it. Check frame pacing on real hardware before expanding visual effects.

Target macOS, Windows and Linux. A later web edition at `frequency.kodade.com` depends on measured browser performance. Release packaging, public deployment and DNS are separate decisions.
