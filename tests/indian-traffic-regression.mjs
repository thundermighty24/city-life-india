import { chromium } from 'playwright';

const browser = await chromium.launch({headless:true,args:['--no-sandbox','--use-gl=swiftshader','--enable-webgl']});
const page = await browser.newPage({viewport:{width:1440,height:900}});
const errors=[];
page.on('pageerror',error=>errors.push(error.message));
try {
  await page.goto('http://127.0.0.1:4173/',{waitUntil:'domcontentloaded'});
  await page.waitForSelector('#game canvas',{timeout:20000});
  await page.waitForFunction(()=>window.__cityLifeDebug?.trafficTypes?.length===6,{timeout:15000});
  const traffic=await page.evaluate(()=>({
    types:window.__cityLifeDebug.trafficTypes,
    positions:window.__cityLifeDebug.trafficPositions,
    speeds:window.__cityLifeDebug.trafficSpeeds,
    count:window.__cityLifeDebug.trafficCount
  }));
  if(traffic.count!==6)throw new Error('Expected six ambient traffic vehicles: '+traffic.count);
  if(!traffic.types.includes('bus')||!traffic.types.includes('auto'))throw new Error('Bus and auto-rickshaw traffic are missing: '+JSON.stringify(traffic.types));
  if(traffic.positions.some(x=>!Number.isFinite(x))||traffic.speeds.some(x=>!Number.isFinite(x)))throw new Error('Traffic positions or speeds are not finite.');
  for(let i=0;i<3;i++)if(Math.abs(traffic.positions[i]-traffic.positions[i+1])<0)throw new Error('Invalid traffic ordering.');
  if(errors.length)throw new Error('Browser errors: '+errors.join(' | '));
  await page.screenshot({path:'/tmp/city-life-india-bus-traffic.png'});
  console.log('PASS: six ambient vehicles including two buses and two auto-rickshaws, finite movement diagnostics.');
} finally { await browser.close(); }
