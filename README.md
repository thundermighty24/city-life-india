# City Life India — Open World Rebuild

A clean, original single-player 3D open-world prototype set in an Indian coastal city.

## Current playable prototype

- Third-person on-foot movement, camera orbit, jumping and landing
- Sprint stamina with drain and recovery, plus a responsive stamina HUD
- Procedural coastal-city blockout with roads, buildings, sidewalks, market stalls, palms and a waterfront promenade
- Original auto-rickshaw, car and motorcycle prototypes
- Enter/exit vehicle interaction, vehicle-specific acceleration, coasting, braking, reverse and steering
- Ambient traffic moving along the coastal avenue, with basic same-lane spacing and yielding when the player's vehicle is ahead
- Twelve animated pedestrians and a simple neighbour-greeting activity
- A market chai kiosk with a ₹30 purchase and a small player inventory counter
- A starter delivery activity: greet three neighbours to unlock it, collect a parcel, deliver it to the waterfront and earn ₹500
- HUD for wallet, stamina, location, objective, clock and nearby interactions
- Basic building and world-boundary collision blocking

This remains an early prototype/blockout. Pedestrians are visual crowd actors rather than full navigation AI; traffic behaviour is intentionally basic; missions, persistence and the wider city are not complete.

## Run locally

Serve the repository root with a static web server. Three.js 0.160.0 is loaded from jsDelivr.

## Controls

- WASD / arrows: move or drive
- Shift: sprint on foot
- Space: jump on foot; brake while driving
- E: interact, or enter / exit a nearby vehicle
- Mouse drag: orbit camera
- Mouse wheel: zoom

## Browser validation

The GitHub Actions workflow `.github/workflows/rebuild-browser-tests.yml` launches Chromium and checks the game canvas, jumping/landing, stamina drain/recovery, world collision, pedestrian and traffic setup, market and delivery UI state, ambient traffic movement, and vehicle entry/driving/braking/exit.

## Roadmap

1. Improve traffic yielding and test more close-range road situations.
2. Expand pedestrian behaviour and add more city interactions.
3. Build additional missions, jobs, shops and Indian city districts.
4. Add reliable save/load; evaluate Supabase cloud saves after the gameplay loop stabilizes.
5. Optimize and test for mobile after desktop Chrome is stable.
6. Prepare a separate verified browser preview before considering any production release.

All code, map layout, characters and assets are original. Broad open-world design inspiration only; no proprietary GTA content is used.

The rebuild is developed on `india-open-world-rebuild`. Keep `main` unchanged until the prototype has been reviewed, tested and explicitly approved for release.


### Pedestrian personal-space steering (PC branch)

- Walking crowd actors apply gentle local separation when another pedestrian comes within roughly 1.15 metres.
- Steering is blended with the current route heading, so walkers continue toward their assigned destinations rather than abandoning their routes.
- Bus passengers are excluded from the separation calculation; the existing bus, crossing, browsing and greeting behaviours remain separate.
- This is lightweight local steering, not full navigation-mesh pathfinding or guaranteed collision avoidance.


### Traffic-aware pedestrian crossing awareness (PC branch)

- Pedestrians waiting at marked crossing waypoints now glance toward the nearest moving traffic vehicle within the local awareness radius.
- The glance is limited to the head visual and does not change crossing clearance, vehicle yielding, route selection or movement timing.
- Once the crossing is clear, the existing walking behaviour resumes. This is a visual awareness cue, not a substitute for the existing traffic safety checks.

### Bus-stop approach awareness (PC branch)

- Waiting Route 01 commuters now glance toward their named bus when it comes within the stop's existing notice radius, even before it reaches the boarding point.
- The cue is head-only; commuters keep their queue position and existing arrival, boarding, seat reservation and fare behaviour unchanged.
- When the bus is outside the notice radius, commuters return to their relaxed idle look.

- On first detecting an approaching bus, each waiting commuter gives a brief one-time hand signal; the signal resets after the bus leaves the notice area.
- Seated Route 01 passengers make subtle idle movements and occasionally glance toward the side windows while the bus is in motion; this is visual-only and does not affect passenger logic.
- Seated Route 01 passengers give a brief, gentle body lean as the bus brakes into a stop and pulls away again; this is a visual cue only and does not alter bus handling or passenger logic.
- Commuters waiting at Route 01 stops make occasional, very small weight shifts while they wait; the idle motion stays visual-only and does not change their queue positions or bus interactions.
- Waiting Route 01 commuters occasionally shift their gaze around the stop between bus-arrival cues; this is visual-only and does not affect queueing, boarding or route timing.
- Waiting Route 01 commuters occasionally make a brief phone-check gesture while the bus is away; the gesture is visual-only and does not change queue positions, boarding or route timing. A small phone prop appears in the commuter's hand only during the gesture.
