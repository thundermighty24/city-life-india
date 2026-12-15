import { chromium } from 'playwright';

const browser = await chromium.launch({
  headless: true,
  args: ['--no-sandbox', '--use-gl=swiftshader', '--enable-webgl']
});
const page = await browser.newPage({ viewport: { width: 1440, height: 900 } });
const errors = [];
page.on('pageerror', error => errors.push(error.message));

try {
  await page.goto('http://127.0.0.1:4173/', { waitUntil: 'domcontentloaded' });
  await page.waitForSelector('#game canvas', { timeout: 20000 });
  await page.waitForFunction(() => window.__cityLifeDebug?.coastalPalmCount === 9, { timeout: 15000 });

  const cityDetails = await page.evaluate(() => ({
    palms: window.__cityLifeDebug.coastalPalmCount,
    shopfronts: window.__cityLifeDebug.marketShopfrontCount,
    names: window.__cityLifeDebug.marketShopNames,
    canvasCount: document.querySelectorAll('#game canvas').length
  }));

  if (cityDetails.palms !== 9) throw new Error('Expected 9 waterfront coconut palms: ' + cityDetails.palms);
  if (cityDetails.shopfronts !== 7) throw new Error('Expected 7 detailed market shopfronts: ' + cityDetails.shopfronts);
  if (cityDetails.names.length !== 7 || cityDetails.names.some(name => !name || name.length < 4)) {
    throw new Error('Market signage labels are missing or invalid: ' + JSON.stringify(cityDetails.names));
  }
  if (cityDetails.canvasCount !== 1) throw new Error('Game canvas did not initialize exactly once.');
  if (errors.length) throw new Error('Browser errors: ' + errors.join(' | '));

  await page.screenshot({ path: '/tmp/city-life-india-coastal-market.png' });
  console.log('PASS: 9 coastal coconut palms, 7 named market shopfronts, signage textures and game canvas.');
} finally {
  await browser.close();
}
