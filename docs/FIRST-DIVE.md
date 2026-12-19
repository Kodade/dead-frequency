# First dive verification

## Keyboard route

1. Run `godot --path .`. Ping at the buoy with Space. The 8 m sweep should miss. Use A/D to check yaw and line up with the wreck again, or pause with Esc, abort with B and retry with R.
2. From the starting heading, hold W for about 2.8 seconds, holding E for the first 1.5 seconds. Ping about two seconds into the run. Release thrust a little early and let the sub coast into the hold. Use Q/E to trim depth toward 4 m.
3. Watch the solid diamond turn broken after two seconds and disappear after four. The reading measures distance from the ping origin at contact. It stays fixed while you coast. Switch applications and check that the dive stays paused until Esc.
4. Ping again. Press F when prompted, then reverse with S and rise with Q. Reach the buoy within 1.8 m and at most 0.2 m deep. R starts a clean dive.
5. Let the 120 s reserve run down away from extraction. Check for “Out of oxygen” and retry with R.

## Evidence

`scripts/accept.sh` imports the project, tests the original √27 fixture and pulse boundaries, runs a fixed-rate scene route and boots the game. The route injects Godot key events, emits the window focus-loss signal and advances the clock to test both final-tick outcomes. It checks drift, yaw, bulkhead collision, expiration, recovery, extraction, abort and resets.

For a rendered replay, keep the game focused and run

```sh
godot --resolution 1280x720 --max-fps 60 --script res://tests/route.gd -- --capture
```

The optional flag writes start, fresh, stale and safe PNGs in the printed Godot user directory. On macOS, Apple M2 Max, Godot 4.8 stable GL Compatibility at 1280 × 720, the rendered route reached the hold at 3.4 m depth. Coasting brought the sub within reach. The reviewed frames showed a 4.6 m sample at ages 0.7 s and 2.1 s with solid and broken markers respectively, then “Recorder secured” on surfacing. With a 60 FPS cap, the final replay reported 60 FPS at contact, 58 FPS at the stale return and 60 FPS at extraction. These spot readings do not measure frame pacing.

The local browser study showed an empty sweep at 0.90 s, 5.2 m at ages 0.2 and 2.2 s and a cleared range at 5.20 s. The game uses the same aging rules and different positions.

The rendered run used scripted input. Physical keyboard feel, actual application switching, a full real-time timeout, grayscale, other hardware and operating systems remain unverified. M1 is silent and has no hunter, battery, leaks, playback or saves.
