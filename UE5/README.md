# City Life India — Unreal Engine 5 (parallel project)

This is a separate Unreal Engine 5 native Windows project. The existing Godot project under `pc-game/` remains preserved and continues on its own branch/workflow.

## Current stage

**Milestone UE-K: character movement and vehicle handling polish.** The placeholder player now has simple opposing arm/leg swing driven by movement speed, smoother acceleration/braking response and more responsive third-person camera lag. Vehicle steering is smoothed, front wheels turn with steering input, wheels rotate with speed, and Left Shift applies a service-brake input.

The character and vehicles remain procedural primitive prototypes, not final skeletal meshes or full physics-based systems. The limb movement is a code-driven placeholder walk cycle. Vehicle handling remains arcade-style kinematic movement, not Chaos Vehicle physics. The earlier building façades, coastal lighting, trees, tea-shop interior, traffic and missions remain in the project.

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
- Left Shift: brake while driving
- F5: save player cash and mission progress to this PC
- F9: load saved player progress
- Follow the coloured markers for the harbour and market supply missions

## Automation

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static project checks on every push to this branch, including player walk-cycle and limb declarations, camera settings, vehicle brake/steering inputs, building façade details, outdoor lighting actors, traffic headway, pedestrian crossing behaviour, save/load and mission progression. An actual Unreal Editor/Windows build requires a Windows self-hosted GitHub Actions runner with Unreal Engine 5.9 installed and `UE_ROOT` configured. The workflow includes an opt-in manual build job for that runner; GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
