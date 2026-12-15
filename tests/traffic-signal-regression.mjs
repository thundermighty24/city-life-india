import { chromium } from 'playwright';

const browser=await chromium.launch({headless:true,args:['--no-sandbox','--use-gl=swiftshader','--enable-webgl']});
const page=await browser.newPage({viewport:{width:1440,height:900}});
const errors=[];
page.on('pageerror',e=>errors.push(e.message));
try{
 await page.goto('http://127.0.0.1:4173/',{waitUntil:'domcontentloaded'});
 await page.waitForSelector('#game canvas',{timeout:20000});
 await page.waitForFunction(()=>window.__cityLifeDebug?.junctionSignalHeadCount===4,{timeout:15000});
 const state=await page.evaluate(()=>({
  heads:window.__cityLifeDebug.junctionSignalHeadCount,
  live:window.__cityLifeDebug.junctionSignalState,
  phase:window.__cityLifeDebug.junctionSignalPhase,
  phases:[0,9.9,10,11.9,12,21.9,22,23.9,24].map(t=>window.__cityLifeDebug.junctionPhaseAt(t)),
  traffic:window.__cityLifeDebug.trafficCount,
  canvas:document.querySelectorAll('#game canvas').length
 }));
 if(state.heads!==4)throw new Error('Expected four traffic signal heads: '+state.heads);
 const expected=['green','green','amber','amber','red','red','amber','amber','green'];
 if(JSON.stringify(state.phases)!==JSON.stringify(expected))throw new Error('Traffic signal cycle incorrect: '+JSON.stringify(state.phases));
 if(!['green','amber','red'].includes(state.live.horizontal)||!['green','amber','red'].includes(state.live.vertical))throw new Error('Live signal state invalid: '+JSON.stringify(state.live));
 if(state.live.horizontal===state.live.vertical && state.live.horizontal!=='amber')throw new Error('Opposing road directions should not receive green simultaneously: '+JSON.stringify(state.live));
 if(state.traffic!==6||state.canvas!==1)throw new Error('Traffic or renderer initialization changed: '+JSON.stringify(state));
 if(errors.length)throw new Error('Browser errors: '+errors.join(' | '));
 await page.screenshot({path:'/tmp/city-life-india-traffic-signals.png'});
 console.log('PASS: four-way signal heads, timed green/amber/red phases, opposing-direction safety and game startup.');
}finally{await browser.close();}
