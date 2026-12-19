# City Life India — PC Edition

Native Windows-PC story game development track, built with Godot 4.4.1. Separate from the existing browser preview.

## Current playable slice
- Third-person movement, mouse camera, sprint and jump.
- First drivable Marina sedan with enter/exit, chase camera, acceleration, reverse, steering, braking and handbrake.
- Procedural Marina Quarter blockout, waterfront pier, cargo props, buildings and palms.
- Marina market, sidewalk, junction-crossing, mall, festival, residential and Old Town pedestrians with route loops, browsing pauses, idle gestures and crossing awareness.
- A twelve-chapter main investigation chain, with the first two story arcs introducing the harbour-log and cargo-manifest leads; later chapters extend the port-security and family-radio investigation.
- Talk to Maya, find the torn harbour log page on the old pier, then return it to Maya.
- Objective HUD, dialogue and mission state progression.
- Functional pause menu with Resume, Save Game, Settings and Quit to Desktop.
- Persisted mouse sensitivity and master-volume settings.
- Repeatable courier side job with parcel pickup, minimap objective guidance and rupee rewards.
- Two Route 01 bus stops (Marina Central and East Harbour), each with a live arrival board and waiting commuters; the bus dwells at both stops, charges ₹10, checks available cash, and supports passenger boarding, ride-along travel and disembarking at stops.
- Ambient city buses include eight visible seated commuters in varied clothing and skin-tone palettes, with subtle idle body movement; waiting pedestrians gather at both bus shelters and can autonomously board, ride and disembark on Route 01.
- Courier career record persists locally; every third completed delivery grants a ₹50 milestone bonus on top of the ₹150 base reward.
- Headless Godot project validation and Windows export workflow.

## Controls
- WASD: move
- Mouse: look
- Shift: sprint
- Space: jump
- E: interact / enter or exit vehicle / board or leave a stopped city bus
- City bus: ₹10 fare is deducted automatically when boarding; the cash balance is saved locally
- While driving: W accelerate, S reverse, A/D steer, Space brake, Shift handbrake
- Escape: open/close pause menu
- Pause menu: Resume, Save Game, Settings (mouse sensitivity and master volume), Quit to Desktop
- Click the game window to recapture the mouse after resuming

## Gameplay-core validation
The PC validation workflow checks project import and launch, the story mission target graph, vehicle/player and bus interaction invariants, graphics shadow budgets, save backup recovery, and full story save/reload through the final chapter. Automated checks do not replace manual gameplay testing on Windows hardware.

## Milestone B — Living Indian City

The first schedule-aware city simulation layer is now integrated into the native PC project:

- Market shoppers, roadside customers and Old Town square visitors follow daytime activity; residential walkers use a neighbourhood day/night rhythm.
- Bus-stop commuters become most active during morning and evening travel periods, while mall and festival visitors become busier later in the day.
- Pedestrian activity reacts to clear, overcast and monsoon weather. Each pedestrian caches its routine speed response instead of querying the city clock every rendered frame.
- Cars, city buses, auto-rickshaws and motorcycles share a rush-hour and weather-aware speed policy, refreshed alongside their existing crossing, signal, player-yield and following-distance checks.
- The existing junction signals, marked crossings, Route 01/02 public transport and local street routines remain part of the same simulation.

The new headless living-city integrity check verifies the daypart relationships and traffic/weather speed response. This is an automated systems check, not a substitute for visual gameplay and performance testing on Windows hardware. The milestone remains in progress while route variety, junction edge cases and broader city-density performance are developed and reviewed.

## Video review fixes — December 19, 2026

A 29.8-second Windows gameplay capture was reviewed frame by frame. It showed the early market-stall canopy sitting too close to the player silhouette and the third-person camera passing through ambient vehicle geometry at close range. This update raises the market canopy, adds collision to its supports, gives the player a more readable torso/leg silhouette, and adds physics-synchronised occlusion bodies to cars, buses, auto-rickshaws and motorcycles. The new camera-collision integrity test verifies the spring-arm masks and one proxy per ambient vehicle.

The clip also confirms that the current visuals remain a procedural low-poly development build. The character refinement is an interim silhouette improvement, not a replacement for a fully animated original character rig. Building art, street materials, traffic/character animation, camera polish and district density remain active production work.

## Run locally
1. Install Godot 4.4.1 (standard editor build).
2. Import the pc-game/project.godot project.
3. Press F6/F5 to run the main scene.

## Honest scope
This is an early playable vertical slice, not a finished GTA-scale game. Full city content, vehicles, traffic AI, combat, police response, interiors, animation, voice, advanced save/load and story branches remain planned milestones. All characters, writing, map layouts, assets and music must be original; no GTA game content is copied.

The existing browser prototype remains untouched.

### Ambient traffic
- Four lightweight traffic cars circulate along the Marina Quarter's main coastal road in opposing lanes.
- Cars use generated low-cost meshes and configurable paint colours and cruise speeds.
- Traffic is visual ambient simulation at this stage; it is not yet a full traffic physics, collision, or AI navigation system.

### Save and resume
- Story mission stage is saved locally in Godot's `user://city_life_india_save.cfg` when story objectives advance.
- Player position and facing are saved automatically every five seconds and when the player node exits.
- Courier delivery career count is stored in the same local save file.
- On the next launch, the saved player position, mission stage and courier career record are restored on that same PC account.
- Save data is local to the device; cloud synchronisation and multiple save slots are not implemented yet.

### Pause menu and settings
- Press Escape to pause or resume; the game world pauses while the menu remains interactive.
- Save Game writes the current player position and story stage to the local save file.
- Settings persist mouse sensitivity and master-volume level on the same PC account.
- Quit to Desktop saves before closing the game.

### Story mission 2 — The Paper Trail
- After completing The Missing Entry, speak with Ravi near the fish market.
- Search the storehouse for a missing warehouse cargo manifest, then return it to Ravi.
- The second mission introduces a new lead and expands the story investigation. Dialogue and mission state persist locally.

### Courier side job
- Accept the job from the dispatcher at the market road, collect the parcel at the west-side stores, and return it to the dispatcher.
- The active delivery objective takes priority over the story objective on the minimap.
- Both Marina and East Harbour bus stop boards update from the bus position and dwell state. Arrival seconds are approximate.
- Each completed delivery pays ₹150; every third delivery adds a ₹50 milestone bonus.
- The completed-delivery count persists locally. An unfinished delivery resets on a fresh game launch.


### Route 01 stop-side commuter reactions
- Waiting commuters at Marina and East Harbour now monitor the named city bus and react when it is dwelling near their stop.
- On arrival, they walk from their waiting spots toward the curb and turn to face the bus; after it departs, they return to their original waiting positions.
- Stop-side commuters now approach the curb and autonomously board a stopped Route 01 bus when seats are available. They ride as visible passengers and disembark at a later route stop; the player fare/boarding flow remains separate. This is a lightweight first-pass passenger simulation, not a full transit crowd or pathfinding system.


### Autonomous Route 01 passenger prototype
- Stop-side commuters can board the bus during its dwell window, up to four autonomous passengers at once.
- Boarding commuters retain their curb-side starting position and smoothly walk across to the passenger doorway before moving into their reserved seats; arriving passengers move back to the doorway before stepping off beside the bus. Boarded commuters travel with the bus and resume walking after disembarking.
- Player boarding remains separate and continues to use the ₹10 fare check.


### Autonomous passenger seat handling
- The bus reserves four distinct interior passenger positions and assigns the first free seat when a commuter boards.
- Seat assignments are tracked independently of passenger-list order, so a passenger leaving does not cause another rider to be placed in an occupied seat.


### Passenger boarding and exit animation
- Autonomous riders use a short eased movement from the entrance to their reserved seat after boarding.
- At their destination stop, riders move back to the doorway before being placed beside the bus and resuming their walking behaviour.
- The animation is lightweight and code-driven; it does not yet use motion-captured or skeletal character animations.


### Bus shelter commuter queue spacing
- Waiting commuters have dedicated queue-slot positions at both Route 01 shelters, separate from their curb-approach positions.
- When the bus is away, commuters return to their assigned waiting slots; when it arrives, they move toward their individual curb positions rather than converging on one point.
- The spacing is a lightweight two-person queue setup at each stop, not a general-purpose crowd-navigation or collision-avoidance system.


### Ambient pedestrian movement variety
- Each ambient pedestrian receives a small, stable per-character walking-speed variation, so nearby people do not move in lockstep.
- The variation also affects walking gait timing and bus-stop approaches while keeping the existing configured speed as the baseline.
- This is a lightweight movement variation, not a full crowd-navigation or pedestrian avoidance system.


### Natural curb-to-bus boarding transition
- Autonomous commuters now begin the boarding animation at their actual curb-side position and move toward the bus entrance before taking their reserved seat.
- The transition uses the bus's local coordinate space so the animation remains attached to the moving bus during the boarding sequence; the existing seat reservation and player fare flow are unchanged.


### Junction crosswalk awareness
- Two ambient pedestrians use the existing painted junction crosswalk rather than cutting across an unmarked part of the road.
- Before entering the marked crossing, they check nearby vehicles in the ambient traffic group and wait until the crossing segment has a clear buffer.
- Their movement stops at the waypoint instead of stepping past it, keeping the crossing endpoints consistent.
- This is a lightweight proximity-based crossing rule, not a complete traffic signal, collision, or road-rule simulation.


### Two-way junction crossing behaviour
- Ambient cars, auto-rickshaws and motorcycles now detect pedestrians assigned to the marked junction crossing.
- Traffic slows when a crossing pedestrian is nearby and pauses at very close range, then resumes its configured cruise speed as the crossing clears.
- Wheel animation follows the reduced movement speed so the vehicles do not appear to roll at full speed while yielding.
- This is a proximity-based ambient traffic behaviour for the marked crossing only; it is not a full traffic-light, braking-distance, collision, or general vehicle AI system.


### Pedestrian–traffic yielding handshake
- Cars, auto-rickshaws and motorcycles publish their current movement speed while applying the crossing-yield rule.
- A crossing pedestrian treats a nearby vehicle that has fully yielded as safe to pass, instead of waiting indefinitely for the vehicle to leave the crossing buffer.
- Moving traffic still blocks entry until it slows or stops; this remains a lightweight proximity protocol rather than full collision physics or traffic-signal logic.


### Marina market street dressing
- The fish stall now has a visible fresh-catch display, the cafe has a snack counter display, and the supply stall has stacked goods.
- Each market stall receives a warm overhead light that joins the existing dusk/night lighting cycle.
- These are lightweight procedural props and lights; no extra physics bodies or high-cost effects are added.

### Marina market shopper browsing
- The three market shoppers now pause at their designated stall-side waypoints for a few seconds and turn toward the relevant counter before continuing their walking routes.
- Each shopper has a stall-specific look target and a slightly different browsing duration, adding variation without adding physics bodies or changing player money/merchant interactions.
- This is a lightweight ambient browsing behaviour; shoppers do not yet buy items or trigger vendor transactions.

### Ambient market vendor acknowledgement
- The fish-market vendor now notices nearby ambient pedestrians, turns toward the closest shopper and gives a brief welcoming hand gesture.
- A cooldown prevents the greeting gesture from repeating continuously while a shopper remains nearby; the vendor returns to a gentle idle animation afterward.
- This is ambient visual behaviour only: it does not start dialogue, spend player money, or change story progression.

### Market shopper acknowledgement gestures
- When a shopper reaches a designated browsing pause, they briefly lift a hand and make a subtle head acknowledgement toward the stall before settling back into their browsing pose.
- The gesture is short and only plays during the existing market browsing pause; walking routes and vendor greeting cooldowns remain unchanged.
- This is ambient visual feedback only and does not create purchases, spend money, or alter mission/story state.

### Roadside shopkeeper customer acknowledgement
- The Chaya Kada and Coastal Stores shopkeepers now notice nearby ambient pedestrians, turn toward them and give a brief welcoming hand gesture.
- A six-second cooldown keeps the greeting from looping while a pedestrian remains nearby; the shopkeeper returns to the existing idle arm movement afterward.
- Existing player interactions, tea purchase pricing, stamina recovery, and save behaviour are unchanged.
- This is ambient visual behaviour only; pedestrians do not trigger purchases or modify the player's balance.

### Roadside storefront browsing
- The Chaya Kada and Coastal Stores pedestrian customers now pause at two storefront-side route points, turn toward the relevant counter and briefly browse before continuing their loop.
- Each shop has its own look target and slightly different browsing duration; the existing brief shopper acknowledgement gesture is reused.
- The behaviour is ambient-only. It does not trigger tea purchases, store transactions, player balance changes, or mission progression.

### Vendor greeting head nods
- The Marina fish-market vendor and both roadside shopkeepers now add a small, natural head nod while greeting a nearby ambient shopper.
- The nod is timed with the existing short hand greeting and eases back to a neutral pose; vendor detection, cooldowns, customer routes, purchases, player cash and mission state are unchanged.
- This is a lightweight visual animation only.

### Shopper counter inspection lean
- Market and roadside storefront shoppers now lean forward slightly during their existing counter-browsing pauses, then return upright before continuing their route.
- The movement reuses the existing browsing state and does not change route timing, vendor interactions, purchases, player cash, stamina, or story progression.
- This is ambient visual behaviour only.

### Marina RTO vehicle registration
- A separate registration desk now sits beside the Marina vehicle inspection centre.
- Registration is available only after the vehicle has passed the safety inspection; the player must bring the parked vehicle to the desk and exit it.
- A one-time ₹250 fee issues a local registration certificate with a generated `KL-07-CI-####` registration number.
- The registration number, fee record and registered-state flag are saved through the existing world progression profile; returning to the desk displays the existing registration instead of charging again.
- Successful registration adds two city reputation points. This is an in-game local record, not a real-world vehicle registration or legal document.
