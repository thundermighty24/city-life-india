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

## Windows playable build

A reproducible Windows package command is provided at `UE5/Build/PackageWindows.ps1`. It uses Unreal Automation Tool (`RunUAT BuildCookRun`) to compile, cook, stage, and package the Win64 Development game. The output contains `CityLifeIndia.exe` and its required game files.

### Connect a Windows PC as the build runner

The package job needs a Windows PC with Unreal Engine 5.9 installed. The helper `UE5/Build/Start-CityLifeRunner.ps1` checks the engine version, downloads the latest Windows x64 GitHub Actions runner, registers it with the repository, and starts it. It does not write the registration token to the repository or a file.

1. Open the repository's **Settings → Actions → Runners → New self-hosted runner** page and generate a temporary registration token.
2. Download `Start-CityLifeRunner.ps1` from this repository.
3. Open PowerShell on that Windows PC and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\Start-CityLifeRunner.ps1 -UnrealRoot "C:\Program Files\Epic Games\UE_5.9"
```

4. Paste the temporary token when prompted and keep the PowerShell window open while the package job runs. The runner uses the label `unreal-engine` and receives `UE_ROOT` for the packaging workflow.

If the runner has already been configured, run the same script again; it reuses the existing registration and starts the runner.

### Build locally instead

From the repository root, run:

```powershell
$env:UE_ROOT = "C:\Program Files\Epic Games\UE_5.9"
.\UE5\Build\PackageWindows.ps1 -UnrealRoot $env:UE_ROOT
```

The default output directory is `Builds/CityLifeIndia-Win64`.

## Automation

The GitHub Actions workflow `.github/workflows/ue5-project-validation.yml` runs static checks on every push and automatically attempts Windows packaging after validation. It also supports manual **Run workflow** on `ue5-parallel-development`. The packaging job requires a registered Windows self-hosted runner labelled `Windows`, `X64`, and `unreal-engine`, with Unreal Engine 5.9 installed. When the runner is online, it compiles, cooks, packages the game, verifies `CityLifeIndia.exe`, and uploads a 14-day downloadable artifact. GitHub-hosted runners do not include Unreal Engine.

## Development guardrails

- Do not delete or overwrite `pc-game/`.
- Do not merge the Godot PR or change the default branch as part of this parallel experiment.
- Rebuild gameplay systems in UE5; do not assume GDScript, Godot scenes, or physics migrate automatically.
- Reuse only original assets and assets whose licences permit reuse.
- Promote UE5 as the permanent direction only after a playable vertical slice and performance review.
