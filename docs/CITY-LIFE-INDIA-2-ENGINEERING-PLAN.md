# City Life: India 2.0 — Engineering Plan

## Product target

Build an original Indian open-world action/life-simulation game with a GTA-like *play experience*: third-person exploration, enterable vehicles, responsive driving, pedestrian and traffic simulation, missions, wanted/police gameplay, a readable city map, and a persistent player progression loop.

GTA titles are design references only. Do not copy proprietary source code, maps, missions, characters, names, models, textures, audio, or other protected assets. Use original code and assets with clear licences.

## Current repository audit (2026-12-14)

- The published game is a browser-based Three.js application.
- Most application markup, styles, game state, world construction, input, vehicles, missions, map and rendering logic currently live in one `index.html` file (about 81 KB).
- Three.js 0.160.0 is imported directly from jsDelivr; there is no package.json or bundler configuration at repository root.
- Existing systems include a player character, enter/exit vehicle flow, vehicle steering, traffic cars, pedestrians, police pursuit/wanted level, missions, tokens, shops, wallet/reputation, achievements, localStorage save, minimap/full map, GPS overlay, touch controls, day/night lighting, and a service worker.
- Existing progress is stored under localStorage key `cityLifeIndiaSave`, currently version 4. Preserve and migrate this data; do not reset player progress during refactors.
- Current rendering uses a single scene, a large static world, a capped device pixel ratio, shadow maps and a requestAnimationFrame loop. Camera drag changes pixel ratio, but performance must be measured rather than guessed.
- The vehicle entry flow currently hides the player, assigns the selected vehicle to `player.car`, and snaps the chase camera. The main loop updates the camera and renderer. The reported vehicle-entry blank-world issue needs reproducible browser testing and a targeted fix; do not assume the previous camera patch solved it.

## Non-negotiable quality gates

1. Keep the current live `main` branch stable while work is developed on this branch.
2. Make small, reviewable changes. Never replace the working game wholesale without a tested migration path.
3. Keep save compatibility for wallet, reputation, completed missions, ownership, achievements, tokens, player position and time.
4. No deployment until JavaScript syntax checks, asset/path checks, and gameplay smoke tests pass.
5. Test character mode, enter/drive/exit vehicle, steering direction, camera orbit/zoom, map/GPS, missions, save/reload, keyboard and touch.
6. Measure frame time and draw calls on desktop and a representative mid-range mobile device. Target stable frame pacing; degrade shadows, pixel ratio and distant detail before reducing gameplay responsiveness.
7. Avoid per-frame allocations and unnecessary scene traversal. Use delta-time movement, object reuse, distance-based updates and instancing where appropriate.
8. Keep the game playable if optional external assets fail to load; provide local procedural fallbacks.

## Target architecture

Move from the monolithic inline module to explicit ES modules, initially without introducing a mandatory build service:

- `src/main.js`: bootstrap, lifecycle and composition.
- `src/core/Game.js`: scene, renderer, camera, clock, resize and disposal.
- `src/core/GameState.js`: authoritative player/world state and save migration.
- `src/world/WorldBuilder.js`: roads, blocks, districts, landmarks and streaming boundaries.
- `src/player/PlayerController.js`: character movement, animation and interaction.
- `src/vehicles/VehicleController.js`: vehicle entry/exit, handling, collision and camera hand-off.
- `src/ai/TrafficSystem.js`: traffic lanes, signals and vehicle pooling.
- `src/ai/PedestrianSystem.js`: pedestrian spawning, navigation and interaction.
- `src/camera/ThirdPersonCamera.js`: character/vehicle follow, orbit, collision and recovery.
- `src/missions/MissionSystem.js`: mission state, objectives and rewards.
- `src/ui/HUD.js`, `src/ui/WorldMap.js`: UI and navigation.
- `src/performance/QualityManager.js`: adaptive quality and profiling hooks.

Extraction should be incremental: establish stable interfaces, move one subsystem at a time, and compare behaviour after each move. Do not split files mechanically if doing so creates circular dependencies or changes gameplay.

## Gameplay roadmap

### Phase 0 — Stabilise and measure
Reproduce vehicle-entry camera failure; add error reporting and a lightweight performance overlay; validate save/load and controls; establish baseline FPS/frame-time and draw-call measurements.

### Phase 1 — Modular foundation
Introduce ES module entry point and extract camera, vehicle control, input, save state and HUD behind clear interfaces. Keep the same public URL and existing save key.

### Phase 2 — GTA-style core feel
Polish third-person camera, character acceleration/turning, vehicle suspension/steering/braking/reversing, collision response, enter/exit animations and responsive controls.

### Phase 3 — Believable Indian city
Build a larger connected map with named districts, recognizable original Indian streetscapes, junctions, flyovers, markets, residential areas, transit, coast/riverfront, hospitals, police stations and interiors. Use level-of-detail and district streaming.

### Phase 4 — Living world
Lane-based traffic, traffic signal states, pedestrian navigation, ambient activity, day/night and weather, soundscape and interaction prompts.

### Phase 5 — Open-world progression
Mission chains, side activities, jobs, shops, properties, garages, vehicle selection/customisation, police/wanted gameplay, map markers and save slots.

### Phase 6 — Release quality
Desktop/mobile control profiles, accessibility, loading/error states, offline behaviour, cross-browser testing, performance budgets and deployment checks.

## Current branch scope

This branch starts with the audit and architecture contract. The live game remains untouched until the first extraction/fix passes the quality gates.


## Implementation log — 2026-12-14

### Completed on `city-life-2-foundation`

- Added reusable camera target/offset vectors and delta-time-based camera follow smoothing.
- Added a defensive recovery path when the active player/vehicle follow target contains invalid coordinates.
- Added adaptive rendering quality with three pixel-ratio tiers. The game samples frame time over short windows, lowers render resolution and shadow-map size when performance remains slow, and only raises quality after sustained headroom.
- Reduced shadow refresh frequency at lower quality tiers and while the camera is being dragged. Camera-drag resolution now respects the selected quality tier.
- Preserved the existing monolithic game implementation, public URL, controls, and `cityLifeIndiaSave` storage key while changes remain under review.

### Verification status

- JavaScript module syntax check: passed after the camera and adaptive-quality changes.
- GitHub Actions workflow runs for these commits: none were returned by the repository integration.
- Browser gameplay/performance tests: not yet performed. Do not merge or deploy based on syntax checks alone.

### Required manual smoke tests before release

1. Load the game from a clean tab and from an existing saved session; confirm saved wallet, missions, tokens, outfits and position remain intact.
2. Walk, sprint, turn the camera, zoom, and open/close the full map.
3. Enter a parked vehicle, drive forward/reverse, steer both directions, collide gently, exit safely, and repeat in another vehicle.
4. Confirm no blank world, frozen camera, invalid coordinates, or stuck input after tab switching and window resizing.
5. Run on desktop and a representative mid-range mobile device. Record average frame time and note quality-tier changes during camera orbit and driving.
6. Verify missions, tokens, services, wanted level, save/reload, and touch controls.

Only after these tests pass should the draft pull request be marked ready and considered for merge/deployment.


### Modular extraction — adaptive graphics quality

- Extracted the adaptive renderer-quality policy into `src/performance/QualityManager.js`.
- The game bootstrap imports the controller and delegates frame-time sampling, quality-tier changes, shadow refresh cadence and camera-drag resolution changes to it.
- The original game systems remain in the existing entry file; this is the first small module extraction, not a complete architecture migration.
- Both the main inline module (with imports removed for syntax parsing) and the extracted class passed JavaScript syntax checks. Import path and controller wiring were verified against the branch contents.
- No GitHub Actions runs or commit status checks were reported for the latest commit. Browser runtime tests are still required.


### Modular extraction — third-person camera

- Extracted the follow-camera calculations into `src/camera/ThirdPersonCamera.js` and wired the existing render loop to the controller.
- The controller owns reusable target/offset/desired vectors and preserves the existing character-versus-vehicle follow offsets, smoothing response, drag response and invalid-camera recovery threshold.
- The existing player/vehicle target validation and recovery remain in the game loop; vehicle entry/exit snap handling remains unchanged.
- JavaScript syntax checks passed for the inline game module, the new camera module and the adaptive quality module. The import path and call site were verified against the branch contents.
- Browser runtime, vehicle hand-off and camera feel tests are still outstanding; this extraction is not evidence of a measured FPS improvement.


### Modular extraction — vehicle interaction helpers

- Added `src/vehicles/VehicleInteraction.js` with two small helpers: nearest eligible nearby vehicle selection and safe vehicle exit-position selection.
- Updated the existing `toggleCar()` flow to use these helpers while leaving player visibility, occupied state, wanted-level behavior, camera snap, messages and save calls in the existing game bootstrap.
- Preserved the existing 7-unit entry range, 4-unit exit offsets, candidate order and 1.1-unit exit collision radius.
- JavaScript syntax checks passed for the inline game module and all three extracted modules. A small mocked behavior check passed for nearest-vehicle selection and exit-position selection; this is not a browser gameplay test.
- Vehicle entry/exit, steering, collisions and camera hand-off still require desktop and mobile browser testing before merge or deployment.


### Modular extraction — player vehicle driving

- Added `src/vehicles/VehicleDriveController.js` to own the player-controlled vehicle's acceleration, reverse limit, boost multiplier, drag/friction, steering and collision-gated movement.
- Wired the existing game loop to pass its already-sampled forward/steering inputs, delta time, boost state and existing `vehicleBlocked` collision policy into the controller. AI traffic, police pursuit, wheel animation and player/vehicle state remain in the bootstrap.
- Preserved the existing handling constants and steering inversion: acceleration 18 (boost 1.35×), reverse cap 7, forward cap 16/20, friction multiplier `Math.pow(.35, delta)`, steering rate 1.5, and collision stop behaviour.
- JavaScript syntax checks passed for the main inline module and the new controller. Browser handling tests, including steering feel, collisions and vehicle entry/exit, remain outstanding.
