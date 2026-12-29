// What run.mjs and inspect.mjs share: the browser, and a page that serves the
// reader with Dart's side replaced by stub.js.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';

const here = path.dirname(fileURLToPath(import.meta.url));

// A phone's pixel ratio. Only the launch flag makes scroll offsets land on
// device pixels, as Android's WebView does; deviceScaleFactor alone does not.
// CHROME_PATH names another Chromium build to run, where Chrome is not installed.
export const launch = () =>
  chromium.launch({
    ...(process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : { channel: 'chrome' }),
    args: ['--force-device-scale-factor=2.625'],
  });

// Runs in the reader and in each chapter: draws Japanese in square.ttf
// (make_font.py), so that a page ends at the same character on every machine.
const font = fs.readFileSync(path.join(here, 'square.ttf')).toString('base64');
const setInSquares = `(() => {
  const bytes = Uint8Array.from(atob('${font}'), (c) => c.charCodeAt(0));
  document.fonts.add(new FontFace('Square', bytes.buffer));
  const sheet = new CSSStyleSheet();
  sheet.replaceSync('html { font-family: "Times New Roman", Square; }');
  document.adoptedStyleSheets = [sheet];
})()`;

// A page of the given size that serves the reader in `viewer` at
// viewer.localhost. p.thrown collects its script errors.
export async function readerPage(browser, viewer, [width, height]) {
  const p = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 2.625 });
  p.thrown = [];
  p.on('pageerror', (e) => p.thrown.push(e.message));
  await p.route('http://viewer.localhost/**', (route) => {
    const file = path.join(viewer, new URL(route.request().url()).pathname);
    return fs.existsSync(file) ? route.fulfill({ path: file }) : route.fulfill({ status: 404 });
  });
  await p.addInitScript({ path: path.join(here, 'stub.js') });
  await p.addInitScript(setInSquares);
  return p;
}
