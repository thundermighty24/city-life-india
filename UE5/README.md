# City Life India — Unreal Engine 5 (parallel project)

This is a separate Unreal Engine 5 native Windows project. The existing Godot project under `pc-game/` remains preserved and continues on its own branch/workflow.

## Current stage

**Milestone UE-D: first living-city and mission prototype.** The procedural coastal-town blockout now spawns looping pedestrian route actors, simple traffic cars following road waypoints, and a harbour parcel delivery mission. Walk or drive to the yellow marker near the bus stop to start the mission, then reach the cyan marker at the Old Pier to complete it. This is a first scripted greybox simulation: pedestrians do not yet use navigation meshes, traffic does not yet obey full traffic rules, and the mission has placeholder on-screen messages and reward text.

The town also includes the earlier third-person player and original red drivable vehicle prototype. These are prototype systems, not finished art or production vehicle physics.

## Open with Unreal Engine

1. Install the matching Unreal Engine 5.9 release through the Epic Games Launcher.
2. Open `UE5/CityLifeIndia.uproject`.
3. Allow Unreal to generate project files and compile the C++ module.
4. Use Play (PIE) to test the generated town, vehicle, pedestrians, traffic and harbour objective.

## Starter controls

- W/A/S/D: move on foot
- Mouse: camera look
- Space: jump
- E: enter the nearby player car / exit the car
- W/S: accelerate / reverse while driving
- A/D: steer while driving
- Reach the yellow bus-stop marker to start the harbour delivery mission
- Reach the cyan Old Pier marker to complete it

## Automation

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static project checks on every push to this branch, including player, vehicle, pedestrian, traffic and mission source checks. An actual Unreal Editor/Windows build requires a Windows self-hosted GitHub Actions runner with Unreal Engine 5.9 installed and `UE_ROOT` configured. The workflow includes an opt-in manual build job for that runner; GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
