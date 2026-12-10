// Captures the README screenshots at 2x from the demo build.
//
// 1. firebase emulators:start --project demo-local-bazaar
// 2. (cd tool/seed && npm install && npm run seed)
// 3. flutter build web --release --dart-define=USE_FIREBASE_EMULATOR=true
//    then serve build/web, for example: (cd build/web && python3 -m http.server 8602)
// 4. (cd tool/screenshots && npm install && npx playwright install chromium && npm run capture)
//
// APP_URL       where the demo build is served (default http://localhost:8602/)
// OUT_DIR       output folder (default ../../docs/screenshots)
// FIREBASE_JS_DIR  optional: a local `firebase` npm package folder to serve the
//               Firebase JS SDK from, for machines that cannot reach gstatic.com.

import { chromium } from 'playwright';
import { mkdirSync } from 'node:fs';
import { resolve } from 'node:path';

const APP_URL = process.env.APP_URL ?? 'http://localhost:8602/';
const OUT = resolve(process.env.OUT_DIR ?? new URL('../../docs/screenshots', import.meta.url).pathname);
const FIREBASE_JS_DIR = process.env.FIREBASE_JS_DIR;
const RIDER = { email: 'rider@example.com', password: 'demo1234' };
const JAIPUR = { latitude: 26.9124, longitude: 75.7466 };

mkdirSync(OUT, { recursive: true });
const browser = await chromium.launch();

async function session({ scheme = 'light', width = 390, height = 844 } = {}) {
  const context = await browser.newContext({
    viewport: { width, height },
    deviceScaleFactor: 2,
    colorScheme: scheme,
    geolocation: JAIPUR,
    permissions: ['geolocation'],
  });
  if (FIREBASE_JS_DIR) {
    await context.route(/www\.gstatic\.com\/firebasejs\/[^/]+\/(firebase-[a-z-]+\.js)/, (route) => {
      const file = route.request().url().match(/(firebase-[a-z-]+\.js)/)[1];
      route.fulfill({ path: `${FIREBASE_JS_DIR}/${file}`, contentType: 'application/javascript' });
    });
  }
  const page = await context.newPage();
  await page.goto(APP_URL);
  await page.waitForTimeout(6000);
  // Hide the Firebase SDK's "running in emulator mode" strip: it is not part of the app.
  await page.addStyleTag({ content: '.firebase-emulator-warning{display:none!important}' });
  // Flutter web draws to a canvas; turning on its accessibility tree gives
  // Playwright real buttons and inputs to work with.
  await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  await page.waitForTimeout(800);
  return { context, page };
}

async function shot(page, name) {
  await page.mouse.move(1, 1);
  await page.waitForTimeout(700);
  await page.screenshot({ path: `${OUT}/${name}.jpg`, type: 'jpeg', quality: 82 });
  console.log('saved', name);
}

async function typeInto(page, label, value) {
  // Flutter re-creates its hidden text inputs on focus, so focus first and
  // type key by key; a plain fill() can land on a stale element.
  for (let attempt = 0; attempt < 3; attempt++) {
    const input = page.locator(`input[aria-label="${label}"]`);
    await input.click();
    await page.waitForTimeout(300);
    await page.keyboard.press('ControlOrMeta+a');
    await page.keyboard.type(value, { delay: 20 });
    await page.waitForTimeout(300);
    const now = await page.locator(`input[aria-label="${label}"]`).inputValue().catch(() => '');
    if (now === value) return;
  }
  throw new Error(`could not type into ${label}`);
}

async function signIn(page) {
  await typeInto(page, 'Email', RIDER.email);
  await typeInto(page, 'Password', RIDER.password);
  await page.getByRole('button', { name: 'Sign in', exact: true }).click();
  await page.waitForTimeout(5000);
}

async function tour(page, suffix, { signInShot = true, apply = false } = {}) {
  if (signInShot) await shot(page, `sign-in${suffix}`);
  if (apply) {
    await page.getByRole('button', { name: /Apply to deliver/ }).click();
    await page.waitForTimeout(2000);
    await shot(page, `apply${suffix}`);
    await page.goBack();
    await page.waitForTimeout(2000);
    await page.evaluate(() => document.querySelector('flt-semantics-placeholder')?.click());
  }
  await signIn(page);
  await shot(page, `deliveries${suffix}`);
  await page.getByRole('button', { name: /Picked Up/ }).click();
  await page.waitForTimeout(2500);
  await shot(page, `delivery-details${suffix}`);
  await page.goBack();
  await page.waitForTimeout(1500);
  await page.getByRole('button', { name: /Earnings/ }).click();
  await page.waitForTimeout(2000);
  await shot(page, `earnings${suffix}`);
  await page.getByRole('button', { name: /Profile/ }).click();
  await page.waitForTimeout(2000);
  await shot(page, `profile${suffix}`);
}

for (const [scheme, suffix, opts] of [
  ['light', '', { apply: true }],
  ['dark', '-dark', {}],
]) {
  const { context, page } = await session({ scheme });
  await tour(page, suffix, opts);
  await context.close();
}

const { context, page } = await session({ width: 1280, height: 800 });
await shot(page, 'desktop-sign-in');
await signIn(page);
await shot(page, 'desktop-deliveries');
await page.getByRole('button', { name: /Earnings/ }).click();
await page.waitForTimeout(2000);
await shot(page, 'desktop-earnings');
await context.close();

await browser.close();
