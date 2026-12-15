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


## Lifestyle, amenities and residential ownership

The city must support everyday-life gameplay, not only story missions. Amenities should be physical places in the world with discoverable entrances, readable signage, interiors and useful interactions. Access and services can unlock district-by-district through story progress, local relationships, money, reputation or activity milestones.

### Clothing and personal appearance
- Enterable clothing shops with browsable categories and outfit previews.
- Purchase, equip, save and re-wear owned clothing; outfit changes persist across sessions.
- Distinct Indian-inspired everyday, formal, workwear, festive and streetwear collections, all original.
- Store stock, price ranges and availability can vary by district and unlock.

### Food and dining
- Street-food stalls, cafés, restaurants, bakeries and grocery/food shops.
- Buy food and trigger an eating interaction; use a balanced, clearly communicated health/energy benefit system.
- Food inventory or quick-use options should be simple and not interrupt exploration.
- Original regional Indian food variety, vendors, menus and shop identities.

### Tattoos, barber and appearance services
- Tattoo studios with selectable original designs and body placement, preview, pricing and persistent appearance.
- Barber/salon shops with hairstyles and facial-hair options where supported by the character model.
- Appearance changes should be previewable before purchase and saved.

### Gyms and fitness
- Enterable gyms with equipment stations and short, repeatable training interactions.
- Fitness progression should be gradual, capped and balanced; potential effects include stamina, sprint duration or strength only where the player systems support them.
- Gym access, trainers and advanced routines can unlock through missions or local reputation.

### Wider amenity network
Plan for hospitals/clinics, pharmacies, supermarkets, garages, vehicle showrooms, fuel stations, repair shops, banks/ATMs, cafés, restaurants, cinemas or entertainment venues, sports grounds, transit hubs, salons, laundries and other locally appropriate services. Each amenity must have a gameplay purpose; avoid adding empty storefronts solely to inflate the count. Some services may be available from the start while specialist locations unlock through missions, district access or affordability.

### Mission-gated opening model
- Introduce amenities in believable stages as the story opens new districts, builds trust with contacts or completes relevant missions.
- Use world feedback: shutters/signage, contact messages, map icons and journal notices should communicate when a business becomes available.
- Once unlocked, keep the amenity available for free exploration and repeat visits unless a story event explicitly changes it.
- Unlocking a business must not unexpectedly remove existing access or invalidate saved purchases.

### Residential access target: approximately 70%
Target roughly **70% of residential houses** to be enterable once the residential world is sufficiently built out. Treat this as a long-term world-density target, not a claim about the current prototype. The remaining homes can be locked, occupied/private, under renovation or inaccessible for clear world reasons.

To keep the target performant and varied:
- Use a library of modular, original interior layouts with district-appropriate furniture, lighting and clutter variations.
- Prioritise meaningful access: doors, entry/exit, interior navigation, residents where appropriate and occasional interactions.
- Vary home types and quality: compact flats, family homes, courtyard houses, apartments and premium residences.
- Add selected environmental storytelling, collectibles or small optional activities, without making every house a mission location.
- Use interior streaming/instancing and sensible occlusion or distance loading; avoid loading every interior simultaneously.
- Track house access and interior entry reliably; prevent player trapping, collision gaps and broken return points.

### Buyable properties and safehouses
- Add a property catalogue accessible through estate agents, listings, signs or phone messages.
- Properties have location, price, type, interior style, ownership state and any prerequisites.
- The player can inspect/visit a property, purchase it when eligible and receive persistent ownership confirmation.
- Owned homes become safehouses with reliable entry/exit, wardrobe access, save/rest functionality where implemented, and optional vehicle parking/storage where the world supports it.
- Provide a property/ownership screen showing owned properties, purchase price, location and available features.
- Use mission rewards, earned income and optional activities as sources of money; avoid pay-to-win or real-money purchase mechanics.
- Unlock higher-value homes and new neighbourhood property markets progressively, while keeping earlier owned homes usable.
- Property ownership, purchases, outfit inventory, tattoos and amenity unlock flags must persist in save data and survive version upgrades.

## Additional roadmap work

Add a dedicated **Lifestyle & Property** production phase after the core mission/map framework:
1. Define persistent player appearance, clothing inventory, food use, fitness stats, business unlock flags and property ownership data.
2. Implement one complete vertical slice each for a clothing shop, food outlet, tattoo/barber studio, gym and property purchase.
3. Validate entry/exit, purchase/equip/use flows, save/load persistence, UI feedback and controller/keyboard navigation.
4. Expand to more districts and amenity types using reusable systems rather than one-off scripts.
5. Increase residential interior coverage toward the approximately 70% target through modular layouts and performance testing.

Do not mark the 70% target or any amenity system complete based only on placeholder doors or decorative storefronts. Completion requires functioning interactions and a representative in-game verification pass.

## The 12 signature world-experience systems

These systems extend the existing mission, amenities, residential and property plans. They are design commitments and production targets, not claims that they are already implemented.

1. **Living Indian city:** strengthen district identities through locally grounded architecture, street layouts, transport, vendors, vegetation, signage, ambient sound and population patterns. Keep the fictional city original and culturally researched.
2. **Dynamic atmosphere:** build a readable day/night cycle, weather states (clear, overcast, rain, heavy monsoon and fog where appropriate), wet-surface response and seasonal visual variation. Weather must be performance-scalable and must not obscure essential navigation.
3. **NPC routines and memory:** give selected NPCs schedules, home/work destinations, activity states and lightweight player relationship memory. Use tiers of simulation and distance-based updates rather than running every NPC at full complexity.
4. **Consequential story choices:** add authored decision points with clear stakes, tracked outcomes and follow-up variations in dialogue, access, reputation or later missions. Preserve the existing ten-mission history and save values.
5. **Vehicle ownership and customisation:** expand vehicle classes and ownership with garages, paint, wheels, performance options, repairs, parking and persistent personal collections. Tune handling and upgrades for balance.
6. **Property lifestyle:** make owned homes and businesses persistent, inspectable and useful, with interior furnishing/decor choices, wardrobe, rest/save functions and vehicle parking only where the location supports it.
7. **Cultural calendar and city events:** stage original fictional festivals, coastal events, sports meets, markets and community celebrations. Events should have schedules, world dressing, optional activities and rewards; avoid treating any culture as a caricature.
8. **Law, evidence and reputation:** build a consistent response model based on witnessed actions, evidence, location and severity, with clear player feedback and lawful/peaceful resolution options where authored.
9. **Everyday activities:** add sports, fitness, fishing, boating, cycling, photography, delivery, taxi and driving challenges as complete, replayable activities with meaningful rewards.
10. **Secrets and discoveries:** use authored hidden locations, environmental storytelling, rare finds and optional mysteries. Reward exploration while avoiding excessive repetitive map clutter.
11. **Original radio and soundscape:** create original station identities, licensed-or-original music only, fictional presenters/news/traffic segments and district-aware ambience. Never use unlicensed commercial music.
12. **Photo mode and identity:** provide camera controls, composition options, poses, filters and saved captures, plus character/vehicle customisation that gives players a recognisable personal identity.

## Expanded production sequence for the 12 systems

- **A. Foundation and compatibility:** audit save data, input, scene bootstrap, rendering and current CI. Add versioned persistent state for reputation, discoveries, owned assets, event flags and player customisation without changing legacy story enum values.
- **B. World atmosphere vertical slice:** improve existing day/night lighting, add a small set of weather states and test visibility, rain performance and transitions in Marina Quarter before expanding.
- **C. Living-world vertical slice:** implement a small number of NPC schedules and memory states, then measure performance and persistence before scaling population.
- **D. Story and reputation slice:** introduce one meaningful branch with persistent outcome and a minimal reputation/evidence loop, without rewriting existing missions.
- **E. Lifestyle/vehicle/property slices:** deliver one complete end-to-end example of vehicle customisation, a buyable property, a shop/food service and an activity before multiplying locations.
- **F. Events, secrets and audio:** add one complete cultural event, one authored secret chain and original radio/ambient content; expand only after quality review.
- **G. Photo mode and release polish:** implement capture workflow and controls, then complete PC performance, accessibility, save migration, packaging and manual playtesting.

## Release and deployment gates

The first public target remains a tested Windows PC build. A playable demo should precede a full PC release. Android and iOS are separate future ports requiring interface redesign, input adaptation, memory/thermal/performance budgets, device testing and store compliance; they are not automatic exports of the PC build. Do not announce a release date until the relevant builds pass their gates.
