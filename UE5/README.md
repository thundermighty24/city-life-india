# City Life India — Unreal Engine 5 (parallel project)

This is a separate Unreal Engine 5 native Windows project. The existing Godot project under `pc-game/` remains preserved and continues on its own branch/workflow.

## Current stage

**Milestone UE-E: first gameplay HUD, cash reward and road-crossing pass.** The player HUD shows the current mission objective and cash balance. The harbour parcel delivery mission now updates the objective at each stage and adds Rs. 500 to the player's session cash balance once when completed. Zebra crossing stripes have been added to the four approaches of the central junction.

The town also contains looping placeholder pedestrians, simple waypoint traffic cars, an original player car and the earlier coastal-town greybox. These systems are scripted prototypes, not finished art, full navigation AI, realistic traffic simulation or production vehicle physics. Cash currently lasts for the current game session; save/load persistence has not been implemented yet.

## Open with Unreal Engine

1. Install the matching Unreal Engine 5.9 release through the Epic Games Launcher.
2. Open `UE5/CityLifeIndia.uproject`.
3. Allow Unreal to generate project files and compile the C++ module.
4. Use Play (PIE) to test the town, driving, pedestrians, traffic and harbour objective.

## Starter controls

- W/A/S/D: move on foot
- Mouse: camera look
- Space: jump
- E: enter the nearby player car / exit the car
- W/S: accelerate / reverse while driving
- A/D: steer while driving
- Reach the yellow bus-stop marker to start the delivery mission
- Reach the cyan Old Pier marker to complete it and receive Rs. 500

## Automation

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static project checks on every push to this branch, including player, vehicle, pedestrian, traffic, HUD, cash and mission source checks. An actual Unreal Editor/Windows build requires a Windows self-hosted GitHub Actions runner with Unreal Engine 5.9 installed and `UE_ROOT` configured. The workflow includes an opt-in manual build job for that runner; GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
