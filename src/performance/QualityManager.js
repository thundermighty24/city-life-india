// Adaptive renderer quality controller for City Life: India 2.0.
// Keeps frame-time sampling and graphics-tier policy outside the game loop.
export class QualityManager {
  constructor({renderer, sun, coarseInput}) {
    this.renderer=renderer;
    this.sun=sun;
    this.coarseInput=coarseInput;
    this.tier=0;
    this.dragging=false;
    this.sampleTime=0;
    this.frameAverage=1/60;
    this.slowSamples=0;
    this.fastSamples=0;
    this.shadowFrame=0;
    this.apply();
  }
  scale(){return [1,.86,.72][this.tier]}
  pixelRatio(){return Math.min(devicePixelRatio,this.coarseInput?.8:.9)*this.scale()}
  dragPixelRatio(){return Math.min(devicePixelRatio,this.coarseInput?.62:.7)*this.scale()}
  setDragging(active){
    if(this.dragging===active)return;
    this.dragging=active;
    this.renderer.setPixelRatio(active?this.dragPixelRatio():this.pixelRatio());
    if(!active)this.renderer.shadowMap.needsUpdate=true;
  }
  apply(){
    this.renderer.setPixelRatio(this.dragging?this.dragPixelRatio():this.pixelRatio());
    const size=[1024,768,512][this.tier];
    if(this.sun.shadow.map){this.sun.shadow.map.dispose();this.sun.shadow.map=null}
    this.sun.shadow.mapSize.set(size,size);
    this.renderer.shadowMap.needsUpdate=true;
  }
  update(rawDelta){
    if(rawDelta<.1){this.frameAverage=this.frameAverage*.92+rawDelta*.08;this.sampleTime+=rawDelta}
    if(this.sampleTime>=2.5){
      if(this.frameAverage>1/44){this.slowSamples++;this.fastSamples=0;if(this.slowSamples>=1&&this.tier<2){this.tier++;this.slowSamples=0;this.apply()}}
      else if(this.frameAverage<1/58){this.fastSamples++;this.slowSamples=0;if(this.fastSamples>=4&&this.tier>0){this.tier--;this.fastSamples=0;this.apply()}}
      else{this.slowSamples=0;this.fastSamples=0}
      this.sampleTime=0;
    }
    const shadowInterval=[6,9,12][this.tier];
    if(!this.dragging&&++this.shadowFrame%shadowInterval===0)this.renderer.shadowMap.needsUpdate=true;
  }
  get currentTier(){return this.tier}
}
