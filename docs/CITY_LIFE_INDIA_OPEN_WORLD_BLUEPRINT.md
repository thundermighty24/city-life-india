# City Life India — PC Edition
## Open-world design direction and production blueprint

**Design reference:** the broad open-world structure and player experience of classic character-driven sandbox action games, especially the mission-strand, city-progression and systemic-world approach associated with GTA: San Andreas.

**Originality rule:** City Life India must use original characters, storylines, dialogue, locations, names, art, UI assets, audio, missions and code. The reference is for high-level structure and design patterns only. Do not reproduce Rockstar maps, characters, logos, interface artwork, mission beats, dialogue, music or proprietary assets.

## Product vision

A third-person, story-driven open-world action-adventure set in a fictional Indian coastal metropolis. The player explores a living city, builds relationships with local characters, chooses between concurrently available mission strands, earns money, acquires access to new activities and districts, and gradually uncovers a larger original conspiracy.

The goal is a cohesive PC game—not a browser game and not a sequence of disconnected demos.

## Core design pillars

1. **A city that feels alive:** connected districts, readable landmarks, traffic, pedestrians, shops, services, ambient events, interiors, weather/time-of-day atmosphere and district-specific identity.
2. **Character-led mission strands:** several named contacts offer independent chains, each identified by a distinctive map letter/icon. Multiple strands can remain available at once; progress in one can unlock people, places, activities or story revelations in another.
3. **Player freedom:** the player can roam, drive, explore, earn, interact and return to missions without being forced through one uninterrupted linear chain.
4. **Clear navigation and feedback:** a full map, minimap, player marker, contact markers, mission targets, destination labels, distance cues, mission briefings and a journal.
5. **Systemic gameplay:** walking, sprinting, jumping, vehicle entry/exit, vehicle classes, traffic, collision response, interaction, money/rewards, activities and save/load systems.
6. **A coherent presentation layer:** original HUD, pause menu, map screen, mission start/completion presentation, phone/messages, character portraits or identity cards, audio cues and accessibility settings.
7. **Progression with purpose:** mission unlocks, district access, safehouses/properties, services, player stats, rewards, collectibles and replayable activities, introduced in stages.

## Mission architecture

### Main story
Keep the existing Arjun / missing harbour-cargo investigation as the central narrative. Preserve the meaning of existing mission stages and old save values. Existing missions 1–10 remain part of the game's history and must not be casually renumbered or discarded.

### Character strands
Create independent strand state, separate from the legacy linear story manager:
- **R — Rafiq:** garage, vehicle recovery, repair and driving challenges.
- **L — Dr. Leela:** community support, medical supply runs and neighbourhood emergencies.
- **D — Officer Dev:** lawful port investigations, patrol support and witness leads.
- **N — Nisha Thomas:** records, archives and information-gathering.
- **K — Kavya Nair:** port approvals, logistics and compliance work.
- **I — Imran:** courier routes, timed deliveries and local connections.
- **M — Main investigation:** central story missions and major narrative milestones.

These are original working strand identities, not a final restriction on the cast. Each contact should have a distinct voice, location, mission style, unlock conditions and strand progress.

### Mission lifecycle
Each strand needs: locked / available / active / completed states; mission briefing; objective sequence; target tracking; completion and reward; follow-up unlocks; journal history; and save persistence. The player should be able to switch the tracked mission without erasing progress in other strands. A strand may have prerequisites, but avoid a single global stage blocking all other content.

### Map language
Use concise, readable original contact initials or symbols (R, L, D, N, K, I, M). Distinguish available, active, completed and locked contacts using shape, colour and/or a small status treatment; never rely on colour alone. Show markers on the world map and, where useful, the minimap. The tracked objective should be visually distinct from mission-giver markers.

## World and district plan

Build the city as a connected region with distinct neighbourhood identities rather than isolated test areas. Existing Marina Quarter and East Harbour are foundations. Expand with original districts such as:
- Old Town / market streets
- Central business and civic district
- Residential neighbourhoods
- Industrial / port logistics zone
- Coastal promenade and ferry approaches
- Outskirts / highway and rural edge

Each district should have a road network, landmarks, ambient population/traffic profile, activities, services and a reason to visit. Expansion must preserve navigable connections and avoid empty decorative sprawl.

## Player and vehicle systems

Current third-person movement and vehicle work are foundations, not final scope. The target system includes responsive movement, camera options, interaction prompts, vehicle entry/exit, distinct handling classes, traffic rules/avoidance, vehicle damage feedback, safe vehicle spawning, and reliable input remapping. Add swimming, cycling, boats, combat or wanted/police systems only after their design, animation, controls and safety/quality requirements are scoped; do not pretend these systems exist before implementation.

## UI / UX surfaces

- **HUD:** health/armour if implemented, stamina, money, time, district, tracked mission and contextual prompts.
- **Minimap:** player heading, nearby contacts, objective and route/edge guidance.
- **Full map:** district names, roads, discovered landmarks, contacts, activities, filters and selected waypoint.
- **Mission journal:** strand tabs or filters, active objectives, completed missions and unlock notes.
- **Phone/messages:** incoming contact messages, mission invitations and story updates.
- **Pause/settings:** resume, map, journal, controls, audio, display, accessibility and save/load where supported.
- **Mission presentation:** briefing, objective updates, completion feedback and rewards, with original visual language.

## Production roadmap

### Phase 0 — Protect the foundation
Audit project structure, save format, mission stages, input actions, scene generation, HUD and build workflow. Preserve old saves and current playable areas.

### Phase 1 — Core open-world framework
Introduce independent mission-strand data/state, mission contact registry, mission journal model, tracked-mission selection, unlock rules and save migration. Do not break legacy story progression.

### Phase 2 — Map and presentation
Build the full map and upgrade the minimap with contact letters, mission states, objective routing, district labels and selection. Establish the original HUD, pause menu, journal and phone/message visual system.

### Phase 3 — Character mission strands
Activate multiple original contact strands with small, complete mission chains and distinct gameplay verbs. Add rewards, replay/history and cross-strand unlocks.

### Phase 4 — City expansion and activities
Expand connected districts, interiors, shops, services, side activities, ambient events and traffic/pedestrian variety. Prioritise playable density over map size.

### Phase 5 — Player, vehicles and world systems
Improve animation, camera, vehicle classes, entering/exiting, traffic behaviour, interaction feedback, economy and persistence. Add additional systems only when they can be implemented and tested properly.

### Phase 6 — Polish and release readiness
Performance profiling, input/controller support, graphics/audio settings, accessibility, save reliability, bug fixing, Windows packaging and genuine in-game playtesting.

## Quality gates

- Every code change must pass the repository's available Godot parse/headless checks and Windows build workflow where applicable.
- Automated build success is not proof of visual quality or gameplay correctness. Record visual/manual playtest items separately and ask the player to verify only when a real in-game check is required.
- No feature is labelled complete until it is implemented, integrated, and checked at the appropriate level.
- Keep the native Godot PC game (pc-game/) separate from the browser prototype at the repository root.
- Prefer small, reversible commits and test after each meaningful system change.

## Current baseline (verified by source inspection)

The PC project currently has a generated 3D city, third-person player controller, vehicles and ambient traffic/pedestrians, enterable interiors, a minimap with one tracked objective marker, a basic HUD, a world clock, and a legacy single-stage story mission manager with ten connected story missions. It does not yet provide the full multi-strand mission framework, character-letter map layer, full interactive city map, complete journal/phone/menu suite, or the full systemic feature set described above.
