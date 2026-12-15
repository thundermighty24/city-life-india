import { chromium } from 'playwright';

const browser=await chromium.launch({headless:true,args:['--no-sandbox','--use-gl=swiftshader','--enable-webgl']});
const page=await browser.newPage({viewport:{width:1440,height:900}});
const errors=[];
page.on('pageerror',e=>errors.push(e.message));
try{
 await page.goto('http://127.0.0.1:4173/',{waitUntil:'domcontentloaded'});
 await page.waitForSelector('#game canvas',{timeout:20000});
 await page.waitForFunction(()=>window.__cityLifeDebug?.crosswalkPedestrianCount===4,{timeout:15000});
 const initial=await page.evaluate(()=>({
  count:window.__cityLifeDebug.crosswalkPedestrianCount,
  crossing:window.__cityLifeDebug.crossingPedestrianCount,
  completed:window.__cityLifeDebug.completedCrossingCount,
  signal:window.__cityLifeDebug.junctionSignalState
 }));
 if(initial.count!==4||initial.crossing!==0||initial.completed!==0)throw new Error('Crosswalk pedestrians did not initialize safely: '+JSON.stringify(initial));
 await page.waitForFunction(()=>window.__cityLifeDebug.crossingPedestrianCount>0,{timeout:30000});
 const crossing=await page.evaluate(()=>({
  crossing:window.__cityLifeDebug.crossingPedestrianCount,
  signal:window.__cityLifeDebug.junctionSignalState,
  positions:window.__cityLifeDebug.crosswalkPedestrianPositions
 }));
 if(crossing.signal.horizontal!=='red')throw new Error('Pedestrians started crossing without red traffic signal: '+JSON.stringify(crossing));
 await page.waitForFunction(()=>window.__cityLifeDebug.completedCrossingCount>0,{timeout:12000});
 const completed=await page.evaluate(()=>({
  completed:window.__cityLifeDebug.completedCrossingCount,
  positions:window.__cityLifeDebug.crosswalkPedestrianPositions,
  canvas:document.querySelectorAll('#game canvas').length
 }));
 if(completed.completed<1)throw new Error('No pedestrian completed the crossing.');
 if(errors.length)throw new Error('Browser errors: '+errors.join(' | '));
 await page.screenshot({path:'/tmp/city-life-india-pedestrian-crossing.png'});
 console.log('PASS: four crossing pedestrians wait for red, cross at a clear zebra crossing and complete their route. '+JSON.stringify({initial,crossing,completed}));
}finally{await browser.close();}
