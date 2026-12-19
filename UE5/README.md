# City Life India — Unreal Engine 5 (parallel project)

This is a separate Unreal Engine 5 native Windows project. The existing Godot project under `pc-game/` remains preserved and continues on its own branch/workflow.

## Current stage

**Milestone UE-G: timed junction traffic signals.** A central traffic-signal actor cycles east-west green, amber, north-south green and amber phases. The three scripted traffic cars cache the signal and wait at the central junction approach while their direction is red or amber, then continue when their direction turns green. The signal has simple coloured lamp visuals, and the zebra crossings remain marked around the junction.

This is a first traffic-rule prototype: it does not yet implement full vehicle physics, collision-aware queues, pedestrian signal phases, pathfinding or city-wide traffic coordination. The town, pedestrians, player car, HUD and two starter missions remain procedural greybox systems.

## Open with Unreal Engine

1. Install the matching Unreal Engine 5.9 release through the Epic Games Launcher.
2. Open `UE5/CityLifeIndia.uproject`.
3. Allow Unreal to generate project files and compile the C++ module.
4. Use Play (PIE) to test the central signal and the traffic routes.

## Starter controls

- W/A/S/D: move on foot
- Mouse: camera look
- Space: jump
- E: enter the nearby player car / exit the car
- W/S: accelerate / reverse while driving
- A/D: steer while driving
- F5: save player cash and mission progress to this PC
- F9: load the saved player progress
- Follow the coloured markers for the harbour and market supply missions

## Automation

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static project checks on every push to this branch, including traffic signal phases, red-light response, player progression, missions and world-spawn source checks. An actual Unreal Editor/Windows build requires a Windows self-hosted GitHub Actions runner with Unreal Engine 5.9 installed and `UE_ROOT` configured. The workflow includes an opt-in manual build job for that runner; GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
