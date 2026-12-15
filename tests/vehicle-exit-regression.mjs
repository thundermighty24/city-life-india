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
  await page.waitForFunction(() => !!window.__cityLifeDebug?.resetPlayer, { timeout: 15000 });
  await page.evaluate(() => window.__cityLifeDebug.resetPlayer());
  await page.waitForFunction(() => document.querySelector('#vehicleHint')?.classList.contains('show'), { timeout: 5000 });

  for (let cycle = 1; cycle <= 10; cycle++) {
    await page.keyboard.press('e');
    await page.waitForFunction(() => document.querySelector('#toast')?.textContent.includes('Vehicle entered'), { timeout: 4000 });
    await page.keyboard.press('e');
    await page.waitForFunction(() => document.querySelector('#toast')?.textContent.includes('left the vehicle'), { timeout: 4000 });

    const state = await page.evaluate(() => ({
      position: window.__cityLifeDebug.playerPosition,
      blocked: window.__cityLifeDebug.isBlocked(
        window.__cityLifeDebug.playerPosition.x,
        window.__cityLifeDebug.playerPosition.z,
        0.8
      ),
      height: window.__cityLifeDebug.playerHeight
    }));

    if (state.blocked) throw new Error(`Cycle ${cycle}: player exited inside an obstacle at ${JSON.stringify(state.position)}`);
    if (state.height > 0.05) throw new Error(`Cycle ${cycle}: player exit height was not grounded`);
    if (!Number.isFinite(state.position.x) || !Number.isFinite(state.position.z)) {
      throw new Error(`Cycle ${cycle}: player position became invalid`);
    }
  }

  if (errors.length) throw new Error('Browser errors: ' + errors.join(' | '));
  console.log('PASS: 10 consecutive vehicle enter/exit cycles; player remained grounded and outside blocked areas.');
} finally {
  await browser.close();
}
