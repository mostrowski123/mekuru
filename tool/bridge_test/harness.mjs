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
  return p;
}
