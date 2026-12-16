# City Life India — Native Windows PC Game

City Life India is an original single-player 3D open-world story game set in a fictional Indian coastal metropolis. The official product is the **native Windows PC edition**, built with **Godot 4.4.1**.

The active game project is in `pc-game/`. This repository is not a browser game or a web deployment.

## Open and run the game

1. Install Godot 4.4.1 (standard editor build) on Windows.
2. Open `pc-game/project.godot` in Godot.
3. Allow the editor to import project resources.
4. Press **F6** to run the current scene or **F5** to run the project main scene.

A Windows Desktop export preset is configured in `pc-game/export_presets.cfg`. The automated workflow exports `pc-game/build/CityLifeIndia.exe` and uploads it as a build artifact.

## Current PC game foundation

The Godot project currently includes:
- Third-person on-foot movement, mouse look, sprinting and jumping.
- A drivable Marina sedan with enter/exit, chase camera, acceleration, reverse, steering, braking and handbrake.
- A procedural Marina Quarter environment, waterfront pier, buildings, cargo props and palms.
- Ambient pedestrians and traffic prototypes.
- Story progression including **The Missing Entry** and **The Paper Trail**.
- A repeatable courier side job with local career progress and rupee rewards.
- Route 01 bus stops, arrival boards, passenger boarding and disembarking prototypes.
- HUD, dialogue, objective guidance, pause menu, local save/resume and persistent settings.
- Additional city systems and locations under active development.

These are implemented systems at varying levels of completeness, not a claim that the full open-world game is finished. The project remains an evolving playable foundation.

## Controls

- **WASD** — move on foot / drive
- **Mouse** — look around
- **Shift** — sprint on foot / handbrake while driving
- **Space** — jump on foot / brake while driving
- **E** — interact, enter or exit vehicles, and use supported bus interactions
- **Escape** — pause menu

## Validation and Windows packaging

The GitHub Actions workflow `.github/workflows/pc-game-validation.yml` uses Godot 4.4.1 to:
1. Import and parse the project headlessly.
2. Launch the main scene headlessly.
3. Export the Windows Desktop build.
4. Upload the Windows build artifact.

A successful automated build confirms project import, headless startup and export. It does not replace hands-on gameplay testing on a Windows PC.

## Project structure

- `pc-game/` — official Godot Windows PC game project.
- `docs/` — design and development documentation.
- `.github/workflows/pc-game-validation.yml` — Godot validation and Windows packaging.

Legacy browser-prototype files and history remain in the repository for preservation during migration; they are not the active product or release target.

## Originality

City Life India uses original characters, writing, locations, map layouts, assets and music. No proprietary GTA code, maps, characters, missions, music or assets are used.
