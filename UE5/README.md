# City Life India — Unreal Engine 5 (parallel project)

This is a separate Unreal Engine 5 native Windows project. The existing Godot project under `pc-game/` remains preserved and continues on its own branch/workflow.

## Current stage

**Milestone UE-J: building façades and outdoor atmosphere.** Procedural buildings now have repeated window frames, dark glass, mullions, entrance-door details and rooftop water-tank silhouettes. Road corridors have raised kerb strips and additional roadside trees. The town spawns a warm directional sun, movable sky-light fill and light coastal haze.

These improvements are still original primitive greybox art. The lights and fog are runtime scene actors using Unreal's built-in components; final exposure, shadow quality and performance still need a real Unreal Editor play test. Building windows, doors, water tanks, trees and kerbs are static box-based meshes, not finished art assets.

The wider foundation includes the player placeholder, a drivable red car prototype, pedestrians, signal-controlled crossings, car/auto/bus traffic silhouettes, a tea-shop interior, basic same-lane traffic following, two starter missions, a cash/objective HUD and local save/load.

## Open with Unreal Engine

1. Install the matching Unreal Engine 5.9 release through the Epic Games Launcher.
2. Open `UE5/CityLifeIndia.uproject`.
3. Allow Unreal to generate project files and compile the C++ module.
4. Use Play (PIE) to inspect the building façades, coastal light and roadside details.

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

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static project checks on every push to this branch, including building façade details, outdoor lighting actors, traffic headway, pedestrian crossing behaviour, save/load and mission progression. An actual Unreal Editor/Windows build requires a Windows self-hosted GitHub Actions runner with Unreal Engine 5.9 installed and `UE_ROOT` configured. The workflow includes an opt-in manual build job for that runner; GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
