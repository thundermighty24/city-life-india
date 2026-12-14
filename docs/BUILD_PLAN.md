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
