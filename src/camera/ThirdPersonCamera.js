// Reusable third-person follow camera for City Life: India.
// Owns its scratch vectors so the render loop does not allocate per frame.
export class ThirdPersonCamera {
  constructor(THREE, camera) {
    this.camera=camera;
    this.target=new THREE.Vector3();
    this.offset=new THREE.Vector3();
    this.desired=new THREE.Vector3();
  }
  update({target, vehicle, yaw, pitch, distance, dragging, delta, snapPending}) {
    const focusHeight=vehicle?1.55:1.65;
    this.target.set(target.x,focusHeight,target.z);
    const followYaw=vehicle?vehicle.rotation.y+Math.PI:yaw;
    const followDistance=vehicle?9.5:Math.max(distance,8.5);
    const followPitch=vehicle?.25:Math.max(pitch,.24);
    this.offset.set(
      Math.sin(followYaw)*Math.cos(followPitch)*followDistance,
      Math.sin(followPitch)*followDistance+(1.8-focusHeight),
      Math.cos(followYaw)*Math.cos(followPitch)*followDistance
    );
    this.desired.copy(this.target).add(this.offset);
    if(!Number.isFinite(this.camera.position.x)||!Number.isFinite(this.camera.position.y)||!Number.isFinite(this.camera.position.z)||this.camera.position.distanceTo(this.target)>90)snapPending=true;
    if(snapPending){
      this.camera.position.copy(this.desired);
      snapPending=false;
    }else{
      const response=dragging?15:(vehicle?8:6.5);
      const alpha=1-Math.exp(-response*delta);
      this.camera.position.lerp(this.desired,alpha);
    }
    this.camera.lookAt(this.target);
    return snapPending;
  }
}
