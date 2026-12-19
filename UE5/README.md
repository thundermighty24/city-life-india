# City Life India — Unreal Engine 5 (parallel project)

This is a separate Unreal Engine 5 native Windows project. The existing Godot project under `pc-game/` remains preserved and continues on its own branch/workflow.

## Current stage

**Milestone UE-M: basic economy and player status.** Player health starts at 100 and is displayed beside cash and the mission objective. Health is included in the local save slot. The tea shop sells a health-restoring snack for Rs. 25 (+25 health); the fish market sells a meal for Rs. 60 (+50 health). Purchases require sufficient cash, do not work at full health, deduct money once, restore health up to the maximum and save the updated profile. A basic damage API is available for future combat and hazard work.

This is a small prototype consumable system, not yet a full inventory or animated eating system. No combat or hazard currently calls the damage API. Earlier explicit mission interactions and town NPC/notice responses remain in the project.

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
- E on foot: interact with nearby mission markers, shops, residents or notice boards
- E near the player car: enter / exit the car
- W/S: accelerate / reverse while driving
- A/D: steer while driving
- Left Shift: brake while driving
- F5: save player cash, health and mission progress to this PC
- F9: load saved player progress
- E at the tea shop: buy a health-restoring snack (Rs. 25)
- E at the fish market: buy a health-restoring meal (Rs. 60)
- Follow the coloured markers for the harbour and market supply missions

## Automation

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static project checks on every push to this branch, including player health persistence, cash-based shop purchases, affordability/full-health checks, health HUD display, explicit mission E interactions, shop/NPC routing, character movement, vehicle brake/steering, building details, outdoor lighting, traffic, crossings, save/load and mission progression. An actual Unreal Editor/Windows build requires a Windows self-hosted GitHub Actions runner with Unreal Engine 5.9 installed and `UE_ROOT` configured. The workflow includes an opt-in manual build job for that runner; GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
