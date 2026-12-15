import * as THREE from 'https://cdn.jsdelivr.net/npm/three@0.160.0/build/three.module.js';
const root=document.querySelector('#game'),scene=new THREE.Scene();scene.background=new THREE.Color(0x9bc9d2);scene.fog=new THREE.Fog(0x9bc9d2,95,300);
const camera=new THREE.PerspectiveCamera(65,innerWidth/innerHeight,.1,700),renderer=new THREE.WebGLRenderer({antialias:false,powerPreference:'high-performance'});renderer.setPixelRatio(Math.min(devicePixelRatio,1.25));renderer.setSize(innerWidth,innerHeight);renderer.shadowMap.enabled=false;renderer.outputColorSpace=THREE.SRGBColorSpace;root.appendChild(renderer.domElement);
scene.add(new THREE.HemisphereLight(0xdff6ff,0x68705a,2));const sun=new THREE.DirectionalLight(0xffe2ad,2.25);sun.position.set(-65,100,45);sun.castShadow=false;scene.add(sun);const hemi=scene.children.find(o=>o.isHemisphereLight);
const mat=(c,r=.88)=>new THREE.MeshStandardMaterial({color:c,roughness:r});function box(w,h,d,m,x,y,z,shadow=true){const o=new THREE.Mesh(new THREE.BoxGeometry(w,h,d),m);o.position.set(x,y,z);o.castShadow=shadow;o.receiveShadow=true;scene.add(o);return o}function ground(w,d,m,x,z){box(w,.3,d,m,x,-.18,z,false)}
ground(420,420,mat(0x77a96c),0,0);const road=mat(0x42494c),side=mat(0xc7bda6),line=mat(0xf2bd43),glass=new THREE.MeshStandardMaterial({color:0x8dc2ce,roughness:.25});
function strip(w,d,x,z){box(w,.14,d,road,x,.015,z,false);if(w>d){for(let p=x-w/2+5;p<x+w/2-2;p+=10)box(4,.035,.18,line,p,.105,z,false)}else for(let p=z-d/2+5;p<z+d/2-2;p+=10)box(.18,.035,4,line,x,.105,p,false)}
strip(420,18,0,0);strip(18,420,0,0);strip(220,14,0,72);strip(14,220,72,0);
// Crisp road-edge paint and pedestrian crossings make the boulevard easier to read.
const edgePaint=mat(0xe9e3d2),crossPaint=mat(0xf4edda);
for(const z of [-8.15,8.15])box(420,.035,.16,edgePaint,0,.105,z,false);
for(const x of [-8.15,8.15])box(.16,.035,420,edgePaint,x,.105,0,false);
function crosswalkX(x,z){for(let i=0;i<9;i++)box(.72,.035,5.2,crossPaint,x-3.2+i*.8,.105,z,false)}
crosswalkX(0,12.2);crosswalkX(0,-12.2);box(420,.18,3,side,0,-.06,10.5,false);box(420,.18,3,side,0,-.06,-10.5,false);box(3,.18,420,side,10.5,-.06,0,false);box(3,.18,420,side,-10.5,-.06,0,false);
const treeObstacles=[];function tree(x,z){const t=new THREE.Mesh(new THREE.CylinderGeometry(.25,.38,3,7),mat(0x795239));t.position.set(x,1.5,z);scene.add(t);const c=new THREE.Mesh(new THREE.SphereGeometry(1.7,9,7),mat(0x397d49));c.position.set(x,4,z);c.scale.y=1.15;scene.add(c);treeObstacles.push({x,z,r:1.15})}for(let i=-190;i<=190;i+=19){tree(i,17);tree(i,-17);tree(17,i);tree(-17,i)}
const buildingObstacles=[];const colors=[0xe2b98e,0xd6d1bd,0xc98768,0x9bb7ae,0xd9c38f,0xb9c5ca];let n=0;for(let x=-155;x<=155;x+=38)for(let z=-155;z<=155;z+=38){if(Math.abs(x)<29||Math.abs(z)<29||Math.abs(x-72)<20||Math.abs(z-72)<20)continue;let h=14+(n%5)*5;box(22,h,22,mat(colors[n++%colors.length]),x,h/2,z);buildingObstacles.push({x,z,halfW:11.8,halfD:11.8,h});box(23,.5,23,mat(0x6e5a49),x,h+.25,z);for(let y=3;y<h-1;y+=3.4)for(let xx=-9;xx<10;xx+=3)box(1.15,1.35,.09,glass,x+xx,y,z+11.05,false)}

// Residential streetscape details: balconies, entrance doors, shade awnings and rooftop water tanks.
const residentialDetails=[];
const balconyMat=mat(0xddd5c5),railMat=mat(0x48545a),doorMat=mat(0x684735),awningMats=[mat(0xb95a42),mat(0x397b78),mat(0xd2a94e)];
for(let i=0;i<buildingObstacles.length;i++){
 const b=buildingObstacles[i],front=b.z+b.halfD;
 // A clearly visible entrance and small canopy on every residential block.
 box(2.5,2.5,.18,doorMat,b.x+b.halfW*.48,1.35,front+.12,false);
 box(3.6,.18,1.1,awningMats[i%awningMats.length],b.x+b.halfW*.48,2.72,front+.58,false);
 box(3.8,.1,.12,balconyMat,b.x+b.halfW*.48,2.86,front+.58,false);
 let balconies=0;
 if(i%2===0){
  for(let y=5.2;y<b.h-1;y+=5.2){
   const bx=b.x-b.halfW*.42,bz=front+.72;
   box(5.2,.18,1.35,balconyMat,bx,y,bz,false);
   box(5.2,.1,.1,railMat,bx,y+.68,bz+.62,false);
   for(let k=-2;k<=2;k++)box(.09,.72,.09,railMat,bx+k*1.05,y+.32,bz+.62,false);
   for(const sideX of [-2.55,2.55])box(.1,.72,1.25,railMat,bx+sideX,y+.32,bz,false);
   balconies++;
  }
 }
 let waterTank=false;
 if(i%4===0){
  const tankX=b.x-b.halfW*.48,tankZ=b.z;
  box(2.5,.22,2.5,railMat,tankX,b.h+.55,tankZ,false);
  const tank=new THREE.Mesh(new THREE.CylinderGeometry(1.05,1.05,2.1,12),mat(0x477d91));
  tank.position.set(tankX,b.h+1.7,tankZ);scene.add(tank);
  const lid=new THREE.Mesh(new THREE.CylinderGeometry(1.08,1.08,.12,12),mat(0xd1d8d4));
  lid.position.set(tankX,b.h+2.82,tankZ);scene.add(lid);waterTank=true;
 }
 residentialDetails.push({balconies,waterTank,entrance:true});
}
ground(420,52,mat(0x3e9db0),0,-205);ground(420,8,mat(0xe5d3ad),0,-176);for(let x=-190;x<200;x+=12)box(1.2,.8,.25,mat(0xf5e4c4),x,.4,-181,false);

// Coastal coconut palms: a distinctive Kerala-style waterfront silhouette.
const coastalPalms=[];
function coconutPalm(x,z){
 const palm=new THREE.Group(),bark=mat(0x76513a),leafMats=[mat(0x286b3b),mat(0x347d43),mat(0x438b4a)];
 const trunk=new THREE.Mesh(new THREE.CylinderGeometry(.2,.34,7.2,7),bark);
 trunk.position.set(0,3.6,0);trunk.rotation.z=(x%2?-.07:.07);palm.add(trunk);
 const crownY=7.05;
 for(let i=0;i<9;i++){
  const a=i*Math.PI*2/9,reach=3.1+(i%3)*.25;
  const dir=new THREE.Vector3(Math.cos(a),-.42+(i%3)*.035,Math.sin(a)).normalize();
  const length=reach;
  const frond=new THREE.Mesh(new THREE.CylinderGeometry(.025,.105,length,5),leafMats[i%leafMats.length]);
  frond.position.set(dir.x*length*.48,crownY+dir.y*length*.48,dir.z*length*.48);
  frond.quaternion.setFromUnitVectors(new THREE.Vector3(0,1,0),dir);
  palm.add(frond);
  for(let j=1;j<=5;j++){
   const t=j/6,center=new THREE.Vector3(dir.x*length*t,crownY+dir.y*length*t,dir.z*length*t);
   for(const sideSign of [-1,1]){
    const leaflet=new THREE.Mesh(new THREE.ConeGeometry(.105,.72,4),leafMats[(i+j)%leafMats.length]);
    const lateral=new THREE.Vector3(-dir.z,0,dir.x).normalize().multiplyScalar(sideSign*.34);
    leaflet.position.copy(center).add(lateral).add(new THREE.Vector3(0,-.12,0));
    leaflet.rotation.z=sideSign*.55;leaflet.rotation.x=a*.18;
    palm.add(leaflet);
   }
  }
 }
 const coconuts=mat(0x5d7540);
 for(let i=0;i<3;i++){const a=i*Math.PI*2/3;const fruit=new THREE.Mesh(new THREE.SphereGeometry(.22,7,6),coconuts);fruit.position.set(Math.cos(a)*.3,crownY-.35,Math.sin(a)*.3);palm.add(fruit)}
 palm.position.set(x,0,z);scene.add(palm);coastalPalms.push(palm);
}
for(let x=-168;x<=168;x+=42)coconutPalm(x,-169);

// Individual market shopfronts add readable local businesses to the existing bazaar row.
const marketShopNames=['KIRANA & DAILY NEEDS','TEA & TIFFIN','FRESH COCONUT','FISH MARKET','BAKERY','MEDICAL STORE','MOBILE REPAIR'];
const marketShopColors=[0x176b65,0x9a4b2d,0x28764c,0x315b79,0x8b5a25,0x376b83,0x66508a];
const marketShopfronts=[];
function makeShopSign(label,color,x){
 const canvas=document.createElement('canvas');canvas.width=512;canvas.height=96;
 const ctx=canvas.getContext('2d');ctx.fillStyle='#'+color.toString(16).padStart(6,'0');ctx.fillRect(0,0,512,96);
 ctx.fillStyle='#fff4d8';ctx.font='bold  thirtypx sans-serif';ctx.font='bold 30px sans-serif';ctx.textAlign='center';ctx.textBaseline='middle';ctx.fillText(label,256,48,480);
 const texture=new THREE.CanvasTexture(canvas);texture.colorSpace=THREE.SRGBColorSpace;
 const board=new THREE.Mesh(new THREE.PlaneGeometry(7.6,.9),new THREE.MeshBasicMaterial({map:texture}));
 board.position.set(x,2.62,28.36);scene.add(board);return board;
}
for(let i=0;i<7;i++){
 const x=-58+i*17,color=marketShopColors[i];
 const frame=mat(0xe7d7b9),trim=mat(0x574538),display=new THREE.MeshStandardMaterial({color:0x8bb8bd,roughness:.28,metalness:.08});
 box(8.2,.18,.42,trim,x,2.15,28.12);
 box(8.4,.16,1.15,mat(color),x,2.05,27.65);
 box(8.1,.12,.16,frame,x,1.46,28.18);
 for(const dx of [-3.85,3.85])box(.16,2.15,.2,frame,x+dx,1.15,28.2);
 box(3.5,1.15,.12,display,x-2.05,1.12,28.25,false);
 box(3.5,1.15,.12,display,x+2.05,1.12,28.25,false);
 box(1.45,1.9,.14,trim,x,1.05,28.28);
 box(.12,1.65,.06,mat(0xc7b18d),x-.55,1.05,28.38,false);
 box(.12,1.65,.06,mat(0xc7b18d),x+.55,1.05,28.38,false);
 box(8.4,.14,1.25,mat(color),x,3.05,27.85);
 box(8.55,.1,.16,frame,x,3.12,27.85);
 const sign=makeShopSign(marketShopNames[i],color,x);
 marketShopfronts.push({x,z:28.3,label:marketShopNames[i],sign});
}

for(let i=0;i<7;i++){let x=-58+i*17;box(9,3,7,mat(0xe8d6b4),x,1.5,32);box(9,.35,7,line,x,3.2,32)}
const player=new THREE.Group(),shirt=mat(0x176f83),skin=mat(0x9c6949),trousers=mat(0x26394d),shoes=mat(0x20252b),hairMat=mat(0x29211d),shirtTrim=mat(0xd2b78a),eyeMat=mat(0x17191c);
const addPlayerPart=(geo,material,x,y,z)=>{const part=new THREE.Mesh(geo,material);part.position.set(x,y,z);player.add(part);return part};
const torso=new THREE.Mesh(new THREE.CapsuleGeometry(.34,.72,6,12),shirt);torso.position.y=1.18;player.add(torso);
const collar=addPlayerPart(new THREE.TorusGeometry(.145,.035,6,16),shirtTrim,0,1.57,0);collar.rotation.x=Math.PI/2;
const pocket=addPlayerPart(new THREE.BoxGeometry(.16,.2,.035),mat(0x12596a),.19,1.32,.31);
const neck=addPlayerPart(new THREE.CylinderGeometry(.12,.14,.2,12),skin,0,1.72,0);
const head=addPlayerPart(new THREE.SphereGeometry(.3,18,14),skin,0,2.02,0);
const hair=addPlayerPart(new THREE.SphereGeometry(.307,16,10,0,Math.PI*2,0,Math.PI*.58),hairMat,0,2.09,0);
for(const sideX of [-.27,.27])addPlayerPart(new THREE.SphereGeometry(.075,10,8),skin,sideX,2.0,0);
addPlayerPart(new THREE.SphereGeometry(.055,10,8),skin,0,1.99,.292);
for(const eyeX of [-.105,.105])addPlayerPart(new THREE.SphereGeometry(.027,8,6),eyeMat,eyeX,2.065,.276);
addPlayerPart(new THREE.SphereGeometry(.035,8,6),skin,0,2.015,.295);
const armL=new THREE.Mesh(new THREE.CapsuleGeometry(.105,.48,5,9),shirt),armR=armL.clone();
armL.position.set(-.43,1.22,0);armR.position.set(.43,1.22,0);player.add(armL,armR);
const cuffMat=mat(0x12596a);
for(const x of [-.43,.43])addPlayerPart(new THREE.TorusGeometry(.105,.025,5,12),cuffMat,x,.96,0);
const legL=new THREE.Mesh(new THREE.CapsuleGeometry(.14,.48,5,9),trousers),legR=legL.clone();
legL.position.set(-.17,.48,0);legR.position.set(.17,.48,0);player.add(legL,legR);
const shoeL=new THREE.Mesh(new THREE.BoxGeometry(.24,.14,.4),shoes),shoeR=shoeL.clone();
shoeL.position.set(-.17,.12,.09);shoeR.position.set(.17,.12,.09);player.add(shoeL,shoeR);
const soleMat=mat(0x9a9b91);
for(const x of [-.17,.17])addPlayerPart(new THREE.BoxGeometry(.245,.035,.405),soleMat,x,.055,.09);
const backpack=addPlayerPart(new THREE.BoxGeometry(.48,.58,.2),mat(0x8b5837),0,1.22,-.31);
addPlayerPart(new THREE.BoxGeometry(.28,.08,.035),shirtTrim,0,1.42,-.42);
player.userData={limbs:[armL,armR,legL,legR]};player.position.set(-7,0,3);scene.add(player);
function vehicle(x,z,color,type='auto',rot=0){
 const g=new THREE.Group(),w=type==='bike'?1.1:type==='auto'?1.8:type==='bus'?2.65:2.2,l=type==='bike'?2.7:type==='auto'?3.1:type==='bus'?7.6:4.4;
 const rubber=mat(0x182329),rim=mat(0xaeb9bb),darkGlass=new THREE.MeshStandardMaterial({color:0x284b59,roughness:.22,metalness:.12}),chrome=mat(0xc5c9c4),lamp=new THREE.MeshStandardMaterial({color:0xffefbd,emissive:0x8b713a,emissiveIntensity:.45}),tail=new THREE.MeshStandardMaterial({color:0xe74732,emissive:0x64150e,emissiveIntensity:.35});
 const add=(geo,material,px,py,pz)=>{const m=new THREE.Mesh(geo,material);m.position.set(px,py,pz);g.add(m);return m};
 if(type==='bike'){
  for(const zz of [-l*.36,l*.36]){const wh=add(new THREE.CylinderGeometry(.43,.43,.16,16),rubber,0,.48,zz);wh.rotation.z=Math.PI/2;const hub=add(new THREE.CylinderGeometry(.16,.16,.18,12),rim,0,.48,zz);hub.rotation.z=Math.PI/2}
  add(new THREE.BoxGeometry(.28,.32,.92),mat(color),0,.92,0);add(new THREE.SphereGeometry(.28,12,9),mat(0x25333b),0,1.16,-.05);
  add(new THREE.BoxGeometry(.22,.48,.22),mat(0x252a30),0,1.02,.58);add(new THREE.SphereGeometry(.19,12,10),lamp,0,1.1,.72);
  add(new THREE.CylinderGeometry(.045,.045,.95,8),chrome,0,1.35,.38).rotation.x=Math.PI/2;
  add(new THREE.SphereGeometry(.23,10,8),mat(0x9b6b4c),0,1.62,-.12);
  add(new THREE.BoxGeometry(.62,.08,.12),chrome,0,1.35,.42);
 }else{
  const body=add(new THREE.BoxGeometry(w,.72,l),mat(color),0,.72,0);
  add(new THREE.BoxGeometry(w*.94,.16,l*.24),mat(color),0,1.08,l*.36);
  add(new THREE.BoxGeometry(w*.94,.16,l*.2),mat(color),0,1.08,-l*.37);
  if(type==='auto'){
   add(new THREE.BoxGeometry(w*.88,.92,l*.53),mat(0xd8b34e),0,1.48,-.04);
   add(new THREE.BoxGeometry(w*.82,.62,.055),darkGlass,0,1.55,l*.225);
   add(new THREE.BoxGeometry(w*.78,.58,.055),darkGlass,0,1.55,-l*.225);
   for(const xx of [-w*.45,w*.45])add(new THREE.BoxGeometry(.055,.62,l*.36),darkGlass,xx,1.53,0);
   add(new THREE.BoxGeometry(w*1.02,.12,l*.57),mat(0x282e30),0,1.98,-.04);
   add(new THREE.BoxGeometry(w*.72,.12,.12),mat(0xf4d98e),0,2.06,.05);
  }else if(type==='bus'){
   add(new THREE.BoxGeometry(w,.9,l),mat(color),0,.82,0);
   add(new THREE.BoxGeometry(w*.96,.16,l*.94),mat(0xe6e1d1),0,1.36,0);
   add(new THREE.BoxGeometry(w*.88,1.12,l*.9),mat(color),0,2.0,0);
   for(let sideSign of [-1,1]){
    for(let row=0;row<6;row++){
     const z=-l*.39+row*l*.155;
     add(new THREE.BoxGeometry(.055,.7,.92),darkGlass,sideSign*w*.505,2.05,z);
     add(new THREE.BoxGeometry(.075,.08,.96),chrome,sideSign*w*.51,2.05,z);
    }
   }
   add(new THREE.BoxGeometry(w*.76,.88,.06),darkGlass,0,2.02,l*.46);
   add(new THREE.BoxGeometry(w*.7,.86,.06),darkGlass,0,2.02,-l*.46);
   add(new THREE.BoxGeometry(w*.84,.12,l*.92),mat(0xf1e6c8),0,2.62,0);
   add(new THREE.BoxGeometry(w*.52,.24,.06),mat(0x243c4a),0,2.7,l*.505);
   add(new THREE.BoxGeometry(w*.35,.12,.05),lamp,0,.98,l*.51);
  }else{
   add(new THREE.BoxGeometry(w*.78,.82,l*.48),darkGlass,0,1.43,-.04);
   add(new THREE.BoxGeometry(w*.74,.09,l*.46),mat(0x26343a),0,1.88,-.04);
   add(new THREE.BoxGeometry(w*.72,.68,.07),darkGlass,0,1.45,l*.205);
   add(new THREE.BoxGeometry(w*.72,.62,.07),darkGlass,0,1.43,-l*.205);
   for(const xx of [-w*.39,w*.39])add(new THREE.BoxGeometry(.055,.58,l*.34),darkGlass,xx,1.43,0);
   add(new THREE.BoxGeometry(w*.72,.12,.08),chrome,0,.92,l*.49);
   add(new THREE.BoxGeometry(w*.72,.12,.08),chrome,0,.92,-l*.49);
   add(new THREE.BoxGeometry(w*.28,.2,.035),mat(0x26343a),0,.72,l*.502);
  }
  for(const xx of [-w*.38,w*.38]){
   for(const zz of [-l*.34,l*.34]){
    const wh=add(new THREE.CylinderGeometry(.38,.38,.22,16),rubber,xx,.4,zz);wh.rotation.z=Math.PI/2;
    const hub=add(new THREE.CylinderGeometry(.17,.17,.235,12),rim,xx,.4,zz);hub.rotation.z=Math.PI/2;
   }
   add(new THREE.BoxGeometry(.34,.2,.045),lamp,xx,.82,l*.505);
   add(new THREE.BoxGeometry(.3,.18,.045),tail,xx,.78,-l*.505);
  }
  add(new THREE.BoxGeometry(w*.42,.24,.045),chrome,0,.68,l*.505);
 }
 g.position.set(x,0,z);g.rotation.y=rot;g.userData={speed:0,type};scene.add(g);return g
}
const vehicles=[vehicle(-3,0,0x159b91,'auto',Math.PI/2),vehicle(0,-32,0xd84c3f,'car'),vehicle(72,4,0x2372bd,'bike',-Math.PI/2),vehicle(-42,0,0xe5bd39,'auto',Math.PI/2),vehicle(72,-42,0x3784a4,'car',Math.PI)];
// Ambient traffic runs in two opposing lanes on the main coastal avenue.
const traffic=[vehicle(-180,-4,0xe0b43c,'car',Math.PI/2),vehicle(-105,-4,0x2372bd,'bus',Math.PI/2),vehicle(-25,-4,0xd5a83c,'auto',Math.PI/2),vehicle(55,4,0xd75c49,'car',-Math.PI/2),vehicle(130,4,0x43866a,'bus',-Math.PI/2),vehicle(195,4,0x168c82,'auto',-Math.PI/2)];
traffic.forEach((v,i)=>{v.userData.trafficDirection=i<3?1:-1;v.userData.trafficSpeed=7+(i%3)*1.4;v.userData.currentTrafficSpeed=v.userData.trafficSpeed;});

 // Four-way junction signals with alternating avenue and cross-street phases.
 const signalHeads=[];
 const signalMaterials={red:new THREE.MeshStandardMaterial({color:0x5a1717,emissive:0x260000}),amber:new THREE.MeshStandardMaterial({color:0x5b4514,emissive:0x241500}),green:new THREE.MeshStandardMaterial({color:0x164d27,emissive:0x001b08})};
 function addSignalHead(x,z,axis){
  const pole=mat(0x343b3e),housing=mat(0x20282d),base=new THREE.Mesh(new THREE.CylinderGeometry(.12,.16,5.1,8),pole);
  base.position.set(x,2.55,z);scene.add(base);
  const head=new THREE.Group();
  const caseMesh=new THREE.Mesh(new THREE.BoxGeometry(.62,1.72,.5),housing);head.add(caseMesh);
  const lamps=[];
  for(let i=0;i<3;i++){
   const bulb=new THREE.Mesh(new THREE.SphereGeometry(.17,10,8),signalMaterials[['red','amber','green'][i]].clone());
   bulb.position.set(0,.53-i*.53,.27);head.add(bulb);lamps.push(bulb);
  }
  head.position.set(x,5.65,z);scene.add(head);
  signalHeads.push({axis,lamps});
 }
 addSignalHead(-11.4,-11.4,'horizontal');addSignalHead(-11.4,11.4,'horizontal');
 addSignalHead(11.4,-11.4,'vertical');addSignalHead(11.4,11.4,'vertical');
 const junctionStopLines=[box(.22,.035,7.5,line,-13,.12,-4,false),box(.22,.035,7.5,line,13,.12,4,false)];
 function junctionPhase(time){
  const phase=((time%24)+24)%24;
  if(phase<10)return 'green';
  if(phase<12)return 'amber';
  if(phase<22)return 'red';
  return 'amber';
 }
 function updateJunctionSignals(time){
  const horizontal=junctionPhase(time),vertical=horizontal==='green'?'red':horizontal==='red'?'green':'amber';
  for(const head of signalHeads){
   const state=head.axis==='horizontal'?horizontal:vertical;
   head.lamps.forEach((lamp,index)=>{
    const active=(index===0&&state==='red')||(index===1&&state==='amber')||(index===2&&state==='green');
    lamp.material.emissiveIntensity=active?2.2:.025;
    lamp.scale.setScalar(active?1.12:1);
   });
  }
  return {horizontal,vertical};
 }

for(let x=-180;x<=180;x+=30){box(.18,5,.18,mat(0x26343a),x,2.5,13);box(2,.15,.5,line,x+.7,4.8,13)}
// Simple pedestrian crowd with independent sidewalk routes.
const pedestrians=[];

const crosswalkPedestrians=[];
for(let i=0;i<4;i++){
 const g=new THREE.Group(),shirt=mat([0xb64b3b,0x276d91,0xd9a33b,0x477c55][i]),skin=mat(0x986849),pants=mat(0x303c49);
 const torso=new THREE.Mesh(new THREE.CapsuleGeometry(.22,.48,3,6),shirt);torso.position.y=.85;g.add(torso);
 const face=new THREE.Mesh(new THREE.SphereGeometry(.17,8,7),skin);face.position.y=1.42;g.add(face);
 const legGeo=new THREE.CapsuleGeometry(.075,.34,3,5),legA=new THREE.Mesh(legGeo,pants),legB=new THREE.Mesh(legGeo,pants);
 legA.position.set(-.11,.32,0);legB.position.set(.11,.32,0);g.add(legA,legB);
 const fromZ=i<2?-13:13,toZ=-fromZ;
 g.position.set(-1.2+i*.8,0,fromZ);scene.add(g);
 crosswalkPedestrians.push({mesh:g,legs:[legA,legB],fromZ,toZ,progress:0,crossing:false,completed:false,phase:i*.6,speed:3.5});
}
function updateCrosswalkPedestrians(dt){
 const phase=junctionPhase(elapsed),red=phase==='red';
 for(const p of crosswalkPedestrians){
  // Only vehicles occupying the pedestrian's crossing corridor can block it.
  // The avenue lanes run at z = +/-4 and the zebra crossing is near x = 0.
  // Vehicles queued at the stop line or moving elsewhere must not deadlock
  // pedestrians; a moving vehicle inside the actual conflict box still blocks.
  const crossingClear=traffic.every(v=>Math.abs(v.position.x)>8||Math.abs(v.position.z)>6||(v.userData.currentTrafficSpeed??0)<.35);
  if(!p.crossing&&!p.completed&&red&&crossingClear){p.crossing=true;p.progress=0;}
  if(p.crossing){
   // 26 m at 3.5 m/s takes about 7.5 seconds, fitting inside the 10 s red phase.
   p.progress=Math.min(1,p.progress+p.speed*dt/7.5);
   p.mesh.position.z=THREE.MathUtils.lerp(p.fromZ,p.toZ,p.progress);
   p.mesh.position.x=-1.2+crosswalkPedestrians.indexOf(p)*.8;
   p.mesh.rotation.y=p.toZ<p.fromZ?Math.PI:0;
   const gait=Math.sin(elapsed*9+p.phase)*.42;
   p.legs[0].rotation.x=gait;p.legs[1].rotation.x=-gait;
   if(p.progress>=1){p.crossing=false;p.completed=true;p.legs.forEach(l=>l.rotation.x=0);}
  }else if(!p.completed){
   p.mesh.position.z=p.fromZ+Math.sin(elapsed*.8+p.phase)*.12;
   p.legs.forEach(l=>l.rotation.x=0);
  }
 }
}

for(let i=0;i<12;i++){const g=new THREE.Group(),shirt=mat([0xb64b3b,0x276d91,0xd9a33b,0x477c55][i%4]),skin=mat(0x986849),pants=mat(0x303c49);const torso=new THREE.Mesh(new THREE.CapsuleGeometry(.22,.48,3,6),shirt);torso.position.y=.85;g.add(torso);const face=new THREE.Mesh(new THREE.SphereGeometry(.17,8,7),skin);face.position.y=1.42;g.add(face);const legGeo=new THREE.CapsuleGeometry(.075,.34,3,5),legA=new THREE.Mesh(legGeo,pants),legB=new THREE.Mesh(legGeo,pants);legA.position.set(-.11,.32,0);legB.position.set(.11,.32,0);g.add(legA,legB);g.position.set(-150+i*27,0,i%2?13:-13);scene.add(g);pedestrians.push({mesh:g,legs:[legA,legB],originX:g.position.x,originZ:g.position.z,phase:i*.8,speed:.7+(i%4)*.13});}

// First delivery job markers: market pickup and waterfront drop-off.
function jobMarker(x,z,color){const group=new THREE.Group();const ring=new THREE.Mesh(new THREE.TorusGeometry(2.1,.16,8,28),mat(color));ring.rotation.x=Math.PI/2;ring.position.y=.18;group.add(ring);const beacon=new THREE.Mesh(new THREE.CylinderGeometry(.12,.12,3,8),new THREE.MeshBasicMaterial({color,transparent:true,opacity:.45}));beacon.position.y=1.6;group.add(beacon);group.position.set(x,0,z);scene.add(group);return group}
const deliveryPickup=jobMarker(-58,48,0xffc85b),deliveryDrop=jobMarker(90,-176,0x59c8ff);
// Small market chai stall with an interactable purchase point.
const chaiShop=jobMarker(-76,32,0xffa45b);chaiShop.scale.setScalar(.72);
// Second activity: a passenger pickup and destination on the boulevard.
const taxiPickup=jobMarker(120,13,0x65d68a),taxiDrop=jobMarker(-120,-13,0x59c8ff);taxiPickup.scale.setScalar(.9);taxiDrop.scale.setScalar(.9);
const passenger=new THREE.Group(),passengerBody=new THREE.Mesh(new THREE.CapsuleGeometry(.25,.55,3,7),mat(0x6a8dce)),passengerHead=new THREE.Mesh(new THREE.SphereGeometry(.18,9,8),mat(0x986849));passengerBody.position.y=.8;passengerHead.position.y=1.48;passenger.add(passengerBody,passengerHead);passenger.position.set(120,0,13);scene.add(passenger);
// Original roadside chai kiosk: counter, canopy, support posts and serving window.
const stallWood=mat(0x865638),stallRoof=mat(0xd65a36),stallCream=mat(0xf0d7a8);
box(6,.9,3,stallWood,-76,.65,32);
box(6,.25,3,stallRoof,-76,2.65,32);
for(const x of [-78.7,-73.3])for(const z of [30.7,33.3])box(.16,2,.16,stallWood,x,1.65,z);
box(5,.65,.12,stallCream,-76,1.7,30.42);
box(1.8,.32,.08,stallRoof,-76,2.05,30.32);
box(2.8,.12,.12,line,-76,2.28,30.28);

function blocked(x,z,r=1){if(Math.abs(x)>202||Math.abs(z)>202)return true;if(buildingObstacles.some(o=>Math.abs(x-o.x)<o.halfW+r&&Math.abs(z-o.z)<o.halfD+r))return true;return treeObstacles.some(o=>Math.hypot(x-o.x,z-o.z)<o.r+r)}
// Read-only diagnostics used by automated browser tests.
window.__cityLifeDebug=Object.freeze({get coastalPalmCount(){return coastalPalms.length},get marketShopfrontCount(){return marketShopfronts.length},get marketShopNames(){return marketShopfronts.map(s=>s.label)},get pedestrianCount(){return pedestrians.length},get crosswalkPedestrianCount(){return crosswalkPedestrians.length},get crossingPedestrianCount(){return crosswalkPedestrians.filter(p=>p.crossing).length},get completedCrossingCount(){return crosswalkPedestrians.filter(p=>p.completed).length},get crosswalkPedestrianPositions(){return crosswalkPedestrians.map(p=>({x:p.mesh.position.x,z:p.mesh.position.z,fromZ:p.fromZ,toZ:p.toZ,progress:p.progress,crossing:p.crossing,completed:p.completed}))},get obstacleCount(){return buildingObstacles.length},get residentialDetailCount(){return residentialDetails.length},get balconyCount(){return residentialDetails.reduce((n,d)=>n+d.balconies,0)},get rooftopWaterTankCount(){return residentialDetails.filter(d=>d.waterTank).length},get residentialEntranceCount(){return residentialDetails.filter(d=>d.entrance).length},get vehicleCount(){return vehicles.length},get trafficCount(){return traffic.length},get trafficPositions(){return traffic.map(v=>v.position.x)},get trafficSpeeds(){return traffic.map(v=>v.userData.currentTrafficSpeed)},get trafficTypes(){return traffic.map(v=>v.userData.type)},get junctionSignalState(){return updateJunctionSignals(elapsed)},get junctionSignalPhase(){return elapsed%24},get junctionSignalHeadCount(){return signalHeads.length},junctionPhaseAt(time){return junctionPhase(time)},get greetedCount(){return greetedCount},get wallet(){return wallet},get neighbourMissionComplete(){return neighbourMissionComplete},get deliveryState(){return deliveryState},get deliveryReward(){return deliveryReward},get taxiState(){return taxiState},get taxiPickup(){return {x:taxiPickup.position.x,z:taxiPickup.position.z}},get taxiDrop(){return {x:taxiDrop.position.x,z:taxiDrop.position.z}},get wallet(){return wallet},get chaiCount(){return chaiCount},get playerHeight(){return player.position.y},get playerPartCount(){return player.children.length},get playerAnimatedLimbCount(){return player.userData.limbs.length},get playerPosition(){return {x:player.position.x,z:player.position.z}},get stamina(){return stamina},get shopPosition(){return {x:chaiShop.position.x,z:chaiShop.position.z}},get deliveryPickup(){return {x:deliveryPickup.position.x,z:deliveryPickup.position.z}},get deliveryDrop(){return {x:deliveryDrop.position.x,z:deliveryDrop.position.z}},get nearbyJob(){return nearJob},get nearbyShop(){return nearShop},get nearbyPedestrian(){return !!nearPedestrian},get drivingSpeed(){return driving?.userData.speed??0},resetPlayer(){driving=null;player.position.set(-6,0,3);player.rotation.y=0},isBlocked(x,z,r=1){return blocked(x,z,r)}});
const keys={};addEventListener('keydown',e=>{let k=e.key.toLowerCase();keys[k]=true;if(['arrowup','arrowdown','arrowleft','arrowright',' '].includes(k))e.preventDefault();if(k==='e')interact()});addEventListener('keyup',e=>keys[e.key.toLowerCase()]=false);
let yaw=0,pitch=.28,dist=9,driving=null,near=null,nearPedestrian=null,nearJob=false,nearShop=false,greetedCount=0,jumpVelocity=0,grounded=true;const greetedPeople=new Set();let wallet=2500,health=100,stamina=100,chaiCount=0,neighbourMissionComplete=false,deliveryState='locked',deliveryReward=500,taxiState='locked',taxiReward=750,toastTimer=0;
const SAVE_KEY='city-life-india-save-v1';let lastSaveAt=0;const clock=new THREE.Clock();let elapsed=0;
function saveGame(){try{localStorage.setItem(SAVE_KEY,JSON.stringify({version:1,player:{x:player.position.x,z:player.position.z},wallet,stamina,chaiCount,greetedCount,neighbourMissionComplete,deliveryState,taxiState,elapsed}));return true}catch{return false}}
function loadGame(){try{const raw=localStorage.getItem(SAVE_KEY);if(!raw)return;const data=JSON.parse(raw);if(data?.version!==1||!data.player||!Number.isFinite(data.player.x)||!Number.isFinite(data.player.z)||blocked(data.player.x,data.player.z,.8))return;player.position.set(data.player.x,0,data.player.z);wallet=Number.isFinite(data.wallet)?Math.max(0,data.wallet):2500;stamina=Number.isFinite(data.stamina)?THREE.MathUtils.clamp(data.stamina,0,100):100;chaiCount=Number.isFinite(data.chaiCount)?Math.max(0,data.chaiCount):0;greetedCount=Number.isFinite(data.greetedCount)?THREE.MathUtils.clamp(Math.floor(data.greetedCount),0,3):0;for(let i=0;i<greetedCount&&i<pedestrians.length;i++)greetedPeople.add(pedestrians[i]);neighbourMissionComplete=!!data.neighbourMissionComplete;deliveryState=['locked','available','carrying','complete'].includes(data.deliveryState)?data.deliveryState:'locked';taxiState=['locked','available','carrying','complete'].includes(data.taxiState)?data.taxiState:'locked';elapsed=Number.isFinite(data.elapsed)?Math.max(0,data.elapsed):0;document.querySelector('#wallet').textContent='₹'+wallet.toLocaleString('en-IN');document.querySelector('#neighbourCount').textContent=greetedCount+'/3';document.querySelector('#chaiCount').textContent='Chai × '+chaiCount;document.querySelector('#staminaValue').textContent=Math.round(stamina)+'%';document.querySelector('#staminaFill').style.width=stamina+'%';if(deliveryState==='available')document.querySelector('#objective').textContent='Visit the market pickup marker to collect your delivery parcel.';if(deliveryState==='carrying')document.querySelector('#objective').textContent='Deliver the parcel to the blue marker near the waterfront road.';if(deliveryState==='complete')document.querySelector('#objective').textContent='Delivery complete! You earned ₹500. A taxi passenger is waiting near the boulevard.';if(taxiState==='available')document.querySelector('#objective').textContent='A passenger needs a ride. Reach the green pickup marker.';if(taxiState==='carrying')document.querySelector('#objective').textContent='Passenger onboard. Drive to the blue drop-off marker.';if(taxiState==='complete')document.querySelector('#objective').textContent='Taxi ride complete! You earned ₹750. Explore the city.'}catch{}}
loadGame();addEventListener('pagehide',saveGame);
function toast(t){const el=document.querySelector('#toast');el.textContent=t;el.classList.add('show');clearTimeout(toastTimer);toastTimer=setTimeout(()=>el.classList.remove('show'),2200)}
renderer.domElement.addEventListener('pointerdown',e=>{renderer.domElement.setPointerCapture(e.pointerId);renderer.domElement.dataset.drag='1';renderer.domElement.dataset.x=e.clientX;renderer.domElement.dataset.y=e.clientY});renderer.domElement.addEventListener('pointermove',e=>{if(renderer.domElement.dataset.drag!=='1')return;let dx=e.clientX-Number(renderer.domElement.dataset.x),dy=e.clientY-Number(renderer.domElement.dataset.y);yaw-=dx*.004;pitch=THREE.MathUtils.clamp(pitch+dy*.003,-.1,.8);renderer.domElement.dataset.x=e.clientX;renderer.domElement.dataset.y=e.clientY});renderer.domElement.addEventListener('pointerup',()=>renderer.domElement.dataset.drag='0');renderer.domElement.addEventListener('wheel',e=>dist=THREE.MathUtils.clamp(dist+e.deltaY*.01,5,18));
function toggleVehicle(){if(driving){const v=driving,sideX=Math.cos(v.rotation.y),sideZ=-Math.sin(v.rotation.y),forwardX=Math.sin(v.rotation.y),forwardZ=Math.cos(v.rotation.y);const candidates=[{x:v.position.x+sideX*2.5,z:v.position.z+sideZ*2.5},{x:v.position.x-sideX*2.5,z:v.position.z-sideZ*2.5},{x:v.position.x+forwardX*3.4,z:v.position.z+forwardZ*3.4},{x:v.position.x-forwardX*3.4,z:v.position.z-forwardZ*3.4}];const exit=candidates.find(p=>!blocked(p.x,p.z,.8)&&vehicles.every(other=>other===v||Math.hypot(other.position.x-p.x,other.position.z-p.z)>2.5));if(!exit){toast('No safe space to exit. Move the vehicle to a clear area.');return false}player.position.set(exit.x,0,exit.z);player.visible=true;v.userData.speed=0;driving=null;toast('You left the vehicle.');return true}let best=null,d0=5;for(const v of vehicles){let d=v.position.distanceTo(player.position);if(d<d0){best=v;d0=d}}if(best){driving=best;player.visible=false;toast('Vehicle entered. Enjoy the drive!')}else return false;return true}
function interact(){if(driving){toggleVehicle();return}if(toggleVehicle())return;if(player.position.distanceTo(chaiShop.position)<5){if(wallet<30){toast('Not enough money for chai. You need ₹30.');return}wallet-=30;chaiCount++;document.querySelector('#wallet').textContent='₹'+wallet.toLocaleString('en-IN');document.querySelector('#chaiCount').textContent='Chai × '+chaiCount;toast('One hot chai added to your bag. ₹30 paid.');return}if(deliveryState==='available'&&player.position.distanceTo(deliveryPickup.position)<7){deliveryState='carrying';document.querySelector('#objective').textContent='Deliver the parcel to the blue marker near the waterfront road.';toast('Parcel collected! Take it to the delivery point.');return}if(deliveryState==='carrying'&&player.position.distanceTo(deliveryDrop.position)<8){deliveryState='complete';taxiState='available';wallet+=deliveryReward;document.querySelector('#wallet').textContent='₹'+wallet.toLocaleString('en-IN');document.querySelector('#objective').textContent='Delivery complete! You earned ₹500. A taxi passenger is waiting near the boulevard.';toast('Delivery complete! ₹500 earned. A taxi passenger is waiting!');return}if(taxiState==='available'&&player.position.distanceTo(taxiPickup.position)<8){taxiState='carrying';passenger.visible=false;document.querySelector('#objective').textContent='Passenger onboard. Drive to the blue drop-off marker.';toast('Passenger picked up! Take them to the destination.');return}if(taxiState==='carrying'&&player.position.distanceTo(taxiDrop.position)<8){taxiState='complete';wallet+=taxiReward;document.querySelector('#wallet').textContent='₹'+wallet.toLocaleString('en-IN');document.querySelector('#objective').textContent='Taxi ride complete! You earned ₹750. Explore the city.';toast('Taxi ride complete! ₹750 added to your wallet.');return}if(nearPedestrian){if(greetedPeople.has(nearPedestrian)){toast('You already greeted this neighbour. Say hello to someone else!');return}greetedPeople.add(nearPedestrian);greetedCount=greetedPeople.size;document.querySelector('#neighbourCount').textContent=greetedCount+'/3';toast(['Namaste! Welcome to Marina Quarter.','Have a great day, friend!','Enjoy exploring our city!'][greetedCount%3]);if(greetedCount>=3&&!neighbourMissionComplete){neighbourMissionComplete=true;wallet+=250;document.querySelector('#wallet').textContent='₹'+wallet.toLocaleString('en-IN');document.querySelector('#objective').textContent='Neighbourhood welcome complete! Visit the market pickup marker to start your first delivery.';deliveryState='available';toast('Welcome to Marina Quarter! You earned ₹250. A delivery job is now available.')}return}toast('Move closer to a person or vehicle first.')}
function update(dt){elapsed+=dt;updateJunctionSignals(elapsed);const dayPhase=(elapsed%720)/720;const daylight=.18+.82*Math.max(0,Math.sin(dayPhase*Math.PI));sun.intensity=.22+2.05*daylight;hemi.intensity=.45+1.55*daylight;const dusk=1-daylight;scene.background.setRGB(.12+.49*daylight,.17+.61*daylight,.25+.60*daylight);scene.fog.color.copy(scene.background);if(elapsed-lastSaveAt>12){saveGame();lastSaveAt=elapsed;}if(!driving){if(keys[' ']&&grounded){jumpVelocity=7.2;grounded=false}if(!grounded){jumpVelocity-=18*dt;player.position.y+=jumpVelocity*dt;if(player.position.y<=0){player.position.y=0;jumpVelocity=0;grounded=true}}let f=(keys.w||keys.arrowup?1:0)-(keys.s||keys.arrowdown?1:0),s=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0);if(f||s){const sprinting=!!keys.shift&&stamina>0;let speed=sprinting?12:7;if(sprinting)stamina=Math.max(0,stamina-28*dt);else stamina=Math.min(100,stamina+18*dt);let dx=Math.sin(yaw)*f+Math.cos(yaw)*s,dz=Math.cos(yaw)*f-Math.sin(yaw)*s;const moveLength=Math.hypot(dx,dz)||1;dx/=moveLength;dz/=moveLength;const nx=player.position.x+dx*speed*dt,nz=player.position.z+dz*speed*dt;if(!blocked(nx,player.position.z,.65))player.position.x=nx;if(!blocked(player.position.x,nz,.65))player.position.z=nz;player.rotation.y=Math.atan2(dx,dz);const gait=Math.sin(elapsed*11)*Math.min(1,Math.hypot(dx,dz)*1.4);player.userData.limbs[0].rotation.x=gait*.65;player.userData.limbs[1].rotation.x=-gait*.65;player.userData.limbs[2].rotation.x=-gait*.8;player.userData.limbs[3].rotation.x=gait*.8}else{player.userData.limbs.forEach(l=>l.rotation.x=THREE.MathUtils.damp(l.rotation.x,0,10,dt));stamina=Math.min(100,stamina+18*dt)}}else{let v=driving,f=(keys.w||keys.arrowup?1:0)-(keys.s||keys.arrowdown?1:0),s=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0);const throttle=f*(f<0&&v.userData.speed>0?1:f>0&&v.userData.speed<0?1:1);const braking=!!keys[' '];const targetMax=v.userData.type==='bike'?19:v.userData.type==='auto'?13:17;const accel=v.userData.type==='bike'?10:v.userData.type==='auto'?8:9; if(throttle){v.userData.speed=THREE.MathUtils.clamp(v.userData.speed+throttle*accel*dt,-targetMax*.38,targetMax)}else{v.userData.speed*=Math.pow(.975,dt*60);if(Math.abs(v.userData.speed)<.08)v.userData.speed=0}if(braking)v.userData.speed*=Math.pow(.78,dt*60);const steerFactor=Math.min(1,Math.abs(v.userData.speed)/3);v.rotation.y-=s*dt*steerFactor*(v.userData.speed<0?-1:1)*(v.userData.type==='bike'?1.9:1.45);const nx=v.position.x+Math.sin(v.rotation.y)*v.userData.speed*dt,nz=v.position.z+Math.cos(v.rotation.y)*v.userData.speed*dt;if(!blocked(nx,nz,1.5)){v.position.x=nx;v.position.z=nz}else{v.userData.speed=0;toast('Obstacle ahead — vehicle stopped.')}}for(let i=0;i<traffic.length;i++){const v=traffic[i],dir=v.userData.trafficDirection;let target=v.userData.trafficSpeed,nearest=Infinity;const horizontalSignal=junctionPhase(elapsed),stopLine=dir>0?-13:13,stopGap=(stopLine-v.position.x)*dir;if(horizontalSignal==='red'&&stopGap>0&&stopGap<30)target*=THREE.MathUtils.clamp((stopGap-6)/18,0,1);if(horizontalSignal==='amber'&&stopGap>0&&stopGap<18)target*=THREE.MathUtils.clamp((stopGap-5)/13,0,1);for(let j=0;j<traffic.length;j++){if(i===j||traffic[j].userData.trafficDirection!==dir)continue;let gap=(traffic[j].position.x-v.position.x)*dir;if(gap>0)nearest=Math.min(nearest,gap)}if(nearest<24)target*=THREE.MathUtils.clamp((nearest-7)/17,0,1);if(driving&&Math.abs(driving.position.z-v.position.z)<4){const playerGap=(driving.position.x-v.position.x)*dir;if(playerGap>0&&playerGap<32)target=Math.min(target,v.userData.trafficSpeed*THREE.MathUtils.clamp((playerGap-8)/24,0,1));}v.userData.currentTrafficSpeed=THREE.MathUtils.damp(v.userData.currentTrafficSpeed,target,2.2,dt);v.position.x+=dir*v.userData.currentTrafficSpeed*dt;if(v.position.x>205)v.position.x=-205;if(v.position.x< -205)v.position.x=205;}updateCrosswalkPedestrians(dt);for(const p of pedestrians){const a=elapsed*p.speed+p.phase;p.mesh.position.x=p.originX+Math.sin(a)*5;p.mesh.position.z=p.originZ+Math.cos(a*.7)*1.4;p.mesh.rotation.y=Math.atan2(Math.cos(a)*5,-Math.sin(a*.7)*.98);p.legs[0].rotation.x=Math.sin(a*2)*.38;p.legs[1].rotation.x=-Math.sin(a*2)*.38}near=null;nearPedestrian=null;if(!driving){for(const v of vehicles)if(v.position.distanceTo(player.position)<5){near=v;break}let closest=4.5;for(const p of pedestrians){const d=p.mesh.position.distanceTo(player.position);if(d<closest){closest=d;nearPedestrian=p}}}document.querySelector('#vehicleHint').classList.toggle('show',!!near&&!driving);document.querySelector('#pedestrianHint').classList.toggle('show',!!nearPedestrian&&!near&&!driving);nearJob=!driving&&((deliveryState==='available'&&player.position.distanceTo(deliveryPickup.position)<7)||(deliveryState==='carrying'&&player.position.distanceTo(deliveryDrop.position)<8));document.querySelector('#jobHint').classList.toggle('show',nearJob);nearShop=!driving&&player.position.distanceTo(chaiShop.position)<5;document.querySelector('#shopHint').classList.toggle('show',nearShop);deliveryPickup.visible=deliveryState==='available';deliveryDrop.visible=deliveryState==='carrying';taxiPickup.visible=taxiState==='available';taxiDrop.visible=taxiState==='carrying';passenger.visible=taxiState==='available';let p=(driving||player).position,desired=new THREE.Vector3(p.x+Math.sin(yaw)*Math.cos(pitch)*dist,p.y+3+Math.sin(pitch)*dist,p.z+Math.cos(yaw)*Math.cos(pitch)*dist);camera.position.lerp(desired,1-Math.exp(-dt*7));camera.lookAt(p.x,p.y+1.2,p.z);document.querySelector('#staminaFill').style.width=stamina+'%';document.querySelector('#staminaValue').textContent=Math.round(stamina)+'%';document.querySelector('#clock').textContent=String(8+Math.floor(elapsed/120)%12).padStart(2,'0')+':'+String(Math.floor(elapsed/2)%60).padStart(2,'0')}
function frame(){requestAnimationFrame(frame);update(Math.min(clock.getDelta(),.04));renderer.render(scene,camera)}frame();addEventListener('resize',()=>{camera.aspect=innerWidth/innerHeight;camera.updateProjectionMatrix();renderer.setSize(innerWidth,innerHeight);renderer.setPixelRatio(Math.min(devicePixelRatio,1.25))});toast('Welcome to Marina Quarter. Explore freely!');