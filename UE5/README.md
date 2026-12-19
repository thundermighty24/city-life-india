# City Life India — Unreal Engine 5 (parallel project)

This is a separate Unreal Engine 5 native Windows project. The existing Godot project under `pc-game/` remains preserved and continues on its own branch/workflow.

## Current stage

**Milestone UE-N: survival foundations.** The player can sprint on foot by holding Left Shift. Sprinting drains a 100-point stamina pool; stamina recovers while walking, idle or not sprinting. The HUD shows stamina while the player character is possessed. Left Shift remains the vehicle brake while driving.

A warning-marked harbour-edge hazard volume now applies 8 health damage immediately on entry and every 1.5 seconds while a controlled pawn remains inside. Leaving the volume stops the damage timer. Health remains persisted by the existing local save system; the damage loop is a simple prototype, not a complete death/respawn system.

The previous cash-based tea-shop and fish-market health items, health HUD, explicit mission interactions, two starter missions, pedestrian crossings, Indian traffic silhouettes, drivable car and coastal town details remain in the project.

## Open with Unreal Engine

1. Install the matching Unreal Engine 5.9 release through the Epic Games Launcher.
2. Open `UE5/CityLifeIndia.uproject`.
3. Allow Unreal to generate project files and compile the C++ module.
4. Use Play (PIE) to inspect the coastal town, try sprinting and carefully test the marked harbour hazard.

## Starter controls

- W/A/S/D: move on foot
- Left Shift: sprint on foot (uses stamina)
- Mouse: camera look
- Space: jump
- E on foot: interact with nearby mission markers, shops, residents or notice boards
- E near the player car: enter / exit the car
- W/S: accelerate / reverse while driving
- A/D: steer while driving
- Left Shift: brake while driving
- F5: save player cash, health and mission progress to this PC
- F9: load saved player progress
- E at the tea shop: buy a health-restoring snack (Rs. 25)
- E at the fish market: buy a health-restoring meal (Rs. 60)
- Follow the coloured markers for the harbour parcel and fish-market supply missions
- After Mission 2, visit the Courier Depot to start Mission 3: deliver emergency supplies to the Coastal Clinic within 75 seconds (retry is available after a timeout)
- Entering the marked restricted harbour edge raises a temporary wanted level; wanted level cools down over time

## Mission expansion status

The third timed courier challenge is saved as completed and rewards Rs. 1,200. A basic wanted-level foundation (0–5, HUD display and timed heat decay) is triggered by entering the restricted harbour edge. This is not yet full police dispatch, pursuit, arrest or wanted-search AI; those remain future gameplay work. The timed mission countdown appears in the current-objective HUD text.

## Automation

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static project checks on every push to this branch, including sprint stamina/recovery, stamina HUD, harbour hazard overlap/damage loop, health persistence, shop purchases, mission interactions, character movement, vehicle handling, building details, lighting, traffic and pedestrian crossings. An actual Unreal Editor/Windows build requires a Windows self-hosted GitHub Actions runner with Unreal Engine 5.9 installed and `UE_ROOT` configured. The workflow includes an opt-in manual build job for that runner; GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
