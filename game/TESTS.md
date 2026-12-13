# Verification · 0.5

Input regression tests passed for mouse movement with no button down, arrow movement, orbit, focus reset, assist and rewards. The rendered shortcut test checked the menu, setup, match rules, settings, career, controls, bindings, both shop tabs, pause and results. Every button on each tested screen had a distinct shortcut. Run with a graphical display using `godot -- --shortcuts`. The earlier drag-to-look behavior described below is superseded.

# Verification · 0.4

Run `godot --headless -- --pointer`. The regression test checks both horizontal and vertical directions, preserving the angle after release, no paint during a drag and one paint action on a click.

# Verification · 0.3

Godot 4.7.2 on Linux. Run `godot --headless -- --changes` and `godot --headless -- --arrows` in game. Both passed. Tests cover immediate stopping, loss of focus with W and touch input active, analog dead zone, orbit and return, a nearby visible opponent with assist on and off, unchanged starting credits and AI rewards, 125 versus 250 earned credits, arrow movement and free camera steering. The updated Apple builds were exported without device testing.

# Earlier 0.2 verification

Linux x86_64, Godot 4.7.2 official. The fixed-step suite completed eight games and a four-club spectator cup. It also checked the human slot on Orange, opening the shop, buying Zipster, skipping warmup, using commands and utilities, jumping, painting and pausing. The profile test recovered 725 XP from backup after the primary save was replaced with invalid settings.

## Final simulation log

```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

Match 0 Championship result score [0, 1] seconds 23.83 wall ms 1717
Match 1 Championship result score [1, 0] seconds 27.15 wall ms 2399
Match 2 Championship result score [1, 0] seconds 81.55 wall ms 4826
Match 3 Championship result score [0, 1] seconds 54.1 wall ms 3691
Match 4 Team Deathmatch result score [44, 50] seconds 257.03 wall ms 27567
Match 5 Capture the Bean result score [250, 95] seconds 88.02 wall ms 11586
Match 6 Turf Takeover result score [46, 54] seconds 300.0 wall ms 36137
Match 7 Capture the Flag result score [1, 3] seconds 259.08 wall ms 21313
Cup ["METEORS   0 – 1   CURRENT", "RAPIDS   1 – 0   BLAZE", "CURRENT   1 – 0   RAPIDS"] CURRENT   /   CHAMPIONS
SUITE PASS
```

Games 0 and 1 swap Rookie and Chicago Legend. Games 2 and 3 use Competitive on both sides. Game times in seconds are simulated, wall times include contention from other tests and export jobs. These trials do not establish long-term balance or achievement of 90–120 second rounds.

## Rendering and builds

Linux Mesa 25.0.7 llvmpipe software rendering, Xvfb, 1280 × 720 window, performance preset, 64% 3D render scale and shadows off. After six warm-up frames, 24 frames took 4.122 seconds (5.82 FPS) with 686 draw calls in the last frame. This is slower than the previous 0.1 sample (8.06 FPS and 445 calls) on the same shared software renderer. These brief measurements do not predict Apple GPU performance.

## Input and build checks

The Godot input regression test verified left and right rotation without strafing, movement forward and back, combined forward and left input and free camera controls. Run it using `godot --headless -- --arrows`. The WebGL 2 smoke test in Chromium entered a live round, acquired pointer lock, held ArrowUp and ArrowLeft together and captured the resulting change of view.

Inspected rendered menu, gameplay and staged paint impact frames. Some splashes can extend past curved surfaces and corners. The native archives passed zip integrity checks. The Mac binary contains both arm64 and x86_64. The iPad archive contains the Xcode project with blank signing team, game pack and device and simulator libraries. Mac and iPad runtime behavior, signing, installation, controller and touchscreen use remain unverified.
