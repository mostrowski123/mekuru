// Opens one EPUB in the reader's JavaScript, the way run.mjs does, and prints
// what the reader made of it as one JSON object: for a book that "does not
// display correctly", before anyone guesses why.
//
//   node tool/bridge_test/inspect.mjs <book.epub> [options]
//
//   --size WxH          viewport in CSS pixels (412x800)
//   --direction rtl|ltr what Dart sends as the paging direction (rtl)
//   --flow paginated|scrolled                                (paginated)
//   --writing-mode M    Dart's writing mode override; '' is the book's own ('')
//   --two-up N          twoPageMinWidth: two pages side by side from N px wide
//   --goto HREF         show this place before measuring
//   --turns N           next() this many times, a line of the report each (6)
//   --eval JS           also report what this expression gives in the page
//   --out DIR           save a screenshot of the first page and of each turn
//   --logs              include the page's last 60 console lines
//
// CHROME_PATH names another Chromium build to run, as for run.mjs. The book
// can be anywhere; keep one that may not be shared under the ignored example/.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright-core';

const here = path.dirname(fileURLToPath(import.meta.url));
const viewer = path.resolve(here, '../../assets/epub_viewer');
const [file, ...rest] = process.argv.slice(2);
if (!file) {
  console.error('usage: node tool/bridge_test/inspect.mjs <book.epub> [options]');
  process.exit(2);
}
const flags = new Set(['logs']);
const opt = {};
for (let i = 0; i < rest.length; i++) {
  const name = rest[i].replace(/^--/, '');
  opt[name] = flags.has(name) ? true : rest[++i];
}
const [width, height] = (opt.size ?? '412x800').split('x').map(Number);
const turns = Number(opt.turns ?? 6);
const args = [
  '""', JSON.stringify(opt.direction ?? 'rtl'), JSON.stringify(opt.flow ?? 'paginated'), 'false', '"18"',
  '"#000000"', 'null', '28', '28', JSON.stringify(opt['writing-mode'] ?? ''), '"book"', '1', 'null',
  ...(opt['two-up'] ? [opt['two-up']] : []),
].join(', ');

// The same browser, routes and stub as run.mjs: change both.
const browser = await chromium.launch({
  ...(process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : { channel: 'chrome' }),
  args: ['--force-device-scale-factor=2.625'],
});
const page = await browser.newPage({ viewport: { width, height }, deviceScaleFactor: 2.625 });
const thrown = [];
const lines = [];
page.on('pageerror', (e) => thrown.push(e.message));
page.on('console', (m) => lines.push(`${m.type()}: ${m.text()}`.slice(0, 300)));
await page.route('http://viewer.localhost/**', (route) => {
  const asset = path.join(viewer, new URL(route.request().url()).pathname);
  return fs.existsSync(asset) ? route.fulfill({ path: asset }) : route.fulfill({ status: 404 });
});
await page.addInitScript({ path: path.join(here, 'stub.js') });

const names = (from = 0) => page.evaluate((f) => window.__calls.slice(f).map((c) => c.name), from);
// Waits for a pageChars call past index `from`; false when none comes.
const shown = (from, timeout) =>
  page.waitForFunction(`window.__calls.slice(${from}).some((c) => c.name === 'pageChars')`, null, { timeout })
    .then(() => true, () => false);
const shot = async (name) => {
  if (!opt.out) return;
  fs.mkdirSync(opt.out, { recursive: true });
  await page.screenshot({ path: path.join(opt.out, `${name}.png`) });
};

// What the reader holds once a page is on screen. Runs in the page.
function probe() {
  const attempt = (f) => { try { return f(); } catch (e) { return `threw ${e.message}`; } };
  const box = (el) => { const r = el.getBoundingClientRect(); return [r.left, r.top, r.width, r.height].map(Math.round); };
  const style = (el) => {
    const s = getComputedStyle(el);
    return { writingMode: s.writingMode, margin: s.margin, padding: s.padding, maxWidth: s.maxWidth,
      maxHeight: s.maxHeight, fontSize: s.fontSize };
  };
  const out = {};
  const meta = book.packaging.metadata;
  out.book = { language: meta.language, direction: meta.direction, layout: meta.layout,
    navPath: book.packaging.navPath, ncxPath: book.packaging.ncxPath, spine: book.spine.length };

  const toc = [];
  (function walk(items) { items.forEach((i) => { toc.push(i); walk(i.subitems || []); }); })(book.navigation.toc);
  out.toc = toc.map((i) => ({ label: i.label.trim(), href: i.href, found: attempt(() => !!book.spine.get(i.href)) }));

  // Manifest files the zip has under no name, or only under another
  // Unicode normal form of their name.
  const zipNames = new Set(Object.keys(book.archive.zip.files));
  const nfc = new Map([...zipNames].map((n) => [n.normalize('NFC'), n]));
  out.zip = { entries: zipNames.size, notNfc: [...zipNames].filter((n) => n !== n.normalize('NFC')), missing: [] };
  Object.values(book.packaging.manifest).forEach((item) => {
    const name = attempt(() => decodeURIComponent(book.resolve(item.href).replace(/^\//, '')));
    if (zipNames.has(name)) return;
    out.zip.missing.push({ href: item.href, zipHasOtherForm: nfc.get(name.normalize('NFC')) ?? null });
  });

  const contents = rendition.getContents()[0];
  const doc = contents.document;
  const layout = rendition._layout;
  const container = rendition.manager.container;
  out.section = {
    index: contents.sectionIndex,
    html: { ...style(doc.documentElement), box: box(doc.documentElement),
      lang: doc.documentElement.getAttribute('lang'), xmlLang: doc.documentElement.getAttribute('xml:lang') },
    body: { ...style(doc.body), box: box(doc.body) },
    iframe: box(doc.defaultView.frameElement),
    isJapanese: doc.body.matches(':lang(ja)'),
    // Each picture's box in the page, and its own size: 0 x 0 did not load.
    images: [...doc.images].map((i) => ({ src: i.getAttribute('src'), box: box(i), natural: [i.naturalWidth, i.naturalHeight] })),
  };
  out.layout = { name: layout.name, width: layout.width, height: layout.height, pageWidth: layout.pageWidth,
    delta: layout.delta, divisor: layout.divisor, axis: rendition.manager.settings.axis,
    direction: rendition.manager.settings.direction, flow: rendition.manager.settings.flow };
  out.container = { scroll: [container.scrollLeft, container.scrollTop],
    scrollSize: [container.scrollWidth, container.scrollHeight], size: [container.clientWidth, container.clientHeight] };
  return out;
}

// Where the reader says it is. Runs in the page.
function place() {
  const at = rendition.currentLocation();
  const container = rendition.manager.container;
  if (!at || !at.start) return null;
  return { section: at.start.index, href: at.start.href, pages: `${at.start.displayed.page}-${at.end.displayed.page}`,
    of: at.start.displayed.total, scroll: [Math.round(container.scrollLeft), Math.round(container.scrollTop)] };
}

const report = { file, loadBook: args, viewport: [width, height] };
try {
  await page.goto('http://viewer.localhost/reader.html');
  await page.waitForFunction(`window.__calls.some((c) => c.name === 'readyToLoad')`);
  const bytes = fs.readFileSync(file);
  const started = Date.now();
  // In chunks of 3 MiB, as bridge_transfer.dart sends a book.
  await page.evaluate(`beginEpubTransfer(${bytes.length})`);
  for (let at = 0; at < bytes.length; at += 3 * 1024 * 1024) {
    await page.evaluate(`appendEpubChunk('${bytes.subarray(at, at + 3 * 1024 * 1024).toString('base64')}')`);
  }
  await page.evaluate(`loadBook(${args})`);
  report.opened = await shown(0, 60000);
  report.openedMs = Date.now() - started;
  if (report.opened && opt.goto) {
    const from = (await names()).length;
    await page.evaluate(`toCfi(${JSON.stringify(opt.goto)})`);
    report.gotoShown = await shown(from, 15000);
  }
  if (report.opened) {
    Object.assign(report, await page.evaluate(probe));
    report.place = await page.evaluate(place);
    if (opt.eval) report.eval = await page.evaluate(opt.eval).catch((e) => `threw ${e.message.split('\n')[0]}`);
    await shot('page-0');
    report.turns = [];
    for (let i = 1; i <= turns; i++) {
      const from = (await names()).length;
      await page.evaluate('next()');
      const turned = await shown(from, 8000);
      await new Promise((resolve) => setTimeout(resolve, 300));
      report.turns.push({ turned, ...(await page.evaluate(place)) });
      await shot(`page-${i}`);
    }
  } else {
    report.calls = await names();
  }
} catch (e) {
  report.failed = e.message.split('\n')[0];
} finally {
  report.thrown = thrown;
  report.consoleErrors = lines.filter((l) => l.startsWith('error')).slice(-20);
  if (opt.logs) report.logs = lines.slice(-60);
  await browser.close();
}
console.log(JSON.stringify(report, null, 1));
