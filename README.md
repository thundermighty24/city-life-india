# City Life India — 3D Street Hustle

A browser-based 3D open-world city game hosted on GitHub Pages.

## Play
https://thundermighty24.github.io/city-life-india/

## Install
- **Android (Chrome):** open the live URL, wait for the game to load once, then use Chrome's menu → **Install app** / **Add to Home screen**. If the in-game Install button appears, it can also start the browser install prompt.
- **Windows (Chrome or Edge):** open the live URL and use the install icon in the address bar, or browser menu → **Install City Life India**.
- The game must be served over HTTPS. GitHub Pages provides HTTPS.

## Offline behaviour
The service worker caches the app shell and successful JavaScript module downloads. Open the game once while online before trying offline. Some optional 3D vehicle models are hosted externally; the game has procedural vehicle fallbacks if those models cannot load.

## Controls
- WASD / arrow keys: move or drive
- Shift: sprint
- E: enter / exit vehicle
- Space: interact / mission
- B: city services
- P: pause
- Mouse drag: orbit camera; mouse wheel: zoom
- Touch controls appear on supported mobile devices

## Deployment
Every push to `main` triggers the existing GitHub Pages workflow. No separate hosting provider is required.
