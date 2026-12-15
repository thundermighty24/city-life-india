# City Life India — PC Edition

Native Windows-PC story game development track, built with Godot 4.4.1. Separate from the existing browser preview.

## Current playable slice
- Third-person movement, mouse camera, sprint and jump.
- First drivable Marina sedan with enter/exit, chase camera, acceleration, reverse, steering, braking and handbrake.
- Procedural Marina Quarter blockout, waterfront pier, cargo props, buildings and palms.
- Five ambient pedestrians following simple walking routes around the district.
- First multi-step story mission: **The Missing Entry**.
- Talk to Maya, find the torn harbour log page on the old pier, then return it to Maya.
- Objective HUD, dialogue and mission state progression.
- Headless Godot project validation and Windows export workflow.

## Controls
- WASD: move
- Mouse: look
- Shift: sprint
- Space: jump
- E: interact / enter or exit vehicle
- While driving: W accelerate, S reverse, A/D steer, Space brake, Shift handbrake
- Escape: release mouse; click to recapture

## Run locally
1. Install Godot 4.4.1 (standard editor build).
2. Import the pc-game/project.godot project.
3. Press F6/F5 to run the main scene.

## Honest scope
This is an early playable vertical slice, not a finished GTA-scale game. Full city content, vehicles, traffic AI, combat, police response, interiors, animation, voice, save/load and advanced story branches remain planned milestones. All characters, writing, map layouts, assets and music must be original; no GTA game content is copied.

The existing browser prototype remains untouched.


### Ambient traffic
- Four lightweight traffic cars circulate along the Marina Quarter's main coastal road in opposing lanes.
- Cars use generated low-cost meshes and configurable paint colours and cruise speeds.
- Traffic is visual ambient simulation at this stage; it is not yet a full traffic physics, collision, or AI navigation system.


### Save and resume
- Story mission stage is saved locally in Godot's `user://city_life_india_save.cfg` when story objectives advance.
- Player position and facing are saved automatically every five seconds and when the player node exits.
- On the next launch, the saved player position and mission stage are restored on that same PC account.
- Save data is local to the device; cloud synchronisation and multiple save slots are not implemented yet.
