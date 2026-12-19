# Dead Frequency

![An orange sub lights a torn cargo hold beneath a long shadow.](assets/brand/repo-header.png)

**Blind Water** · The lamp shows where the hull opens. The first ping tells the pilot how far away it was. What moved while the instrument faded?

## First dive

![At 86 metres depth, an orange sub approaches a breach. The last sonar return is 5.2 metres away and 0.2 seconds old.](assets/brand/first-dive.png)

Open the [sonar study](assets/brand/sonar.html) locally. Press **Send ping**, then compare **Fresh return** and **Stale return**. Sound starts off. This is an interactive illustration with a fixed camera. The playable scene uses procedural geometry. Follow the [build plan](docs/PLAN.md) for playable work.

### Camera and lighting

- Begin with the scaffold's high, oblique orthographic camera. Leave at least one hull length behind the propeller and enough water ahead to read the next turn. At 1280 × 720 aim for a hull about 120 px long. Use a soft camera follow, with a stable vertical axis while yawing.
- Model the sub as an orange pressure hull with a dark round bow window, guarded stern propeller, twin skids, a short aerial and a red beacon. Make the lamp pair and propeller distinct at a glance. A stalled pilot should still be able to tell which way thrust will go.
- Separate the wreck into a distant silhouette, a navigable layer of ribs and deck openings, and foreground cables or rock. Fade or cut away any foreground piece that hides the player. Keep the collision hull legible at the edge of the beam. Avoid painted gaps too narrow to enter.
- Give the lamps a warm core, cool falloff and a few suspended particles. Save the palest values for nearby edges. Try a transparent cone mesh, a small number of lights and distance fog under GL Compatibility. Profile the scene before adding more effects. The [cargo hold painting](assets/brand/cargo-hold.png) is an art target.

### What the pilot can know

Keep the center clear. Anchor instruments 36–40 px from the edges at the reference resolution. Use a subtle edge shade under text. Keep scratches, scan lines and reflections inside the dial and away from labels.

| Station | Information | Behavior |
| --- | --- | --- |
| Upper left | Dive, area, one instruction | Move from **Recover the recorder** to **Return to buoy** on confirmed recovery. |
| Upper right | Depth in metres and an orange index | Keep digits aligned. Pair ascent and descent with direction arrows. |
| Lower left | 206 px sonar dial, last measured range, age | Match the dial's diamond to the marker in the scene. Show an empty range until the pulse reaches a contact. |
| Lower right | Thrust and available action | Show **Space · Ping**. Offer **F · Recover** only when the pilot can act. Zero thrust can still mean drift. |

**One measurement, two views.** Store the measured world position, range and time together. Project that sample into the camera and scope each frame. A moving contact must never update a stored sample. Keep the visual return, emitted sound event and hunter response independent. An empty scope cannot promise safe water.

| Study state | Visible cue | Optional sound |
| --- | --- | --- |
| Pulse travelling | Expanding ring and **Ping out** | Short low tone |
| Fresh sample | Solid green diamond, range and age | Higher reply tone |
| Stale sample | Broken amber diamond, **Stale return**, increasing age | None |
| Expired | Remove both markers and clear range | None |

The [fixture](tests/smoke.gd) puts the wreck at (5, −1, −1) relative to the origin. The distance is √27, about 5.196 units. A 4.5-unit pulse misses. The study treats a unit as a metre, advances the radius at 5 m/s and stops at 8 m. The contact appears at about 1.04 s. It goes stale two seconds **after contact** and clears after four. These are review values for a single sample. M1 uses these timings with a deeper contact in the hold. Test the exact boundary and depth offset using the simulation's physics tick.

### Feedback by milestone

- **M1 · First dive.** WASD controls thrust and yaw, Q/E change depth, Space pings, F recovers and Escape pauses. Teach each action as it becomes useful. Make resume, abort and retry reachable by keyboard. Stop simulation time on pause or focus loss.
- **M2 · Silent running.** Use the thrust readout, propeller motion and a fading motor sound to indicate that the engine has cut. Caption a distant hull knock without disclosing an unseen hunter's exact location.
- **M3 · Life support.** Give oxygen, battery and hull separate symbols, values and named warnings. Pair the most urgent warning with a short action. Keep the exit and heading visible during failures.
- **M4 · Lost recordings.** Add a transcript and replay control for every recovered tape. Keep readable text on a quiet panel and preserve the pilot's place when closing it.

Use shape and text alongside color. Preserve state changes with sound muted. Reduced motion removes the broad world pulse, camera shake and decorative drift. Keep the dial, range, age and warning labels. Avoid full-screen flashes. Verify a complete dive muted, in grayscale and with reduced motion before release.

## Visual system

The [mark](assets/icons/mark.svg) frames a head-on sub with range ticks. The [wordmark](assets/icons/wordmark.svg) uses square-cut letters divided by a single sonar trace. Keep the trace still on menus. Allow one letter stem of clear space on all sides. Below 180 px wide, use the badge and live text. Reserve the three orange bars for the dive heading and Ködade Arcade imprint.

| Swatch | Hex | Role |
| --- | --- | --- |
| Abyss | `#031014` | Background and text on bright controls |
| Steel | `#0D292D` | Panel surface and dial housing |
| Lamp | `#E1ECE2` | Objective, primary values and title |
| Phosphor | `#75FFAA` | New measurements, primary action, keyboard focus |
| Rescue orange | `#FF6A25` | Pressure hull, own heading and depth index |
| Sea glass | `#92B7B6` | Secondary readouts and scale ticks |
| Amber | `#FFCB65` | Stale samples and warnings with explicit labels |

Use Barlow 600 for headings and objectives, 400 for body copy. Use IBM Plex Mono 600 with tabular figures for measurements and keycaps. At 1280 × 720 set the objective to 30/36 px, primary readings to 36/40, captions to 16/22 and transcripts to 18/27. Support interface scaling without clipping units. Use Godot's default font and browser system fonts until licensed files and notices are bundled locally. All title lettering is vector geometry.

## Desktop and web

On desktop, place the title over the dark water on the left. Keep the lamp and breach visible. Stack **Start dive**, **Controls** and **Settings** beneath it with a clear focus marker. Show progress-dependent actions only when saves support them. Keep settings accessible before diving.

For the proposed `frequency.kodade.com` page, lead with the [unlettered image](assets/brand/blind-water.png), wordmark and one line of live copy. “One ping finds the wreck. Something else hears it.” Show development status and a repository link until a build is available. After release, prioritize the appropriate desktop download with visible platform and version. Offer browser play only after performance testing. Keep the arcade return link accessible.

At 960 px and up, reserve the left 38% for copy and controls. At smaller sizes put the uncropped title and actions below a separate image focused on the sub and breach. Use 16 px minimum side margins, 44 px minimum targets and a 3 px focus ring with a dark gap. Skip autoplay, remote fonts, accounts and tracking.

## Files

| Use | Source |
| --- | --- |
| Banner and share card | [1600 × 500](assets/brand/repo-header.png) · [1200 × 630](assets/brand/dead-frequency-social.png) · [Original painting](assets/brand/blind-water.png) |
| Browser | [SVG favicon](assets/brand/favicon.svg) · [16](assets/brand/icon-16.png) · [32](assets/brand/icon-32.png) |
| App and platform icons | [180](assets/brand/icon-180.png) · [192](assets/brand/icon-192.png) · [512](assets/icons/icon-512.png) · [1024](assets/brand/icon-1024.png) |
| Tintable 48 px SVGs | [Menus](assets/icons/controls/) · [Dive instruments](assets/icons/hud/) |

Keep the source artwork, social exports and browser study in `assets/brand/`, excluded by `.gdignore`. Godot imports the runtime sources from `assets/icons/`. Keep the adjacent import settings in version control. See [credits](CREDITS.md).
