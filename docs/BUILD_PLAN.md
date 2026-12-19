# City Life India — Native Windows PC Build Plan

## Product direction

City Life India is a single-player, third-person open-world game set in an original Indian coastal city. The active product target is a **native Windows PC game built with Godot 4.4.1**. The browser prototype is retired from the active product path; its history and backups are preserved.

The project is developed on the isolated `pc-only-main-migration` branch. The migration pull request to `main` remains draft and unmerged until the project, build pipeline, and release contents have been reviewed and the user explicitly approves promotion.

## Design pillars

1. **Indian place identity:** a believable coastal Indian city with distinct market, residential, waterfront, harbour, and civic districts; local transport, signage, shops, and public spaces should feel grounded and respectful.
2. **Responsive character and vehicles:** reliable third-person movement, readable interactions, satisfying vehicle handling, safe enter/exit, and camera recovery.
3. **A living city:** pedestrians with purposeful routines, traffic that yields and follows safely, public transport, market activity, and ambient street life.
4. **Meaningful progression:** story chapters, side jobs, local services, economy, vehicle ownership, and persistent player progress.
5. **Performance before scale:** profile real gameplay, control scene complexity, avoid unnecessary per-frame work, and expand the world in manageable districts.
6. **Original work:** use original or appropriately licensed code, models, textures, audio, music, characters, and story material.

## Current foundation

The Godot project currently includes:
- A playable Marina Quarter 3D blockout and third-person player movement.
- A drivable Marina sedan with enter/exit and chase-camera behaviour.
- Ambient pedestrians, road traffic, auto-rickshaws, motorcycles, and a Route 01 city bus.
- Market/shop browsing routines, zebra crossings, pedestrian crossing awareness, and traffic yielding/following-distance behaviour.
- Story mission framework, objective HUD, dialogue, courier activity, bus travel, pause menu, and basic local persistence/settings.
- A Windows export workflow that imports and parses the project, launches the main scene headlessly, exports the Windows build, and uploads a build artifact.

This is an evolving playable development foundation, **not a finished open-world game**. Automated headless checks and successful Windows exports do not replace full gameplay, performance, or release testing.

## Development and release rules

- Keep `main`, the default branch, and existing history untouched during development.
- Continue implementation on `pc-only-main-migration`; retain the draft migration PR until release gates are met.
- Bundle related work into meaningful milestones. Do not ask the user to test every small commit.
- For every meaningful change, run the Godot project validation and Windows export workflow; investigate and fix failures before proceeding.
- Distinguish automated validation from in-game verification. Do not claim a feature is gameplay-verified unless it has actually been exercised in-game.
- Provide a user testing build only at a substantial playable milestone or release-candidate checkpoint.

## Active priority queue

### P0 — Stability, correctness, and performance
- Keep the Godot project importable and the main scene launchable in headless mode.
- Audit runtime errors, node references, mission target names, save/load behaviour, and player/vehicle state transitions.
- Reduce repeated scene-tree scans and avoid unnecessary per-frame allocations in crowds and traffic.
- Add repeatable performance diagnostics and profile representative gameplay before increasing population or world size.
- Check collision boundaries, road/sidewalk alignment, safe vehicle exits, and off-world recovery.
- Keep the third-person SpringArm clear of moving cars, buses, auto-rickshaws and motorcycles; validate proxy collision layers in headless CI.
- Prevent market-stall supports and low canopies from visually intersecting the player route.

### P1 — Living Indian street systems
- Improve pedestrian route choice, crossing decisions, crowd spacing, and reactions to nearby vehicles.
- Make junction behaviour coherent for cars, buses, auto-rickshaws, motorcycles, and pedestrians.
- Expand useful street routines around shops, market stalls, bus stops, and public spaces.
- Add clear road signals/markings and ensure traffic behaviour responds to them rather than relying only on decorative props.
- Keep traffic and pedestrian systems deterministic enough to debug and efficient enough to scale.

### P2 — Character, vehicle, and interaction quality
- Replace procedural placeholder character presentation with original, higher-quality animated characters and varied pedestrians.
- Keep the player silhouette readable at gameplay distance: separated torso/waist/legs, proportionate backpack, clear clothing layers and consistent movement animation.
- Improve animation transitions, facial/body readability, camera obstruction handling, and interaction prompts.
- Tune each vehicle class independently; improve collision response, braking, steering, and recovery.
- Add useful interactions with shops, services, public transport, and important story characters.

### P3 — District and world expansion
- Develop distinct market, residential, waterfront, harbour, and civic areas with recognizable layouts.
- Add original shopfronts, signs, street furniture, local services, interiors, vegetation, lighting, and ambient audio.
- Introduce district boundaries and streaming/visibility strategies before expanding the playable footprint.
- Maintain consistent scale, navigation readability, and performance budgets.

### P4 — Story and progression
- Expand and validate the mission chain, dialogue, objectives, rewards, and mission-state transitions.
- Add side activities and a coherent economy, shops, garage, vehicle ownership, and upgrades.
- Build save-safe progression so mission, wallet, activity, and ownership states restore consistently.
- Add advanced systems such as police response only after core movement, traffic, and mission foundations are reliable.

### P5 — Persistence, simulation, accessibility, and polish
- Implement versioned local save slots with migration and automated reload/restore tests.
- Add day/night and weather systems with clear performance budgets.
- Improve audio, accessibility, input remapping, settings, menus, and onboarding.
- Conduct broad Windows hardware/performance testing and fix release-blocking defects.

## Milestones and gates

### M0 — Native PC foundation
- Godot 4.4.1 project and main scene.
- Player movement, camera, basic vehicle driving, and a visible coastal district.
- Headless project validation and Windows export.

**Status:** foundation established; ongoing gameplay verification and refinement remain.

### M1 — Reliable playable core
- Robust player/vehicle transitions, collision, camera recovery, and save/load.
- Mission and interaction state correctness.
- Repeatable automated checks for critical state transitions.

**Implementation status (December 19, 2026):** camera/vehicle occlusion and player silhouette corrections are being added with an automated camera-collision gate. Existing mission, save, vehicle and story-integrity checks remain in place. Full Windows gameplay verification is still outstanding.

**Gate:** critical movement, vehicle, mission, and save flows pass automated checks and are verified in a substantial in-game session.

### M2 — Living city
- Believable pedestrian routines and traffic interactions.
- Functional junction and crossing behaviour.
- Distinct street activity and public transport.

**Implementation status (December 19, 2026):** the first schedule-aware layer is implemented on the development branch. Market, commuter, residential and evening pedestrian profiles now respond to the in-game clock and weather; ambient cars, buses, auto-rickshaws and motorcycles respond to rush-hour and monsoon conditions. Existing junction signals, marked crossings and public-transport routes remain integrated. Automated integrity coverage has been added. M2 is still **in progress** pending broader route/junction scenarios, performance profiling and in-game Windows review.

**Gate:** representative city traffic and pedestrian scenarios run without obvious deadlocks, unsafe crossings, or major performance regressions.

### M3 — Expanded world and gameplay
- Multiple recognizable districts and meaningful interiors/services.
- A coherent story campaign and side activities.
- Economy, garage, and progression systems.

**Gate:** a complete playable progression loop can be finished and saved/restored.

### M4 — Release candidate
- Stable versioned saves, settings, accessibility, audio, and polish.
- Performance and compatibility checks across representative Windows PCs.
- Packaging, clean installation, and release documentation.

**Gate:** no known release-blocking defects, verified Windows package, completed gameplay review, and explicit user approval before promotion to `main` or public release.

## Intellectual property

The project should use original or appropriately licensed creative assets and content. It may learn from broad open-world game conventions but must not copy another game's protected characters, story, maps, assets, music, or distinctive expression.
