# Splat City Chicago · 0.5

A playable offline milestone for Godot 4.7.2. The native game does not contact a server, download assets or require an account. The optional browser preview needs an initial download and may lose saved progress if its site data is cleared.

## New in 0.5

Move the mouse without holding a button to look around. Left click or Z paints, right click or X enters precision view. I and K look up and down. O plus mouse movement orbits in third person. Hold C and press 1–9 for commands. Esc pauses and returns the cursor. Menu buttons display keyboard shortcuts. Press 1 to play, 2 to watch, 3 for career, 4 for controls and 5 for settings. Enter starts a configured match. Use Controls → Rebind Keys to change gameplay keys.

## New in 0.3

Release movement keys to stop immediately. Leaving the game window clears movement and pauses. Controller and touch sticks have a 20% dead zone. Middle drag or Alt + left drag orbits your athlete until release. In a spectator follow view, left drag also orbits. Middle click without dragging still pings.

Enable Aim Assist in Settings or Play → Match Rules. It nudges the view toward visible opponents close to the crosshair during precision view or paint action. All human credit rewards are halved while enabled. Starting funds, refunds, prices, XP and AI rewards are unchanged.

## New in 0.2

Up and Down move, Left and Right turn. Hold an arrow from each pair to steer while moving. Hold right click for slower, finer turns. The keys also work in the free spectator view. Select Controls → Rebind Keys to change them. WASD and mouse still work.

The plaza now includes windowed facades, a stepped skyline, truss lighting, occupied stands, scoreboards, textured stone and more detailed soft cover. Athlete meshes have shaped clothing, protective pads, segmented gloves, reflective masks and visible paint hits. The on-marker counter shows remaining paint. Splashes use six ink patterns with raised edges, short bursts and wet drips. Some decals can intersect or extend beyond sharply curved surfaces.

## Run

- **macOS** — Extract SplatCity-Mac.zip, move the app to Applications and open it. The universal app includes arm64 and x86_64. It has an ad hoc signature and no Apple notarization. Gatekeeper may block a downloaded build. If so, build locally from the supplied source or run the project in Godot. No Apple hardware was available for validation.
- **iPad** — This is an Xcode project, not an installable IPA. Extract the entire folder on a Mac with Xcode and iOS SDK installed. Open Chicago.xcodeproj. Select the Chicago target, then Signing & Capabilities. Set your Apple development team, use a unique bundle identifier, enable automatic signing and run on your connected iPad in landscape. Developer Mode may be required. Provisioning is a separate Apple setup step. A personal signing profile can expire. Test launch in airplane mode before traveling.
- **Source** — Import game/project.godot in Godot 4.7.2 standard and press F5. No plugins required. After installing matching official export templates, create build and preview folders beside game. Run the following commands from game. For iOS, replace the LOCALBUILD export placeholder with your actual Team ID first. The distributed Xcode project has the placeholder removed.
  
      godot --headless --editor --import
      godot --headless --export-release macOS
      godot --headless --export-release iOS
      godot --headless --export-release Web

Open the Web build via HTTP with WebGL 2 available. It is single-threaded. Hosting is only needed for this alternative.

## First match

Choose **Play**, select Current or Blaze, then set the two AI strengths separately. For a short match set First To to 1. Championship defaults to first to 7 with 120-second rounds. If time runs out with equal numbers standing the clock extends in 30-second intervals. Side switching flips the starts and directions, while the arena banners stay fixed. Team Deathmatch ends at 50 tags or 10 minutes. Capture the Bean gives five points each second to the team with more athletes in the ring. Turf scores the share of painted ground-grid coordinates last touched by each side, including impacts on vertical surfaces. Capture the Flag uses the flags at opposite gates. Touch theirs and return to your base. A dropped flag resets.

During the 20-second buy period press B. Equip one marker and optionally a single-use utility. Refund All on the utilities page resets both. Enter starts the round early. Tags earn 250, recent assists 100, a flag capture 350 and a win 900. Other round participants receive 500. Owned markers persist between rounds. Utilities expire on elimination. Choose Match Rules to set starting credits and championship round length.

Choose **AI vs AI** for ten autonomous athletes. Friendly AI applies to First Side. Mixed rolls each athlete separately at match start. For an automated bracket pick Championship and change Tournament from Single Match to a cup. The four cup names share the same four-club format. Two semifinals and the final run in sequence. For a quick demonstration choose one round. Tournament warmups shorten to three seconds and results advance after eight seconds.

## Inputs

| Action | Default |
|---|---|
| Move forward or back, turn left or right | Up / Down, Left / Right arrows |
| Walk, sprint, crouch, slide | WASD, Shift, Ctrl, Shift + Ctrl |
| Jump, lean | Space, Q / E |
| Look, paint, precision view | Mouse or I and K, left click or Z, right click or X |
| Refill, use utility | R, 1 |
| Shop, skip purchase phase | B, Enter |
| Command, mark location | Hold C and move mouse, F or middle click |
| Map, scores, pause | M, hold Tab, Escape |
| Spectator view, next, speed | V, Space, T |
| Free camera | Arrow keys, WASD, mouse, Space / Ctrl |

Keyboard actions can be swapped under Controls → Rebind Keys. Labels elsewhere describe defaults. Left-side touch drag moves and right-side drag looks. Hold CMD, drag toward a command, then release. Tap the minimap to enlarge it. Gamepad support is partial for movement, look, paint, jump, refill, ready and pause. Menu navigation uses the displayed shortcut keys, pointer or touch.

## Data and verification

Settings, key bindings, XP, wins, tags, cosmetic trim and six recent results are saved under Godot user data as league with a league.bak fallback. The career trim is visible on the menu athlete and first-person sleeves. The game does not save an ongoing match. On macOS the default folder is ~/Library/Application Support/Godot/app_userdata/Splat City Chicago/.

Run from game with a Godot editor binary. The suite is simulated at fixed steps. Look for SUITE PASS and check the log for engine errors. Run save recovery only with disposable user data. Benchmark requires a graphics display.

    godot --headless -- --suite
    godot --headless -- --arrows
    XDG_DATA_HOME="$(mktemp -d)" godot --headless -s checks.gd
    godot -- --bench

## Scope

This is an early playable release. The compact three-lane plaza has procedural scenery with a walk-through sculpture, elevated train, skyline, team gates, planters and cover. The chrome shader uses a panorama rendered in the arena. It does not reflect moving players. Rounded cover and sculpture movement bounds are approximated. There are no full underground, avenue, pavilion, fountain, lake or grandstand areas. Weather presets change lighting, clouds, fog, pavement gloss, windows and screen particles. There is no baked GI, live surface cleaning, full-body paint simulation or skeletal motion capture.

AI uses grid paths, visibility checks, aim variation, cover choices, memory and role rules. It can stall or bunch up. Rounds often finish before 90 seconds. Commands are short-lived priorities. There is no adaptive skill, detailed individual personality editor or persistent bot career. Story seasons, athlete rivalries, training courses, a full locker, complete custom rules, detailed replay presentation and the remaining four utility types are unfinished. The shop has functional stat bars without rotating 3D previews. Music and effects are original, with text callouts and no spoken announcer. The expanded map is read-only. Accessibility, controller and touch customization are partial. No native Metal tuning, ProMotion verification, device thermal testing or verified Apple performance numbers are available.

## Assets and licenses

All game geometry, HUD art, shaders, sounds, music and icon were made for this project. The arena panorama is a processed capture of the procedural environment. No third-party game models, recorded samples or hosted services are used. Anton and Barlow Condensed SemiBold come from the Google Fonts repository under the SIL Open Font License. See anton.txt and barlowcondensed.txt. Godot is MIT-licensed, with third-party notices in GODOT-LICENSE.txt and GODOT-COPYRIGHT.txt.
