# City Life India — Unreal Engine 5 (parallel project)

This is a separate Unreal Engine 5 native Windows project. The existing Godot project under `pc-game/` remains preserved and continues on its own branch/workflow.

## Current stage

**Milestone UE-H: pedestrian crossing behaviour and Indian traffic silhouettes.** Two pedestrians use the marked central crosswalks and wait on the pavement until the matching vehicle direction has a full green phase. Their route reverses at each pavement edge, and a simple leg swing/body bob provides a placeholder walking cycle. The traffic signal exposes safe crossing phases for both road directions.

The traffic fleet now includes a small car, a three-wheel auto-rickshaw silhouette and a larger city-bus silhouette using the same scripted waypoint movement and junction light checks. These are distinct procedural greybox shapes, not detailed or licensed vehicle models.

The game foundation also includes the third-person placeholder player, a player-driven red car, looping pedestrian routes, basic traffic, two starter missions, a cash/objective HUD, and local save/load. These remain early gameplay prototypes. Pedestrian routes are authored waypoints, vehicles do not yet have full collision-aware queues, signal coordination covers one central junction, and player cash/missions are saved locally rather than synced to the cloud.

## Open with Unreal Engine

1. Install the matching Unreal Engine 5.9 release through the Epic Games Launcher.
2. Open `UE5/CityLifeIndia.uproject`.
3. Allow Unreal to generate project files and compile the C++ module.
4. Use Play (PIE) to test the traffic lights, crosswalk pedestrians and vehicle silhouettes.

## Starter controls

- W/A/S/D: move on foot
- Mouse: camera look
- Space: jump
- E: enter the nearby player car / exit the car
- W/S: accelerate / reverse while driving
- A/D: steer while driving
- F5: save player cash and mission progress to this PC
- F9: load saved player progress
- Follow the coloured markers for the harbour and market supply missions

## Automation

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static project checks on every push to this branch, including pedestrian full-green crossing gates, walk-cycle source, traffic vehicle types, signal phases, save/load and mission progression. An actual Unreal Editor/Windows build requires a Windows self-hosted GitHub Actions runner with Unreal Engine 5.9 installed and `UE_ROOT` configured. The workflow includes an opt-in manual build job for that runner; GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
