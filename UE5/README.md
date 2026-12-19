# City Life India — Unreal Engine 5 (parallel project)

This is a separate Unreal Engine 5 native Windows project. The existing Godot project under `pc-game/` remains preserved and continues on its own branch/workflow.

## Current stage

**Milestone UE-C: first drivable vehicle prototype.** The runtime coastal-town blockout now spawns a simple original red car. The player can approach it, press E to enter, drive with W/S and A/D, and press E again to exit. The vehicle uses lightweight arcade-style kinematic movement, collision sweeps, and a follow camera. It is a gameplay prototype, not final vehicle physics, a licensed vehicle model, or polished art.

## Open with Unreal Engine

1. Install the matching Unreal Engine 5.9 release through the Epic Games Launcher.
2. Open `UE5/CityLifeIndia.uproject`.
3. Allow Unreal to generate project files and compile the C++ module.
4. Use Play (PIE) to test the generated town and vehicle.

## Starter controls

- W/A/S/D: move on foot
- Mouse: camera look
- Space: jump
- E: enter the nearby car / exit the car
- W/S: accelerate / reverse while driving
- A/D: steer while driving
- Mouse: look around while driving

## Automation

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static project checks on every push to this branch, including vehicle source and input checks. An actual Unreal Editor/Windows build requires a Windows self-hosted GitHub Actions runner with Unreal Engine 5.9 installed and `UE_ROOT` configured. The workflow includes an opt-in manual build job for that runner; GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
