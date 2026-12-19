# City Life India — UE5 parallel roadmap

## Milestone UE-A — reliable project foundation
- [x] Separate UE5 project descriptor and C++ module
- [x] Third-person character, spring-arm camera and basic movement bindings
- [x] Static GitHub Actions project validation
- [ ] Compile with Unreal Engine 5.9 on a Windows UE-enabled runner
- [ ] Launch a native Windows development build and verify input/camera

## Milestone UE-B — playable vertical slice
- Greybox one compact Kerala-inspired coastal neighbourhood
- Add player collision, camera obstruction checks and a stable save/checkpoint
- Add one drivable vehicle with enter/exit flow
- Add one short original mission with objective and completion state
- Add basic pedestrian and traffic prototypes

## Milestone UE-C — visual and world foundation
- Establish original art direction, materials, lighting and scalable quality presets
- Build modular streets, market frontage, harbour and residential blocks
- Profile streaming, memory, frame time and draw calls before expanding the map

## Milestone UE-D — living city and progression
- Day/night and weather state
- Traffic/pedestrian schedules and safe spawn/despawn
- Mission chain, money, properties, shops and save/load

## Decision gate
Keep Godot available as the comparison build. Choose a permanent engine only after UE5 compiles, launches on the target PC, and demonstrates a stable vertical slice at an agreed performance target.
