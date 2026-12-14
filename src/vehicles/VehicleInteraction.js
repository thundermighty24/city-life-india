// Small, deterministic helpers for entering and exiting vehicles.
// Keep game state, UI feedback and camera hand-off in the game bootstrap.
export function findNearestEnterableVehicle(cars, position, maxDistance=7) {
  return cars
    .filter(car=>!car.police&&!car.mesh.userData.occupied&&car.mesh.position.distanceTo(position)<maxDistance)
    .sort((a,b)=>a.mesh.position.distanceTo(position)-b.mesh.position.distanceTo(position))[0]||null;
}

export function findVehicleExitPosition(vehicle, isBlocked) {
  const angle=vehicle.rotation.y;
  const candidates=[
    [Math.cos(angle),-Math.sin(angle)],
    [-Math.cos(angle),Math.sin(angle)],
    [Math.sin(angle),Math.cos(angle)],
    [-Math.sin(angle),-Math.cos(angle)]
  ];
  for(const [dx,dz] of candidates){
    const x=vehicle.position.x+dx*4;
    const z=vehicle.position.z+dz*4;
    if(!isBlocked(x,z,1.1))return {x,z};
  }
  return null;
}
