import { chromium } from 'playwright';

const browser=await chromium.launch({headless:true,args:['--no-sandbox','--use-gl=swiftshader','--enable-webgl']});
const page=await browser.newPage({viewport:{width:1440,height:900}});
const errors=[];
page.on('pageerror',e=>errors.push(e.message));
try{
 await page.goto('http://127.0.0.1:4173/',{waitUntil:'domcontentloaded'});
 await page.waitForSelector('#game canvas',{timeout:20000});
 await page.waitForFunction(()=>window.__cityLifeDebug?.residentialDetailCount>0,{timeout:15000});
 const details=await page.evaluate(()=>({
  buildings:window.__cityLifeDebug.obstacleCount,
  blocks:window.__cityLifeDebug.residentialDetailCount,
  balconies:window.__cityLifeDebug.balconyCount,
  rooftopTanks:window.__cityLifeDebug.rooftopWaterTankCount,
  entrances:window.__cityLifeDebug.residentialEntranceCount,
  canvasCount:document.querySelectorAll('#game canvas').length
 }));
 if(details.blocks!==details.buildings)throw new Error('Every residential block should have facade details: '+JSON.stringify(details));
 if(details.entrances!==details.buildings)throw new Error('Every residential block should have an entrance: '+JSON.stringify(details));
 if(details.balconies<10)throw new Error('Expected multiple balcony levels across the neighbourhood: '+details.balconies);
 if(details.rooftopTanks<3)throw new Error('Expected rooftop water tanks on selected buildings: '+details.rooftopTanks);
 if(details.canvasCount!==1)throw new Error('Game renderer did not initialize exactly once.');
 if(errors.length)throw new Error('Browser errors: '+errors.join(' | '));
 await page.screenshot({path:'/tmp/city-life-india-residential-details.png'});
 console.log('PASS: '+JSON.stringify(details));
}finally{await browser.close();}
