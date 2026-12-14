// Player-controlled vehicle movement, separated from world/AI orchestration.
// The caller owns input sampling and collision policy; this controller preserves the original handling values.
export class VehicleDriveController {
  update(vehicle, forwardInput, steeringInput, delta, boostActive, isBlocked) {
    const steering=-steeringInput;
    const maxForwardSpeed=boostActive?20:16;
    const acceleration=18*(boostActive?1.35:1);
    vehicle.userData.speed=Math.max(-7,Math.min(maxForwardSpeed,vehicle.userData.speed+forwardInput*acceleration*delta));
    vehicle.userData.speed*=Math.pow(.35,delta);
    vehicle.rotation.y+=steering*delta*1.5*Math.sign(vehicle.userData.speed||1);
    const nextX=vehicle.position.x+Math.sin(vehicle.rotation.y)*vehicle.userData.speed*delta;
    const nextZ=vehicle.position.z+Math.cos(vehicle.rotation.y)*vehicle.userData.speed*delta;
    if(!isBlocked(nextX,nextZ,vehicle)){
      vehicle.position.x=nextX;
      vehicle.position.z=nextZ;
    }else vehicle.userData.speed=0;
  }
}
