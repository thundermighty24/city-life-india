# City Life India — Unreal Engine 5 (parallel project)

This is a separate Unreal Engine 5 native Windows project. The existing Godot project under `pc-game/` remains preserved and continues on its own branch/workflow.

## Current stage

**Milestone UE-F: persistent progression and a two-mission starter chain.** Cash, the two starter-mission completion flags and current objective are stored in a local Unreal SaveGame slot. The player can save manually with F5 and load with F9. Loading increments a progress revision so active mission markers and objectives are restored to the same saved stage. Completing the harbour delivery gives Rs. 500 once and unlocks a second supply delivery from the fish market to the tea shop; completing that gives Rs. 750 once. The HUD displays the live objective and cash total. The mission director restores the correct objective markers from saved mission progress.

This is local single-player save data for the current PC profile, not cloud sync or cross-device accounts. The town, pedestrians, traffic and vehicle remain lightweight procedural greybox prototypes.

## Open with Unreal Engine

1. Install the matching Unreal Engine 5.9 release through the Epic Games Launcher.
2. Open `UE5/CityLifeIndia.uproject`.
3. Allow Unreal to generate project files and compile the C++ module.
4. Use Play (PIE) to test the town, driving, pedestrians, traffic and two starter missions.

## Starter controls

- W/A/S/D: move on foot
- Mouse: camera look
- Space: jump
- E: enter the nearby player car / exit the car
- W/S: accelerate / reverse while driving
- A/D: steer while driving
- F5: save player cash and mission progress to this PC
- F9: load the saved player progress
- Follow the yellow/orange markers for the harbour and market supply missions

## Automation

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static project checks on every push to this branch, including save/load, manual controls, mission progression, player state and world-spawn source checks. An actual Unreal Editor/Windows build requires a Windows self-hosted GitHub Actions runner with Unreal Engine 5.9 installed and `UE_ROOT` configured. The workflow includes an opt-in manual build job for that runner; GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
