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
  await page.waitForFunction(() => window.__cityLifeDebug?.playerAnimatedLimbCount === 4, { timeout: 15000 });

  const character = await page.evaluate(() => ({
    parts: window.__cityLifeDebug.playerPartCount,
    animatedLimbs: window.__cityLifeDebug.playerAnimatedLimbCount,
    position: window.__cityLifeDebug.playerPosition,
    height: window.__cityLifeDebug.playerHeight
  }));

  if (character.parts < 18) throw new Error('Expected detailed player model with at least 18 visible parts: ' + character.parts);
  if (character.animatedLimbs !== 4) throw new Error('Expected two animated arms and two animated legs: ' + character.animatedLimbs);
  if (character.height > 0.05 || !Number.isFinite(character.position.x) || !Number.isFinite(character.position.z)) {
    throw new Error('Player spawn position or grounding is invalid: ' + JSON.stringify(character));
  }

  await page.keyboard.down('w');
  await page.waitForTimeout(450);
  await page.keyboard.up('w');
  const moved = await page.evaluate(() => window.__cityLifeDebug.playerPosition);
  if (Math.hypot(moved.x-character.position.x,moved.z-character.position.z) < 0.3) {
    throw new Error('Character movement stopped after model upgrade.');
  }

  if (errors.length) throw new Error('Browser errors: ' + errors.join(' | '));
  await page.screenshot({ path: '/tmp/city-life-india-character.png' });
  console.log('PASS: detailed character parts, four animated limbs, grounded spawn and movement.');
} finally {
  await browser.close();
}
