# City Life India — Build Plan

## Product direction
A single-player, third-person, realistic-feeling open-world game set in an original Indian coastal city. The first target is desktop Chrome. Touch controls and mobile performance are a later milestone.

## Design pillars
1. **Indian place identity:** coastal promenade, dense mixed-use streets, neighbourhood markets, local food stalls, auto-rickshaws, two-wheelers, buses, temples and civic buildings. Cultural details should be respectful and grounded rather than decorative stereotypes.
2. **Readable driving:** stable enter/exit interactions, predictable steering, clear vehicle prompts, collision response and camera recovery.
3. **A living city:** traffic routes, pedestrian paths, changing time and weather, ambient city activity.
4. **Player progression:** story chapters, side jobs, local services, wallet, vehicle ownership and persistent saves.
5. **Performance before scale:** stream districts, use level-of-detail, limit dynamic shadows and test lower-end devices before expanding the map.

## Architecture direction
- Three.js renderer and scene bootstrap in small modules.
- Separate player controller, camera rig, vehicle controller, world/streaming, interaction, mission, UI and persistence modules.
- Keep gameplay state independent from the DOM.
- Use local save first; add Supabase only after the save schema and offline behavior are stable.
- Never put provider secrets in browser code.

## Active priority queue (work in this order)

The rebuild is the only active game foundation. Keep the existing production site and `main` unchanged until the rebuild has passed its release gates and the user has approved promotion.

1. **P0 — Stability and performance**
   - Keep the preview deploy isolated and verify its URL after every deployment.
   - Run the browser suite on every meaningful change; fix failing tests before adding features.
   - Profile frame rate and memory; keep shadows and pixel ratio conservative, avoid unnecessary per-frame allocations, and add a repeatable low-spec performance check.
   - Fix road, sidewalk, building and vehicle collision alignment; prevent the player and vehicles from spawning or drifting off the drivable world.
2. **P1 — Character and camera quality**
   - Replace the capsule-like placeholder with an original animated human character (idle, walk, run, turn).
   - Improve third-person camera follow, orbit limits, obstruction handling and camera recovery after vehicle exit.
   - Add reliable pedestrian proximity interaction and test the neighbourhood greeting activity.
3. **P2 — Driving and Indian traffic**
   - Tune bike, auto-rickshaw and car handling separately; verify acceleration, braking, reverse, steering and enter/exit cycles.
   - Add lane-aware traffic routes, safe following distances, junction behaviour and despawn/respawn boundaries.
   - Add original Indian vehicle silhouettes and readable road markings, crossings, signals and parking areas.
4. **P3 — Indian coastal city identity**
   - Build distinct market, residential, waterfront and civic streets with original signage and shopfronts.
   - Add grounded local details such as bus stops, food stalls, auto stands, streetlights and coastal promenade props.
   - Improve building variation, materials, vegetation and lighting without sacrificing frame rate.
5. **P4 — Gameplay systems**
   - Implement mission/activity framework, dialogue and objective tracking.
   - Add shops, wallet transactions, jobs, garage, vehicle ownership and upgrades.
   - Add police response and wanted level only after core movement and traffic are stable.
6. **P5 — Save, world simulation and release**
   - Add versioned local saves and reliable reload/restore tests; consider Supabase cloud saves only after local saves are stable.
   - Add day/night and weather with performance budgets.
   - Complete accessibility, desktop browser coverage and later mobile optimization.
   - Promote from the isolated preview only after all release gates pass and the user approves.

**Definition of done for each priority:** implementation committed to `india-open-world-rebuild`, relevant automated checks passing, preview deployment successful, and a quick visual/browser verification before moving to the next priority. Do not call a feature complete merely because code was committed.

## Milestones and release gates
### M0 — Playable blockout (in progress)
- A visible, lit coastal city blockout
- Player movement and orbit camera
- Basic original vehicles
- Enter, drive and exit interaction
- Browser smoke test

**Gate:** no uncaught browser errors; stable canvas startup; vehicle enter/drive/exit passes automated test.

### M1 — Reliable core
- Collision and safe vehicle exits
- Vehicle physics tuning and camera recovery
- Keyboard and touch controls
- Save/reload tests

**Gate:** repeated 10-cycle vehicle interaction test without lost player, black screen, invalid coordinates or stuck input.

### M2 — Living Indian city
- Pedestrian navigation and traffic AI
- Local shop fronts, food stalls and civic locations
- District identity and signage
- Day/night and weather

### M3 — Gameplay
- Mission framework and side activities
- Police and wanted system
- Economy, vehicle garage and upgrades
- Story and character dialogue

### M4 — Persistence and polish
- Local save versioning and migration
- Optional Supabase cloud save and authentication
- Accessibility, mobile optimization, performance profiling
- Release checklist and production deployment

## Intellectual property
All source code, world layout, names, missions, character designs, models, textures, sound and music will be original or appropriately licensed. The project may learn from broad open-world design conventions but will not copy GTA or other games' protected expression.
