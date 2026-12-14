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
