// Runs the EPUB reader's JavaScript (assets/epub_viewer, unmodified) in
// headless desktop Chrome with Dart's side replaced by stub.js, feeds it
// book.epub through the calls custom_epub_viewer.dart makes, and checks the
// handler calls Dart receives. Prints each check and exits 1 if one fails.
//
//   node tool/bridge_test/run.mjs [viewer-dir]
//
// viewer-dir defaults to assets/epub_viewer. Point it at a copy with an
// older reader_bridge.js to replay a past bug; the Dart side (handler
// names, the bridge functions it calls) is always read from this checkout.
// The first checks run in order on one page, each starting where the last ended.
// The others open pages of their own, and run a few at a time.
// Chrome only: WKWebView (iOS) is not covered.
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { errors } from 'playwright-core';
import { launch, readerPage } from './harness.mjs';

const started = Date.now();
const here = path.dirname(fileURLToPath(import.meta.url));
const repo = path.resolve(here, '../..');
const viewer = path.resolve(process.argv[2] ?? path.join(repo, 'assets/epub_viewer'));
const dart = (file) =>
  fs.readFileSync(path.join(repo, 'lib/features/reader/presentation/widgets', file), 'utf8');
const matches = (text, re) => new Set([...text.matchAll(re)].map((m) => m[1] ?? m[2]));
const registered = matches(dart('custom_epub_viewer.dart'), /handlerName: '(\w+)'/g);
// Each JS call Dart makes is a string literal that starts with the function
// ('next()', 'loadBook(', ...), or a chunk function passed as append:.
const dartCalls = matches(
  ['custom_epub_viewer.dart', 'custom_epub_controller.dart', 'bridge_transfer.dart'].map(dart).join(),
  /'([a-z]\w*)\(|append: '(\w+)'/g,
);

const browser = await launch();
let page = await readerPage(browser, viewer, [412, 800]);
const pageErrors = page.thrown;

// Before the first page load there is no stub yet, and so no calls.
const mark = () => page.evaluate(() => window.__calls?.length ?? 0);
const calls = (from) => page.evaluate((f) => (window.__calls ?? []).slice(f), from);
const seq = (list) => list.map((c) => c.name).join(' ');
const argOf = (list, name) => list.find((c) => c.name === name)?.args[0];
function expect(ok, problem) {
  if (!ok) throw new Error(problem);
}

// Waits for a call since index `from` for which `test` (page-side source
// over `c`, a recorded call) holds.
async function until(from, test, timeout = 5000, problem = `no call where ${test}`) {
  try {
    await page.waitForFunction(`window.__calls.slice(${from}).some((c) => ${test})`, null, { timeout });
  } catch (e) {
    if (e instanceof errors.TimeoutError) throw new Error(`${problem} (waited ${timeout} ms)`);
    throw e;
  }
}

// Nothing tells that a re-layout is over, so the checks that a re-layout
// sends no pageChars wait for 500 ms without any call after its relocated.
async function quiet(ms = 500) {
  let n = await mark();
  let since = Date.now();
  const cap = since + 10000;
  while (Date.now() - since < ms && Date.now() < cap) {
    await new Promise((resolve) => setTimeout(resolve, 50));
    const m = await mark();
    if (m !== n) [n, since] = [m, Date.now()];
  }
}

function expectLocation(loc, label) {
  expect(
    /^epubcfi\(/.test(loc?.startCfi) && /^epubcfi\(/.test(loc?.endCfi),
    `${label}: relocated has no CFIs: ${JSON.stringify(loc)}`,
  );
  expect(
    typeof loc.progress === 'number' && loc.progress >= 0 && loc.progress <= 1,
    `${label}: relocated progress is ${loc.progress}`,
  );
}

// A page of its own with `file` from this folder opened by loadBook(args),
// after running `before` there. Resolves once it has shown a page; p.thrown
// collects its script errors.
async function openBook(file, args, size = [412, 800], before = null) {
  const p = await readerPage(browser, viewer, size);
  await p.goto('http://viewer.localhost/reader.html');
  await p.waitForFunction(`window.__calls.some((c) => c.name === 'readyToLoad')`);
  const bytes = fs.readFileSync(path.join(here, file));
  await p.evaluate(`beginEpubTransfer(${bytes.length}); appendEpubChunk('${bytes.toString('base64')}')`);
  if (before) await p.evaluate(before);
  await p.evaluate(`loadBook(${args})`);
  await p.waitForFunction(`window.__calls.some((c) => c.name === 'relocated')`, null, { timeout: 8000 });
  return p;
}

// Waits on page p until no call has come for 500 ms.
async function settle(p) {
  for (let n = -1, m = 0; n !== m; ) {
    [n, m] = [m, await p.evaluate(() => window.__calls.length)];
    if (n !== m) await new Promise((resolve) => setTimeout(resolve, 500));
  }
}

// The last location page p reported.
const lastRelocated = (p) =>
  p.evaluate(() => window.__calls.filter((c) => c.name === 'relocated').at(-1).args[0]);

// Runs `js` (a page turn or a jump) on page p, waits for its pageChars and
// then for 300 ms without a call, and returns the calls it sent. A page with no
// characters, or none that scroll view has not counted yet, sends no pageChars:
// it is told by its `relocated`.
async function turned(p, js, told = 'pageChars') {
  const start = await p.evaluate(() => window.__calls.length);
  await p.evaluate(js);
  await p.waitForFunction(`window.__calls.slice(${start}).some((c) => c.name === '${told}')`, null, { timeout: 5000 })
    .catch(() => { throw new Error(`${js} showed no page`); });
  for (let n = -1, m = 0; n !== m; ) {
    [n, m] = [m, await p.evaluate(() => window.__calls.length)];
    if (n !== m) await new Promise((resolve) => setTimeout(resolve, 300));
  }
  return p.evaluate((f) => window.__calls.slice(f), start);
}

// Where the first character of the first `selector` element of the section
// on page p is in the window, and whether all of it is on screen.
function firstCharShown(p, selector) {
  return p.evaluate((selector) => {
    const doc = rendition.getContents()[0].document;
    const text = doc.querySelector(selector).firstChild;
    const r = doc.createRange();
    r.setStart(text, 0);
    r.setEnd(text, 1);
    const char = r.getBoundingClientRect();
    const frame = doc.defaultView.frameElement.getBoundingClientRect();
    const [x, y] = [frame.left + char.left, frame.top + char.top];
    return { x, y, shown: x >= 0 && x + char.width <= innerWidth && y >= 0 && y + char.height <= innerHeight };
  }, selector);
}

// Turns page p through chapter 1 with next() until another chapter shows.
// Returns the page each turn started on, and the chapter's page count.
async function chapterStarts(p) {
  const where = () => p.evaluate(() => {
    const { start } = rendition.currentLocation();
    return [start.index, start.displayed.page, start.displayed.total];
  });
  let [index, page, total] = await where();
  const shown = [];
  while (index === 0 && shown.length <= total) {
    shown.push(page);
    await turned(p, 'next()');
    [index, page] = await where();
  }
  return [shown, total];
}

// The layouts a book is opened in: flow, two pages side by side, page size.
const layouts = [
  ['paginated', false, [412, 800]],
  ['paginated', true, [900, 600]],
  ['scrolled', false, [412, 800]],
];

// Expects next() to have shown every page of chapter 1 on page p, or the
// first of every pair when two pages are side by side.
async function expectEveryPageShown(p, twoPage, label) {
  const [shown, total] = await chapterStarts(p);
  const step = twoPage ? 2 : 1;
  const all = Array.from({ length: Math.ceil(total / step) }, (_, i) => 1 + i * step).join();
  expect(total >= 2 && shown.join() === all, `${label}: chapter 1 showed pages ${shown.join()} of ${total}`);
}

// Highlights the first eight characters of the last paragraph of each chapter
// on page p, and returns the highlights' CFIs.
const highlightLastParagraphs = (p) => p.evaluate(async () => {
  await book.ready;
  return Promise.all(book.spine.spineItems.map(async (item) => {
    const doc = await book.load(item.url);
    const text = [...doc.querySelectorAll('p')].at(-1).firstChild;
    const range = doc.createRange();
    range.setStart(text, 0);
    range.setEnd(text, 8);
    const cfi = item.cfiFromRange(range);
    addHighlight(cfi, '#FFEB3B', '0.4', range.toString());
    return cfi;
  }));
});

// Runs in the page: how far the one highlight of the chapter on screen is
// drawn from its text ([dx, dy, dw, dh] in CSS pixels), or null when it is on
// it.
function marksOff() {
  const boxes = [];
  rendition.views().forEach((view) => {
    if (!view.contents) return;
    const frame = view.iframe.getBoundingClientRect();
    for (const [cfi, { mark }] of Object.entries(view.highlights || {})) {
      const text = view.contents.range(cfi, undefined, mark.data.text).getBoundingClientRect();
      const box = mark.element.getBoundingClientRect();
      boxes.push([
        Math.round(box.left - text.left - frame.left),
        Math.round(box.top - text.top - frame.top),
        Math.round(box.width - text.width),
        Math.round(box.height - text.height),
      ]);
    }
  });
  const onText = boxes.length === 1 && boxes[0].every((d) => Math.abs(d) <= 1);
  return onText ? null : JSON.stringify(boxes);
}

// Source that runs `js` on `doc`, the chapter on screen.
const inChapter = (js) => `(() => { const doc = rendition.getContents()[0].document; ${js} })()`;

// A picture and a font that come 400 ms after the chapter asks for them
// (serveLate()), and move its text then. The font's lines are far apart, so
// they differ from those of any font on this computer.
const latePicture = `const i = doc.createElement('img'); i.src = 'http://viewer.localhost/late/i.svg'; doc.querySelector('p').append(i);`;
const lateFont = `const s = doc.createElement('style'); s.textContent =
  '@font-face { font-family: Late; ascent-override: 180%; src: url(http://viewer.localhost/late/f.otf); } p { font-family: Late, "Times New Roman", Square; }';
  doc.head.append(s);`;
const serveLate = (p) => p.route('http://viewer.localhost/late/*', async (route) => {
  await new Promise((resolve) => setTimeout(resolve, 400));
  await route.fulfill(route.request().url().endsWith('.otf')
    ? { path: path.join(repo, 'assets/fonts/NotoSansJP-Bold.otf') }
    : { contentType: 'image/svg+xml', body: '<svg xmlns="http://www.w3.org/2000/svg" width="300" height="300"><rect width="300" height="300"/></svg>' });
});

// Runs in the page: the characters of the chapter's text on screen, by their
// number in it, how many it has, and the number of the one at the reader's
// place. Furigana doesn't count.
function charsShown() {
  const doc = rendition.getContents()[0].document;
  const frame = doc.defaultView.frameElement.getBoundingClientRect();
  const box = rendition.manager.container.getBoundingClientRect();
  const place = new ePub.CFI(rendition.place).toRange(doc);
  const shown = [];
  let total = 0;
  let placeAt = 0;
  for (const node of _textNodes(doc)) {
    if (place.comparePoint(node, 0) < 0) placeAt = total + (node === place.startContainer ? place.startOffset : node.length);
    for (let i = 0; i < node.length; i++) {
      const range = doc.createRange();
      range.setStart(node, i);
      range.setEnd(node, i + 1);
      const r = range.getBoundingClientRect();
      const [x, y] = [frame.left + (r.left + r.right) / 2, frame.top + (r.top + r.bottom) / 2];
      if (x > box.left && x < box.right && y > box.top && y < box.bottom) shown.push(total + i);
    }
    total += node.length;
  }
  return { shown, total, placeAt };
}

// Runs in the page: which of the chapter's pictures are on screen, by their
// number.
function picturesShown() {
  const doc = rendition.getContents()[0].document;
  const frame = doc.defaultView.frameElement.getBoundingClientRect();
  const box = rendition.manager.container.getBoundingClientRect();
  return [...doc.images].map((picture, i) => {
    const r = picture.getBoundingClientRect();
    const [x, y] = [frame.left + (r.left + r.right) / 2, frame.top + (r.top + r.bottom) / 2];
    return x > box.left && x < box.right && y > box.top && y < box.bottom ? i : null;
  }).filter((i) => i !== null);
}

// illustrated.epub opened at [picture], one of the four in its first chapter: the
// second and the third are in a row, and the last ends the chapter. see() says
// what is on the page, and check() notes in [wrong] what is not [right].
async function openPicture(picture, mode, furigana, wrong, before = null) {
  const place = `epubcfi(/6/2!/4/${[12, 22, 24, 34][picture]}/2)`;
  const p = await openBook('illustrated.epub',
    `"${place}", "${mode === 'vertical-rl' ? 'rtl' : 'ltr'}", "paginated", false, "20", "#000000", {"body, body :not(rt)":{"line-height":"1.2 !important"}}, 28, 28, "${mode}", "${furigana}", 1, null, 600`,
    undefined, before);
  const see = async () => {
    const { shown, placeAt } = await p.evaluate(charsShown);
    const section = await p.evaluate(() => rendition.getContents()[0].sectionIndex);
    return { shown, placeAt, is: section ? 'chapter two' : (await p.evaluate(picturesShown)).join() || `${shown[0]} to ${shown.at(-1)}` };
  };
  const check = (when, is, right) => {
    if (!right) wrong.push(`${mode}, picture ${picture}, ${when}: shows ${is}`);
  };
  const isPicture = async (when) => {
    const { is } = await see();
    check(when, is, is === `${picture}`);
  };
  return { p, picture, place, see, check, isPicture };
}

// Turns on from the page of openPicture() and back to it, and back from it: the
// very next and the very last character are beside it.
async function turnFromPicture({ p, picture, place, see, check, isPicture }) {
  const { placeAt: at } = await see(); // how many characters come before it
  await turned(p, 'next()', 'relocated');
  const on = await see();
  check('next()', on.is, [on.shown[0] === at, on.is === '2', on.shown[0] === at, on.is === 'chapter two'][picture]);
  await turned(p, 'previous()', 'relocated');
  await isPicture('next() and previous()');
  const { startCfi } = await lastRelocated(p);
  check('next() and previous()', `at ${startCfi}`, startCfi === place);
  await turned(p, 'previous()', 'relocated');
  const back = await see();
  check('previous()', back.is, picture === 2 ? back.is === '1' : back.shown.at(-1) === at - 1);
  expect(p.thrown.length === 0, `the page threw ${p.thrown.join(' | ')}`);
}

// Source to run before loadBook(): holds the answers with the furigana back.
// `await __release(ms, keep, had)` gives all but the last [keep], [ms] apart, and
// says how many. They have no furigana, as without a tokenizer, when [had] is
// false.
const holdFurigana = `(() => {
  const call = window.flutter_inappwebview.callHandler;
  const held = [];
  window.flutter_inappwebview.callHandler = function (name) {
    const reply = call.apply(this, arguments);
    return name !== 'generateFurigana' ? reply : new Promise((resolve) => held.push((had) => resolve(had ? reply : null)));
  };
  window.__release = async (ms, keep = 0, had = true) => {
    let n = 0;
    for (; held.length > keep; n++) {
      held.shift()(had);
      await new Promise((resolve) => setTimeout(resolve, ms));
    }
    return n;
  };
})()`;

let firstPage; // the relocation the book opened on

const inOrder = [
  ['a book loads', async (from) => {
    await page.goto('http://viewer.localhost/reader.html');
    await until(from, `c.name === 'readyToLoad'`);
    const bytes = fs.readFileSync(path.join(here, 'book.epub'));
    if (await page.evaluate(() => typeof beginEpubTransfer === 'function')) {
      await page.evaluate(`beginEpubTransfer(${bytes.length})`);
      // Dart sends 3 MiB chunks; 999 bytes (also a multiple of 3, so each
      // chunk decodes alone) makes this book arrive in three.
      for (let i = 0; i < bytes.length; i += 999) {
        await page.evaluate(`appendEpubChunk('${bytes.subarray(i, i + 999).toString('base64')}')`);
      }
      await page.evaluate('loadBook("", "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null)');
    } else {
      // Bridges before the chunked transfer took the bytes as loadBook's
      // first argument, and 'off' was the mode that generates no furigana.
      await page.evaluate(`loadBook([${[...bytes]}], "", "rtl", "paginated", false, "18", "#000000", null, 28, 28, false, "off", 1)`);
    }
    await page.evaluate('setBodyBackground("#ffffff")');
    await until(from, `c.name === 'locationsReady'`, 15000);
    await until(from, `c.name === 'pageChars'`, 15000);
    const got = await calls(from);
    firstPage = argOf(got, 'relocated');
    const names = got.map((c) => c.name);
    expect(names[0] === 'readyToLoad', 'readyToLoad is not the first call');
    for (const name of ['chapters', 'loaded', 'relocated', 'pageChars', 'locationsReady']) {
      const n = names.filter((x) => x === name).length;
      expect(n === 1, `${name} sent ${n} times, expected once`);
    }
    expect(names.indexOf('loaded') < names.indexOf('relocated'), 'relocated came before loaded');
    expect(names[names.indexOf('relocated') + 1] === 'pageChars', 'pageChars does not follow relocated');
    expectLocation(firstPage, 'load');
    const chars = argOf(got, 'pageChars');
    expect(chars.count > 0 && chars.pageKey === firstPage.startCfi, `pageChars ${JSON.stringify(chars)}`);
    const titles = argOf(got, 'chapters')?.map((c) => c.title).join();
    expect(titles === '第一章,第二章', `chapters are ${titles}`);
    // Dart saves this string as the book's locations.json.
    const saved = JSON.parse(argOf(got, 'locationsReady') ?? 'null');
    expect(
      Array.isArray(saved) && saved.length > 0 && saved.every((cfi) => cfi.startsWith('epubcfi(')),
      'locationsReady carries no locations to save',
    );
  }],

  ['next() and previous() send relocated, then pageChars', async () => {
    const turn = async (js) => {
      const at = await mark();
      await page.evaluate(js);
      await until(at, `c.name === 'pageChars'`);
      const got = await calls(at);
      expect(seq(got) === 'relocated pageChars', `${js} sent ${seq(got)}`);
      const [loc, chars] = got.map((c) => c.args[0]);
      expectLocation(loc, js);
      expect(chars.count > 0 && chars.pageKey === loc.startCfi, `${js}: pageChars ${JSON.stringify(chars)}`);
      return loc;
    };
    const forward = await turn('next()');
    const back = await turn('previous()');
    expect(forward.startCfi !== firstPage.startCfi, 'next() stayed on the first page');
    expect(forward.progress > firstPage.progress, `next() progress ${forward.progress} is not past ${firstPage.progress}`);
    expect(back.startCfi === firstPage.startCfi, `previous() went to ${back.startCfi}, not back to the first page`);
  }],

  ...[['setFontSize', 'setFontSize("24")'], ['setMargins', 'setMargins(40, 40)']].map(([label, js]) => [
    `${label} re-lays out the page and sends no pageChars`,
    async (from) => {
      await page.evaluate(js);
      await until(from, `c.name === 'relocated'`);
      await quiet();
      const got = await calls(from);
      expect(!got.some((c) => c.name === 'pageChars'), `${label} sent pageChars: a re-layout counted as reading`);
      const loc = got.filter((c) => c.name === 'relocated').at(-1).args[0];
      expect(loc.startCfi === firstPage.startCfi, `${label} moved the reader to ${loc.startCfi}`);
    },
  ]),

  ['searchBook sends a progress call per chapter, then done', async (from) => {
    await page.evaluate('searchBook(1, "猫")');
    await until(from, `c.name === 'searchProgress' && c.args[0].done`);
    const got = (await calls(from)).filter((c) => c.name === 'searchProgress').map((c) => c.args[0]);
    const done = got.pop();
    expect(got.concat(done).every((p) => p.id === 1), 'a searchProgress call for another search');
    const steps = got.map((p) => `${p.searched}/${p.total}`).join();
    expect(steps === '1/2,2/2', `progress went ${steps}, expected 1/2,2/2`);
    const hits = got.flatMap((p) => p.hits);
    // make_epub.py: 猫 appears four times per paragraph, 6 + 2 paragraphs.
    expect(hits.length === 32, `${hits.length} hits, expected 32`);
    expect(
      hits.every((h) => /^epubcfi\(/.test(h.cfi) && h.match === '猫' && typeof h.before === 'string' && typeof h.after === 'string'),
      'a hit without its cfi, before, match and after',
    );
    expect(got.every((p) => JSON.parse(p.toc).spine === p.searched - 1), 'a toc placement names another chapter');
    expect(done.done === true && done.capped === false, `the last call is ${JSON.stringify(done)}`);
  }],

  ['setFuriganaMode asks generateFurigana, then sends furiganaApplied', async (from) => {
    await page.evaluate('setFuriganaMode("all")');
    await until(from, `c.name === 'furiganaApplied'`);
    const got = await calls(from);
    const names = got.map((c) => c.name);
    expect(names.indexOf('generateFurigana') !== -1, 'generateFurigana was not asked');
    expect(names.indexOf('generateFurigana') < names.indexOf('furiganaApplied'), 'furiganaApplied came first');
    const texts = argOf(got, 'generateFurigana');
    expect(texts.length > 0 && texts.every((t) => /[一-龯]/.test(t)), `asked for ${JSON.stringify(texts)}`);
    expect(!texts.includes('漢字'), "the book's own ruby was sent for furigana");
  }],

  ['a null generateFurigana reply (MeCab not up) is asked again after a mode toggle', async (from) => {
    await page.evaluate(() => { window.__mecabReady = false; });
    // Turn pages into chapter 2, which has text without furigana yet. A CFI
    // into the second spine item starts epubcfi(/6/4!.
    for (let turns = 0; ; turns++) {
      expect(turns < 30, 'next() did not reach chapter 2 in 30 turns');
      const at = await mark();
      await page.evaluate('next()');
      await until(at, `c.name === 'pageChars'`);
      if (argOf(await calls(at), 'relocated').startCfi.startsWith('epubcfi(/6/4!')) break;
    }
    // The stub answers at once and the bridge takes the reply in microtasks,
    // so it has been handled by the time the call is seen.
    const first = argOf(await calls(from), 'generateFurigana');
    expect(first, 'chapter 2 asked no generateFurigana');
    await page.evaluate(() => { window.__mecabReady = true; });
    const at = await mark();
    await page.evaluate('setFuriganaMode("hide"); setFuriganaMode("all")');
    await until(at, `c.name === 'generateFurigana'`, 3000,
      'generateFurigana was not asked again, so chapter 2 stays without furigana');
    const again = argOf(await calls(at), 'generateFurigana');
    expect(JSON.stringify(again) === JSON.stringify(first), 'asked again, but for other text');
  }],

  ["previous() from a chapter's first page lands on the last page before it", async () => {
    // The last check left the reader on chapter 2's first page. Chapter 1 is
    // laid out again when it comes back (font size 24, furigana), and the
    // page back must land on its last page as laid out then.
    const before = (await calls(0)).filter((c) => c.name === 'relocated').at(-1).args[0];
    expect(
      before.startCfi.startsWith('epubcfi(/6/4!') && before.hrefProgression === 0,
      `not on chapter 2's first page: ${JSON.stringify(before)}`,
    );
    await quiet();
    let at = await mark();
    await page.evaluate('previous()');
    await until(at, `c.name === 'pageChars'`);
    await quiet();
    const back = await calls(at);
    const landed = back.filter((c) => c.name === 'relocated').map((c) => c.args[0]);
    const chars = argOf(back, 'pageChars');
    expect(landed.length > 0 && landed.every((l) => l.startCfi.startsWith('epubcfi(/6/2!')),
      `previous() went to ${landed.map((l) => l.startCfi).join()}, not into chapter 1`);
    expect(landed.every((l) => l.startCfi === chars.pageKey),
      `pageChars counted ${chars.pageKey}, but the reader was reported on ${landed.map((l) => l.startCfi).join()}`);
    at = await mark();
    await page.evaluate('next()');
    await until(at, `c.name === 'pageChars'`);
    const fwd = argOf(await calls(at), 'relocated');
    expect(fwd.startCfi.startsWith('epubcfi(/6/4!'),
      `previous() landed before chapter 1's last page: one next() from ${chars.pageKey} went to ${fwd.startCfi}, still in chapter 1`);
  }],

  ['a book whose links do not percent-decode opens and pages through', async () => {
    // bad_href.epub (make_epub.py), on a page of its own. Chapter two's link
    // escapes a byte that is not UTF-8 (c%FF.xhtml, and its picture
    // i%FF.png), chapter three's has a '%' that starts no escape
    // (100%.xhtml). Each names its zip entry as it is written.
    const main = page;
    const errors = [];
    page = await browser.newPage({ viewport: { width: 412, height: 800 } });
    try {
      page.on('pageerror', (e) => errors.push(e.message));
      page.on('console', (m) => m.type() === 'error' && errors.push(m.text()));
      await page.route('http://viewer.localhost/**', (route) => {
        const file = path.join(viewer, new URL(route.request().url()).pathname);
        return fs.existsSync(file) ? route.fulfill({ path: file }) : route.fulfill({ status: 404 });
      });
      await page.addInitScript({ path: path.join(here, 'stub.js') });
      await page.goto('http://viewer.localhost/reader.html');
      await until(0, `c.name === 'readyToLoad'`);
      const bytes = fs.readFileSync(path.join(here, 'bad_href.epub'));
      await page.evaluate(`beginEpubTransfer(${bytes.length})`);
      await page.evaluate(`appendEpubChunk('${bytes.toString('base64')}')`);
      await page.evaluate('loadBook("", "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null)');
      await until(0, `c.name === 'pageChars'`, 15000).catch((e) => {
        throw new Error(`the book showed no page: ${errors.join(' | ') || e.message}`);
      });
      const chapters = argOf(await calls(0), 'chapters');
      const hrefs = chapters.map((c) => c.href).join();
      expect(hrefs === 'c1.xhtml,c%FF.xhtml#top,100%.xhtml', `the chapters link ${hrefs}`);

      // Dart's chapter list shows a chapter with toCfi(its href).
      let at = await mark();
      await page.evaluate(`toCfi(${JSON.stringify(chapters[1].href)})`);
      await until(at, `c.name === 'pageChars'`, 5000, 'the link to chapter two showed no page');
      const href = argOf(await calls(at), 'relocated').href;
      expect(href === 'c%FF.xhtml', `the link to chapter two went to ${href}`);
      const shown = await page.evaluate(() => {
        const doc = rendition.getContents()[0].document;
        const img = doc.querySelector('img');
        return { title: doc.querySelector('h1').textContent, picture: img.complete && img.naturalWidth > 0 };
      });
      expect(shown.title === '第二章' && shown.picture, `chapter two shows ${JSON.stringify(shown)}`);

      for (let turns = 0; ; turns++) {
        expect(turns < 10, 'next() did not reach chapter three in 10 turns');
        at = await mark();
        await page.evaluate('next()');
        await until(at, `c.name === 'pageChars'`);
        if (argOf(await calls(at), 'relocated').href === '100%.xhtml') break;
      }
      expect(errors.length === 0, errors.join(' | '));
    } finally {
      await page.close();
      page = main;
    }
  }],

  ['a book reopened at its page in another mode shows that page, also when the window grows while it opens', async () => {
    // Each reading-mode change rebuilds the viewer at the page the last one
    // reported. Android lays a new WebView out at 0 x 0 and gives it its size
    // a moment later, and that resize cleared the page being opened: it
    // never showed (a blank page, or a script error and no `loaded`). Here
    // the page is hidden (0 x 0) until a chosen moment of the opening: before
    // the chapter is in its frame (serialize), while it is themed (content),
    // or as it is reported shown (loaded).
    const bytes = fs.readFileSync(path.join(here, 'book.epub'));
    // loadBook's arguments after the CFI, as Dart sends them for each mode.
    const modes = {
      pages: `"rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null`,
      scroll: `"rtl", "scrolled", false, "18", "#000000", null, 0, 28, "", "book", 1, null`,
      horizontal: `"ltr", "paginated", false, "18", "#000000", null, 28, 28, "horizontal-tb", "book", 1, null`,
    };
    function grow(moment) {
      if (!moment) return;
      document.body.style.display = 'none';
      let grown = false;
      const show = () => {
        if (grown) return;
        grown = true;
        document.body.style.display = '';
        window.dispatchEvent(new Event('resize'));
      };
      if (moment === 'loaded') {
        const call = window.flutter_inappwebview.callHandler;
        window.flutter_inappwebview.callHandler = function (name) {
          if (name === 'loaded') show();
          return call.apply(this, arguments);
        };
      } else {
        (moment === 'serialize' ? book.spine : rendition).hooks[moment].register(show);
      }
    }
    const count = (p) => p.evaluate(() => window.__calls.length);
    const open = async (mode, cfi, moment) => {
      const p = await browser.newPage({ viewport: { width: 412, height: 800 }, deviceScaleFactor: 2.625 });
      const thrown = [];
      p.on('pageerror', (e) => thrown.push(e.message));
      await p.route('http://viewer.localhost/**', (route) => {
        const file = path.join(viewer, new URL(route.request().url()).pathname);
        return fs.existsSync(file) ? route.fulfill({ path: file }) : route.fulfill({ status: 404 });
      });
      await p.addInitScript({ path: path.join(here, 'stub.js') });
      await p.goto('http://viewer.localhost/reader.html');
      await p.waitForFunction(`window.__calls.some((c) => c.name === 'readyToLoad')`);
      await p.evaluate(`beginEpubTransfer(${bytes.length}); appendEpubChunk('${bytes.toString('base64')}')`);
      // One script, so the hooks are in before the book has opened.
      await p.evaluate(`loadBook(${JSON.stringify(cfi)}, ${modes[mode]}); (${grow})(${JSON.stringify(moment ?? null)})`);
      try {
        await p.waitForFunction(`window.__calls.some((c) => c.name === 'relocated')`, null, { timeout: 8000 }).catch(() => {});
        // Until no call for 500 ms: a resize can show the page a second time.
        for (let n = -1, m = await count(p); n !== m; n = m, m = await count(p)) {
          await new Promise((resolve) => setTimeout(resolve, 500));
        }
        const label = `${mode} view at ${cfi}${moment ? `, grown at ${moment}` : ''}`;
        expect(thrown.length === 0, `${label}: the page threw ${thrown.join(' | ')}`);
        const shown = await p.evaluate((asked) => {
          const loc = rendition.location;
          const cfi = new ePub.CFI();
          return {
            loaded: window.__calls.some((c) => c.name === 'loaded'),
            views: rendition.manager.views.all().filter((v) => v.contents && v.element.style.visibility === 'visible').length,
            start: loc?.start?.cfi,
            holds: !!(loc?.start && loc.end && cfi.compare(loc.start.cfi, asked) <= 0 && cfi.compare(asked, loc.end.cfi) <= 0),
          };
        }, cfi);
        expect(shown.loaded && shown.views === 1, `${label}: no page on screen: ${JSON.stringify(shown)}`);
        expect(shown.holds, `${label}: shows ${shown.start}, not the page with ${cfi}`);
        return shown.start;
      } finally {
        await p.close();
      }
    };
    // Two pages back from where the last check left the reader (chapter 2's
    // first page), then page view to scroll view and back, and vertical text
    // off and on again, each viewer opened where the last one was.
    let start;
    for (let turn = 0; turn < 2; turn++) {
      const at = await mark();
      await page.evaluate('previous()');
      await until(at, `c.name === 'pageChars'`);
      start = argOf(await calls(at), 'relocated').startCfi;
    }
    for (const moment of [null, 'serialize', 'content', 'loaded']) {
      let at = start;
      for (const mode of ['scroll', 'pages', 'horizontal', 'pages']) at = await open(mode, at, moment);
    }
  }],

];

const onOwnPages = [
  ['a re-layout keeps the reader on the character they were at, not the start of its page', async () => {
    // A book reopened mid-page (another mode, a turned phone), then turned
    // and given other font sizes. The page holding the place usually starts
    // earlier after a re-layout; reporting that start as the place moved
    // the reader back a little with each one, to the chapter's start.
    const bytes = fs.readFileSync(path.join(here, 'book.epub'));
    const place = 'epubcfi(/6/2!/4/10/1:150)'; // mid-paragraph, mid-page
    const modes = {
      pages: `"rtl", "paginated", false, "24", "#000000", null, 28, 28, "", "book", 1, null`,
      scroll: `"rtl", "scrolled", false, "24", "#000000", null, 0, 28, "", "book", 1, null`,
    };
    for (const mode of Object.keys(modes)) {
      const p = await browser.newPage({ viewport: { width: 412, height: 800 }, deviceScaleFactor: 2.625 });
      try {
        await p.route('http://viewer.localhost/**', (route) => {
          const file = path.join(viewer, new URL(route.request().url()).pathname);
          return fs.existsSync(file) ? route.fulfill({ path: file }) : route.fulfill({ status: 404 });
        });
        await p.addInitScript({ path: path.join(here, 'stub.js') });
        await p.goto('http://viewer.localhost/reader.html');
        await p.waitForFunction(`window.__calls.some((c) => c.name === 'readyToLoad')`);
        await p.evaluate(`beginEpubTransfer(${bytes.length}); appendEpubChunk('${bytes.toString('base64')}')`);
        await p.evaluate(`loadBook(${JSON.stringify(place)}, ${modes[mode]})`);
        await p.waitForFunction(`window.__calls.some((c) => c.name === 'pageChars')`, null, { timeout: 8000 });
        const steps = [null, [800, 412], [412, 800], [800, 412], [412, 800], '30', '24'];
        for (const step of steps) {
          if (Array.isArray(step)) await p.setViewportSize({ width: step[0], height: step[1] });
          else if (step) await p.evaluate(`setFontSize("${step}")`);
          // Until no call for 500 ms: a re-layout reports once it is shown.
          for (let n = -1, m = 0; n !== m; ) {
            [n, m] = [m, await p.evaluate(() => window.__calls.length)];
            if (n !== m) await new Promise((resolve) => setTimeout(resolve, 500));
          }
          const label = `${mode}, ${step ? `then ${step}` : 'opened'}`;
          const got = await p.evaluate((asked) => {
            const reported = window.__calls.filter((c) => c.name === 'relocated').at(-1).args[0];
            const shown = rendition.location; // the page on screen
            const cfi = new ePub.CFI();
            return {
              reported: reported.startCfi,
              pageStart: shown.start.cfi,
              holds: cfi.compare(shown.start.cfi, asked) <= 0 && cfi.compare(asked, shown.end.cfi) <= 0,
            };
          }, place);
          if (!step) expect(got.pageStart !== place, `${label}: ${place} starts its page, so this checks nothing`);
          expect(got.reported === place, `${label}: reported ${got.reported}, not the place ${place}`);
          expect(got.holds, `${label}: shows the page from ${got.pageStart}, which does not hold ${place}`);
        }
      } finally {
        await p.close();
      }
    }
  }],

  ["a book paged right to left keeps its text's own direction, and its pages run right to left", async () => {
    // horizontal_rtl.epub and arabic_rtl.epub (make_epub.py): spines that
    // run right to left, horizontal text. epub.js turns such pages right to
    // left by making the content right-to-left, and that turned Japanese
    // text around too: right-aligned, each full stop at the line's left end.
    // Here nothing forces a writing mode, as for a horizontal section (a
    // colophon) in a book styled vertical.
    const pages = `"rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null`;
    for (const [file, ltr, args, size] of [
      ['horizontal_rtl.epub', true, pages, [412, 800]],
      ['horizontal_rtl.epub', true, `${pages}, 600`, [900, 600]], // two pages side by side
      ['arabic_rtl.epub', false, pages, [412, 800]],
    ]) {
      const label = `${file} at ${size.join(' x ')}`;
      const p = await openBook(file, `"", ${args}`, size);
      try {
        // Rightwards steps from the first paragraph's first character to
        // its second, and from its second to last to its last (a full stop).
        const steps = await p.evaluate(() => {
          const doc = rendition.getContents()[0].document;
          const text = doc.querySelector('p').firstChild;
          const x = (i) => {
            const r = doc.createRange();
            r.setStart(text, i);
            r.setEnd(text, i + 1);
            return r.getBoundingClientRect().left;
          };
          return [x(1) - x(0), x(text.length - 1) - x(text.length - 2)];
        });
        expect(steps.every((s) => (ltr ? s > 0 : s < 0)),
          `${label}: the text does not run ${ltr ? 'left to right' : 'right to left'} (rightward steps ${steps.join(', ')})`);

        // Through chapter 1 with next(), a page (or a pair) a turn, each
        // further left, then back from chapter 2 onto its last page.
        const where = () => p.evaluate(() => {
          const { start, end } = rendition.currentLocation();
          return [start.index, start.displayed.page, end.displayed.page, start.displayed.total,
            rendition.manager.container.scrollLeft];
        });
        let [index, page, last, total, left] = await where();
        const shown = [];
        while (index === 0 && shown.length <= total) {
          shown.push(`${page}-${last}`);
          await turned(p, 'next()');
          const before = left;
          [index, page, last, , left] = await where();
          expect(index !== 0 || left < before, `${label}: next() from page ${shown.at(-1)} moved right`);
        }
        expect(shown.at(-1).endsWith(`-${total}`) && shown[0].startsWith('1-'),
          `${label}: chapter 1 showed pages ${shown.join()} of ${total}`);
        await turned(p, 'previous()');
        [index, , last] = await where();
        expect(index === 0 && last === total, `${label}: previous() from chapter 2 went to page ${last} of chapter ${index + 1}`);
        if (p.thrown.length) throw new Error(`${label}: the page threw ${p.thrown.join(' | ')}`);
      } finally {
        await p.close();
      }
    }
  }],

  ['a book made horizontal is laid out in vertical text when the reader turns it vertical', async () => {
    // horizontal_rtl.epub (make_epub.py) has no vertical styling. With
    // vertical text on, Dart sends 'vertical-rl' for such a book: its root
    // and body take it before epub.js measures a chapter, so the chapter is
    // paged as vertical text, a page (or, two pages wide, a pair) a turn.
    // calibre_en.epub is such a book as Calibre makes one: English as its
    // language, though the text is Japanese, and no direction on its spine.
    // Dart sends 'rtl' with vertical text whichever way a book is read: laid
    // out 'ltr', Scroll View shows no page of vertical text.
    for (const [file, flow, twoPage, size] of [
      ...layouts.map((layout) => ['horizontal_rtl.epub', ...layout]),
      ['calibre_en.epub', 'paginated', false, [412, 800]],
      ['calibre_en.epub', 'scrolled', false, [412, 800]],
    ]) {
      const label = `${file}, ${flow}${twoPage ? ', two pages' : ''} at ${size.join(' x ')}`;
      const args = `"", "rtl", "${flow}", false, "18", "#000000", null, 28, 28, "vertical-rl", "book", 1, null${twoPage ? ', 600' : ''}`;
      const p = await openBook(file, args, size);
      try {
        // Each character below the one before it, in the same column, and
        // the chapter's first character on screen.
        const first = await firstCharShown(p, 'p');
        const [modes, down, across] = await p.evaluate(() => {
          const doc = rendition.getContents()[0].document;
          const text = doc.querySelector('p').firstChild;
          const box = (i) => {
            const r = doc.createRange();
            r.setStart(text, i);
            r.setEnd(text, i + 1);
            return r.getBoundingClientRect();
          };
          const style = (el) => getComputedStyle(el).writingMode;
          return [[style(doc.documentElement), style(doc.body)], box(1).top - box(0).top,
            Math.abs(box(1).left - box(0).left)];
        });
        expect(modes.every((m) => m === 'vertical-rl'), `${label}: html and body are ${modes.join(', ')}`);
        expect(down > 0 && across < 1, `${label}: the text does not run down (steps ${down} down, ${across} across)`);
        expect(first.shown, `${label}: the chapter's first character is off screen, at ${first.x}, ${first.y}`);
        if (flow === 'paginated') await expectEveryPageShown(p, twoPage, label);
        if (p.thrown.length) throw new Error(`${label}: the page threw ${p.thrown.join(' | ')}`);
      } finally {
        await p.close();
      }
    }
  }],

  ['a fixed-layout book keeps its own writing mode when the reader would turn it vertical', async () => {
    // fixed_layout.epub (make_epub.py): horizontal_rtl.epub as
    // pre-paginated pages, drawn for their size. The reader leaves the box
    // of its root alone too.
    const p = await openBook('fixed_layout.epub', `"", "rtl", "paginated", false, "18", "#000000", null, 28, 28, "vertical-rl", "book", 1, null`);
    try {
      const [mode, margin] = await p.evaluate(() => {
        const root = rendition.getContents()[0].document.documentElement;
        return [getComputedStyle(root).writingMode, root.style.getPropertyValue('margin')];
      });
      expect(mode === 'horizontal-tb', `the page's writing mode is ${mode}`);
      expect(margin === '', `the reader set the root's margin to ${margin}`);
      if (p.thrown.length) throw new Error(`the page threw ${p.thrown.join(' | ')}`);
    } finally {
      await p.close();
    }
  }],

  ['a chapter that names its language as xml:lang alone is read in that language', async () => {
    // book.epub's chapters say xml:lang="ja" and no lang. A chapter is shown
    // as HTML, where only lang names a language: without one, kanji take the
    // shapes of the device's language.
    const p = await openBook('book.epub', `"", "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null`);
    try {
      const [japanese, chinese] = await p.evaluate(() => {
        // A Chinese chapter, tagged and then read as HTML, as a section is.
        const doc = new DOMParser().parseFromString(
          '<html xmlns="http://www.w3.org/1999/xhtml" xml:lang="zh"><body><p>字</p></body></html>',
          'application/xhtml+xml');
        tagSectionLanguage(doc);
        const shown = new DOMParser().parseFromString(new XMLSerializer().serializeToString(doc), 'text/html');
        return [rendition.getContents()[0].document.body.matches(':lang(ja)'), shown.body.matches(':lang(zh)')];
      });
      expect(japanese, 'a chapter that says xml:lang="ja" is not Japanese on screen');
      expect(chinese, 'a chapter that says xml:lang="zh" is not Chinese on screen');
    } finally {
      await p.close();
    }
  }],

  ['the chapter list of a book whose nav is in a folder of its own opens its chapters', async () => {
    // nav_subfolder.epub and ncx_subfolder.epub (make_epub.py): the nav, or
    // the NCX, sits in xhtml/ beside the chapters and links them by file
    // name, while the package file a folder above calls them xhtml/c1.xhtml.
    for (const file of ['nav_subfolder.epub', 'ncx_subfolder.epub']) {
      const p = await openBook(file, `"", "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null`);
      try {
        const chapters = argOf(await p.evaluate(() => window.__calls), 'chapters');
        const lost = await p.evaluate((hrefs) => hrefs.filter((href) => !book.spine.get(href)), chapters.map((c) => c.href));
        expect(chapters.length === 2 && lost.length === 0, `${file}: no chapter is named by ${lost.join(', ')}`);
        await turned(p, `toCfi(${JSON.stringify(chapters[1].href)})`);
        const index = await p.evaluate(() => rendition.currentLocation().start?.index);
        expect(index === 1, `${file}: the second entry opened chapter ${index + 1}`);
      } finally {
        await p.close();
      }
    }
  }],

  ['a book that gives its root a box of its own is paged from the top of the page', async () => {
    // root_box.epub (make_epub.py): its root has margins and limits to its
    // height and width, which resetSectionRootBox() in reader_bridge.js
    // takes. The width limit shows in horizontal text, where it made columns
    // narrower than the page and so cut the text at the page's edges.
    for (const [flow, twoPage, size, forced] of [
      ...layouts,
      ['paginated', false, [412, 800], 'horizontal-tb'], // the reader turned it horizontal
    ]) {
      const label = `${forced ? 'horizontal text, ' : ''}${flow}${twoPage ? ', two pages' : ''} at ${size.join(' x ')}`;
      const args = `"", "${forced ? 'ltr' : 'rtl'}", "${flow}", false, "18", "#000000", null, 28, 28, "${forced ?? ''}", "book", 1, null${twoPage ? ', 600' : ''}`;
      const p = await openBook('root_box.epub', args, size);
      try {
        const [tops, body, onePage] = await p.evaluate(() => {
          const doc = rendition.getContents()[0].document;
          const box = doc.body.getBoundingClientRect();
          return [[doc.documentElement, doc.body].map((el) => Math.round(el.getBoundingClientRect().top)),
            [Math.round(box.width), Math.round(box.height)], [rendition._layout.pageWidth, rendition._layout.height]];
        });
        const first = await firstCharShown(p, 'h1');
        expect(tops.every((top) => top === 0), `${label}: the root and the body start ${tops.join(' and ')} px down the page`);
        if (flow === 'paginated' && !twoPage) {
          expect(body.join() === onePage.join(), `${label}: the body is ${body.join(' x ')} px on a page of ${onePage.join(' x ')}`);
        }
        expect(first.shown, `${label}: the chapter's first character is off screen, at ${first.x}, ${first.y}`);
        if (flow === 'paginated') await expectEveryPageShown(p, twoPage, label);
        if (p.thrown.length) throw new Error(`${label}: the page threw ${p.thrown.join(' | ')}`);
      } finally {
        await p.close();
      }
    }
  }],

  ['a picture that a page break moves to a page of its own gets that page', async () => {
    // float_page.epub (make_epub.py): chapter one's floated picture does not
    // fit beside the heading, so it starts the second page, and the text
    // after it stays on the first. epub.js measured a chapter by its text.
    for (const [label, direction, forced] of [['vertical text', 'rtl', ''], ['horizontal text', 'ltr', 'horizontal-tb']]) {
      const p = await openBook('float_page.epub', `"", "${direction}", "paginated", false, "18", "#000000", null, 28, 28, "${forced}", "book", 1, null`);
      try {
        // Where the picture is on the page the reader shows.
        const picture = () => p.evaluate(() => {
          const img = rendition.getContents()[0].document.querySelector('img');
          const box = img.getBoundingClientRect();
          const frame = img.ownerDocument.defaultView.frameElement.getBoundingClientRect();
          const page = rendition.manager.container.getBoundingClientRect();
          const [left, top] = [frame.left + box.left - page.left, frame.top + box.top - page.top];
          const { start } = rendition.currentLocation();
          return { index: start.index, total: start.displayed.total, at: `${Math.round(left)}, ${Math.round(top)}`,
            onPage: left >= 0 && top >= 0 && left + box.width <= page.width && top + box.height <= page.height };
        });
        let at = await picture();
        expect(!at.onPage, `${label}: the picture is on the first page, at ${at.at}: the book does not test this`);
        expect(at.total === 2, `${label}: chapter 1 has ${at.total} page, and its picture is off it, at ${at.at}`);
        await turned(p, 'next()');
        at = await picture();
        expect(at.index === 0 && at.onPage, `${label}: after next() the picture is at ${at.at}, in chapter ${at.index + 1}`);
        if (p.thrown.length) throw new Error(`${label}: the page threw ${p.thrown.join(' | ')}`);
      } finally {
        await p.close();
      }
    }
  }],

  ['line and letter spacing reach the text and leave the furigana alone', async () => {
    // What buildReaderTheme sends for line spacing 1.8 and letter spacing
    // +10% (reader_display_settings_mapper.dart). book.epub's first
    // paragraph has the book's own ruby, 漢字 over かんじ.
    const css = JSON.stringify({
      'body, body :not(rt):not(rp)': { 'line-height': '1.8 !important', 'letter-spacing': '0.10em !important' },
      'rt, rp': { 'letter-spacing': 'normal !important' },
    });
    const p = await openBook('book.epub', `"", "rtl", "paginated", false, "20", "#000000", ${css}, 28, 28, "", "book", 1, null`);
    try {
      const got = await p.evaluate(() => {
        const doc = rendition.getContents()[0].document;
        const style = (selector) => getComputedStyle(doc.querySelector(selector));
        const text = style('p');
        return { size: parseFloat(text.fontSize), line: parseFloat(text.lineHeight),
          letter: parseFloat(text.letterSpacing), rt: style('rt').letterSpacing };
      });
      expect(Math.abs(got.line - 1.8 * got.size) < 0.5 && Math.abs(got.letter - 0.1 * got.size) < 0.1,
        `the paragraph has line-height ${got.line} and letter-spacing ${got.letter} at ${got.size} px`);
      expect(got.rt === 'normal', `the furigana has letter-spacing ${got.rt}`);
      if (p.thrown.length) throw new Error(`the page threw ${p.thrown.join(' | ')}`);
    } finally {
      await p.close();
    }
  }],

  ["a link with a ?query goes to the start of its chapter", async () => {
    // epub.js looked c2.xhtml?v=1 up with its query, found no chapter, and
    // the link went nowhere; found, it was placed as a target in the chapter
    // and right to left went to the chapter's end. toCfi(href) is what Dart's
    // chapter list runs; a link in the text displays its href the same way.
    const p = await openBook('horizontal_rtl.epub', `"", "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null`);
    try {
      for (const [href, index] of [['c2.xhtml?v=1', 1], ['c1.xhtml?v=1', 0]]) {
        await turned(p, `toCfi(${JSON.stringify(href)})`);
        const [at, page] = await p.evaluate(() => {
          const { start } = rendition.currentLocation();
          return [start.index, start.displayed.page];
        });
        expect(at === index && page === 1, `toCfi('${href}') went to chapter ${at + 1}, page ${page}`);
      }
    } finally {
      await p.close();
    }
  }],

  ['after a chapter fails to show, turning the phone shows the page the reader was on', async () => {
    // A chapter that cannot be laid out (here its render fails, as for an
    // unreadable file) leaves the screen blank. epub.js kept that display
    // pending, holding up what was queued after it, and as the one in
    // progress, so a resize showed the failed chapter again.
    const p = await openBook('book.epub', `"", "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null`);
    try {
      const place = await p.evaluate(() => {
        book.spine.get(1).render = () => Promise.reject(new Error('unreadable'));
        toCfi('c2.xhtml');
        return rendition.location.start.cfi;
      });
      await p.waitForFunction(() => rendition.manager.views.all().every((v) => !v.contents));
      await p.setViewportSize({ width: 800, height: 412 });
      await p.waitForFunction(() => rendition.manager.views.all().some((v) => v.contents), null, { timeout: 5000 })
        .catch(() => { throw new Error('the resize showed no page'); });
      const shown = await p.evaluate((asked) => {
        const { start, end } = rendition.currentLocation();
        const cfi = new ePub.CFI();
        return { index: start.index, holds: cfi.compare(start.cfi, asked) <= 0 && cfi.compare(asked, end.cfi) <= 0 };
      }, place);
      expect(shown.index === 0 && shown.holds, `the resize showed ${JSON.stringify(shown)}, not the page with ${place}`);
    } finally {
      await p.close();
    }
  }],

  ['a jump to a place the book does not have leaves the page on screen, also through a re-layout', async () => {
    // A table-of-contents entry with no link (its href is ''), and a link to a
    // file that is not in the spine, which epub.js displays itself
    // (Rendition.handleLinks()). epub.js took such a target for the display
    // in progress, so the next re-layout showed it again: a blank page.
    const pages = `"", "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null`;
    const blank = [];
    for (const jump of ['toCfi("")', 'rendition.display("nowhere.xhtml")']) {
      const p = await openBook('book.epub', pages);
      try {
        await turned(p, 'next()');
        const place = await p.evaluate(() => rendition.location.start.cfi);
        await p.evaluate(`void ${jump}`);
        await new Promise((resolve) => setTimeout(resolve, 300));
        await p.evaluate('setFontSize("24")');
        await settle(p);
        const shown = await p.evaluate((asked) => {
          const views = rendition.manager.views.all().filter((v) => v.contents).length;
          const start = views && rendition.currentLocation().start;
          const end = views && rendition.currentLocation().end;
          const cfi = new ePub.CFI();
          return { views, holds: !!(start && end && cfi.compare(start.cfi, asked) <= 0 && cfi.compare(asked, end.cfi) <= 0) };
        }, place);
        if (!shown.views || !shown.holds) blank.push(`${jump} (${JSON.stringify(shown)})`);
      } finally {
        await p.close();
      }
    }
    expect(blank.length === 0, `a re-layout did not show the reader's page after ${blank.join(', ')}`);
  }],

  ['until the book is counted, the seek bar leads where it was let go, by the size of the chapters', async () => {
    // epub.js counts a long book for minutes, and until it was done each
    // place on the bar led to the book's first page, and each page said 0%.
    const wrong = [];
    for (const [dir, mode] of [['rtl', 'vertical-rl'], ['ltr', 'horizontal-tb']]) {
      for (const flow of ['paginated', 'scrolled']) {
        const p = await openBook('book.epub',
          `"", "${dir}", "${flow}", false, "28", "#000000", null, 28, 28, "${mode}", "book", 1, null`,
          // The count stops after chapter one.
          undefined, 'void book.opened.then(() => { book.locations.pause = 1e7; })');
        try {
          await p.waitForFunction('book.locations.length() > 0');
          const steps = [[0.3, 0], [0.9, 1], [0.6, 0], [1, 1], [0, 0]].map(([to, chapter]) => [`toProgress(${to})`, to, chapter]);
          // A fast drag: the last place counts.
          steps.push(['toProgress(0.9); toProgress(0.3)', 0.3, 0]);
          for (const [js, to, chapter] of steps) {
            await turned(p, js);
            const { startCfi, progress, href } = await lastRelocated(p);
            // A page starts before the place on it: here up to a tenth of the book.
            const near = progress <= to + 0.01 && progress > to - 0.12;
            if (!near || href !== `c${chapter + 1}.xhtml`) wrong.push(`${mode} ${flow}, ${js}: ${progress} of the book, ${startCfi}`);
          }
          // Only the page that ends the book says so, not one shortly before.
          const pages = [];
          for (let js = 'toCfi("c2.xhtml")', end = false; !end && pages.length < 9; js = 'next()') {
            await turned(p, js);
            const { displayed } = await p.evaluate(() => rendition.location.start);
            end = flow === 'scrolled' ? (await p.evaluate('scrollEdges()')).atEnd : displayed.page === displayed.total;
            pages.push((await lastRelocated(p)).progress === 1);
          }
          if (pages.length < 2 || pages.indexOf(true) !== pages.length - 1) wrong.push(`${mode} ${flow}: the end at ${pages}`);
          expect(p.thrown.length === 0, `the page threw ${p.thrown.join(' | ')}`);
        } finally {
          await p.close();
        }
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a book that epub.js cannot count goes by its chapters for good, and its last page is the end', async () => {
    // pictures.epub has no text to count, short_text.epub too little of it.
    const wrong = [];
    for (const file of ['pictures.epub', 'short_text.epub']) {
      for (const flow of ['paginated', 'scrolled']) {
        const p = await openBook(file, `"", "rtl", "${flow}", false, "18", "#000000", null, 28, 28, "", "book", 1, null`);
        try {
          await p.waitForFunction(`window.__calls.some((c) => c.name === 'locationsReady')`);
          await settle(p);
          for (const [js, chapter] of [['', 1], ['next()', 2], ['next()', 3], ['next()', 4], ['next()', 5],
            ['toProgress(0.5)', 3], ['toProgress(0)', 1], ['toProgress(0.9)', 5]]) {
            if (js) await turned(p, js, 'relocated');
            const { href, progress } = await lastRelocated(p);
            const share = chapter === 5 ? 1 : (chapter - 1) / 5;
            if (href !== `c${chapter}.xhtml` || progress === null || Math.abs(progress - share) > 0.04) {
              wrong.push(`${file} ${flow}, ${js || 'opened'}: ${href} ${progress}`);
            }
          }
          expect(p.thrown.length === 0, `the page threw ${p.thrown.join(' | ')}`);
        } finally {
          await p.close();
        }
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a book with a percentage and no place opens there, and shows no page before', async () => {
    const wrong = [];
    for (const [progress, chapter] of [[0.4, 1], [0.9, 2], [1, 2]]) {
      const p = await openBook('book.epub',
        `"", "rtl", "paginated", false, "28", "#000000", null, 28, 28, "", "book", 1, null, null, false, ${progress}`);
      try {
        await settle(p);
        const pages = await p.evaluate(() => window.__calls.filter((c) => c.name === 'relocated').map((c) => c.args[0]));
        const [page] = pages;
        // The page holds the place, so it starts a little before it.
        if (pages.length !== 1 || page.href !== `c${chapter}.xhtml` || page.progress > progress || page.progress < progress - 0.12) {
          wrong.push(`${progress}: ${pages.map((l) => `${l.href} ${l.progress}`).join(', ')}`);
        }
      } finally {
        await p.close();
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a page with only a picture is a place: a book opens there again, and turns from it', async () => {
    // epub.js names a page by its text, and one without any by the text after
    // it, or in the chapter's last page before it.
    const wrong = [];
    for (const mode of ['vertical-rl', 'horizontal-tb']) {
      for (const picture of [0, 1, 2, 3]) {
        const page = await openPicture(picture, mode, 'book', wrong);
        try {
          await page.isPicture('reopened');
          // On its side it shows two pages: also the text before or after the picture.
          for (const [width, height] of [[900, 640], [412, 800]]) {
            await page.p.setViewportSize({ width, height });
            await settle(page.p);
          }
          await page.isPicture('turned on its side and back');
          await turnFromPicture(page);
        } finally {
          await page.p.close();
        }
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a bookmark that was made on a page with only a picture is known there', async () => {
    // Such a page was named as epub.js does it, by the text beside the picture.
    const wrong = [];
    const pages = `"rtl", "paginated", false, "20", "#000000", null, 28, 28, "", "book", 1, null`;
    // A chapter of a picture, with a line break before it or none, and pictures inside a chapter.
    const lineBreak = `void book.spine.hooks.content.register((doc) => { doc.querySelector('body').prepend('\\n'); })`;
    for (const [file, cfi, before] of [
      ['pictures.epub', 'epubcfi(/6/6!/4/2/2)', lineBreak],
      ['pictures.epub', 'epubcfi(/6/6!/4/2/2)', null],
      ...[12, 22, 24, 34].map((step) => ['illustrated.epub', `epubcfi(/6/2!/4/${step}/2)`, null]),
    ]) {
      const p = await openBook(file, `"${cfi}", ${pages}`, undefined, before);
      try {
        const [old, name, known, other] = await p.evaluate(() => {
          const old = rendition.location.start.cfi;
          const { pageStartCfi } = window.__calls.filter((c) => c.name === 'relocated').at(-1).args[0];
          const elsewhere = 'epubcfi(/6/2!/4/4/1:5)';
          return [old, pageStartCfi, ...JSON.parse(normalizeCfis([old, elsewhere]))];
        });
        if (name !== cfi) wrong.push(`${file}: the page of ${cfi} is called ${name}`);
        if (old === cfi || known !== name) wrong.push(`${file}: a bookmark at ${old} is ${known}, and its page ${name}`);
        if (other === name) wrong.push(`${file}: a bookmark in the text is ${name} too`);
      } finally {
        await p.close();
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a page is not named by text that is hidden, so a book opens where it was left', async () => {
    // Hidden text has a box of zeros. In vertical text that runs sideways, in
    // scroll view and two pages wide, each page was named by the chapter's
    // first such text: hidden furigana, or an <rp>, which browsers never show.
    const wrong = [];
    // The chapter's first, as people have it saved and bookmarked.
    const old = 'epubcfi(/6/2!/4/4/2/2/1:0)';
    for (const [what, furigana, before] of [
      ['hidden furigana', 'hide', null],
      ['an <rp>', 'book', `book.spine.hooks.content.register((doc) => {
        for (const ruby of doc.querySelectorAll('ruby')) {
          const rp = doc.createElementNS(ruby.namespaceURI, 'rp');
          rp.textContent = '(';
          ruby.insertBefore(rp, ruby.lastElementChild);
        }
      })`],
    ]) {
      for (const [flow, twoPage, size] of [['scrolled', false, [412, 800]], ['paginated', true, [900, 600]]]) {
        const open = (cfi) => openBook('book.epub',
          `"${cfi}", "rtl", "${flow}", false, "26", "#000000", null, 28, 28, "vertical-rl", "${furigana}", 1, null, ${twoPage ? 600 : null}`,
          size, before && `void ${before}`);
        const label = `${flow}${twoPage ? ', two pages' : ''}, ${what}`;
        let p = await open('');
        let left;
        let place;
        try {
          await turned(p, 'next()');
          await turned(p, 'next()');
          const { shown, total } = await p.evaluate(charsShown);
          expect(shown[0] > 300 && shown.at(-1) < total - 100, `${label}: shows ${shown[0]} to ${shown.at(-1)} of ${total}, so this checks nothing`);
          left = shown[60]; // Scroll View puts the first whole line at the edge.
          place = (await lastRelocated(p)).startCfi;
        } finally {
          await p.close();
        }
        p = await open(place);
        try {
          await settle(p);
          const { shown } = await p.evaluate(charsShown);
          if (!shown.includes(left)) wrong.push(`${label}: left at ${left}, opened again at ${shown[0]} to ${shown.at(-1)}`);
        } finally {
          await p.close();
        }
        p = await open(old);
        try {
          await settle(p);
          const { shown } = await p.evaluate(charsShown);
          // The chapter's title is three characters.
          if (!shown.includes(3)) wrong.push(`${label}: an old place there opens at ${shown[0]} to ${shown.at(-1)}`);
          const { pageStartCfi } = await lastRelocated(p);
          const [named] = JSON.parse(await p.evaluate(`normalizeCfis(["${old}"])`));
          if (named !== pageStartCfi) wrong.push(`${label}: an old bookmark there is ${named}, and its page ${pageStartCfi}`);
          await turned(p, 'next()');
          const [next] = JSON.parse(await p.evaluate(`normalizeCfis(["${old}"])`));
          if (next === (await lastRelocated(p)).pageStartCfi) wrong.push(`${label}: an old bookmark there is on the next page too`);
          expect(p.thrown.length === 0, `the page threw ${p.thrown.join(' | ')}`);
        } finally {
          await p.close();
        }
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a book whose chapter at its percentage is damaged opens at its start', async () => {
    // epub.js never answers for such a chapter.
    const p = await openBook('damaged.epub',
      `"", "rtl", "paginated", false, "28", "#000000", null, 28, 28, "", "book", 1, null, null, false, 0.9`);
    try {
      const { href, progress } = await lastRelocated(p);
      expect(href === 'c1.xhtml' && progress === 0, `opened at ${progress} of the book, ${href}`);
      // The seek bar still goes there: the reader asked for that chapter.
      await p.evaluate(() => { _displayCfi = (place) => { window.__to = place; }; toProgress(0.9); });
      await p.waitForFunction('window.__to', null, { timeout: 8000 });
      expect(await p.evaluate('window.__to') === 'c2.xhtml', `the seek bar went to ${await p.evaluate('window.__to')}`);
    } finally {
      await p.close();
    }
  }],

  ['a bookmark added while a re-layout holds the place is the start of the page on screen', async () => {
    // After a re-layout the reported start is the reader's place, held
    // mid-page (keepPlace()). A bookmark there matched no page: turning back
    // to the page, or jumping to the bookmark, reports the page's start.
    // Dart bookmarks pageStartCfi, else startCfi (EpubLocation.fromJson()).
    const bookmarked = (loc) => loc.pageStartCfi ?? loc.startCfi;
    const place = 'epubcfi(/6/2!/4/10/1:150)'; // mid-paragraph, mid-page
    const p = await openBook('book.epub', `${JSON.stringify(place)}, "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null`);
    try {
      await p.evaluate('setFontSize("24")');
      await settle(p);
      const held = await lastRelocated(p);
      const pageStart = await p.evaluate(() => rendition.location.start.cfi);
      expect(held.startCfi === place && pageStart !== place,
        `setFontSize("24") reported ${held.startCfi} on the page from ${pageStart}, so this checks nothing`);
      await turned(p, 'next()');
      await turned(p, 'previous()');
      const back = await lastRelocated(p);
      expect(bookmarked(held) === bookmarked(back),
        `bookmarked at ${bookmarked(held)}, but the same page turned back to reports ${bookmarked(back)}`);
      await turned(p, `toCfi(${JSON.stringify(bookmarked(held))})`);
      const jumped = await lastRelocated(p);
      expect(bookmarked(held) === bookmarked(jumped),
        `bookmarked at ${bookmarked(held)}, but the jump to it reports ${bookmarked(jumped)}`);
    } finally {
      await p.close();
    }
  }],

  ['scroll view reopened at a highlight (a range CFI) shows it', async () => {
    // A book opened from a highlight in the library opens at its range.
    const range = 'epubcfi(/6/2!/4/10,/1:150,/1:160)';
    const p = await openBook('book.epub', `${JSON.stringify(range)}, "rtl", "scrolled", false, "24", "#000000", null, 0, 28, "", "book", 1, null`);
    try {
      await settle(p);
      const got = await p.evaluate((asked) => {
        const { start, end } = rendition.location;
        const cfi = new ePub.CFI();
        return { start: start.cfi, holds: cfi.compare(start.cfi, asked) <= 0 && cfi.compare(asked, end.cfi) <= 0 };
      }, range);
      expect(got.holds, `shows the strip from ${got.start}, which does not hold ${range}`);
    } finally {
      await p.close();
    }
  }],

  ["a jump made as a page back crosses into the chapter before goes to the jump's target", async () => {
    // previous() from a chapter's first page shows the chapter before, then
    // pins it to its last page (snapToLastPage()). A jump made while that
    // chapter loaded had the pin put on the jump's own chapter.
    const p = await openBook('book.epub', `"", "rtl", "paginated", false, "28", "#000000", null, 28, 28, "", "book", 1, null`);
    try {
      const where = () => p.evaluate(() => {
        const { start } = rendition.currentLocation();
        return [start.index, start.displayed.page, start.displayed.total];
      });
      const wrong = [];
      // In the same tick, and once the chapter gone back into is loading.
      for (const jump of ['toCfi("c2.xhtml")', 'requestAnimationFrame(() => toCfi("c2.xhtml"))']) {
        await turned(p, 'toCfi("c2.xhtml")');
        const [, , total] = await where();
        expect(total > 1, `chapter 2 is ${total} page long, so this checks nothing`);
        await turned(p, `previous(); ${jump}`);
        let [index, page] = await where();
        if (index !== 1 || page !== 1) wrong.push(`previous(); ${jump}: chapter ${index + 1}, page ${page} of ${total}`);
        await p.setViewportSize({ width: 800, height: 412 });
        await settle(p);
        await p.setViewportSize({ width: 412, height: 800 });
        await settle(p);
        [index, page] = await where();
        if (index !== 1 || page !== 1) wrong.push(`then turning the phone: chapter ${index + 1}, page ${page}`);
      }
      expect(wrong.length === 0, `not on chapter 2's first page: ${wrong.join('; ')}`);
    } finally {
      await p.close();
    }
  }],

  ['after the phone is turned and turned back, a highlight is drawn on its text', async () => {
    // In WKWebView the marks were left where vertical text had been before it
    // flowed again (_redrawMarksSoon()). Chrome never showed that, so here
    // this guards the redraw itself: one mark, on the text.
    const p = await openBook('book.epub', `"", "rtl", "paginated", false, "28", "#000000", null, 28, 28, "", "book", 1, null`);
    try {
      await turned(p, 'toCfi("c2.xhtml")');
      await turned(p, 'next()');
      const cfi = await p.evaluate(() => {
        const views = [];
        rendition.views().forEach((v) => views.push(v));
        const view = views.find((v) => v.contents);
        const doc = view.contents.document;
        const frame = view.iframe.getBoundingClientRect();
        const walker = doc.createTreeWalker(doc.body, NodeFilter.SHOW_TEXT);
        // Two characters well inside the page on screen; a paragraph can
        // start on the page before.
        for (let node = walker.nextNode(); node; node = walker.nextNode()) {
          for (let at = 0; at + 2 <= node.data.length; at++) {
            if (!node.data.slice(at, at + 2).trim()) continue;
            const range = doc.createRange();
            range.setStart(node, at);
            range.setEnd(node, at + 2);
            const r = range.getBoundingClientRect();
            const [x, y] = [r.left + frame.left, r.top + frame.top];
            if (x > 40 && x < innerWidth - 40 && y > 80 && y < innerHeight - 80) {
              const cfi = view.contents.cfiFromRange(range);
              addHighlight(cfi, '#FFEB3B', '0.4', range.toString());
              return cfi;
            }
          }
        }
        return null;
      });
      expect(cfi, 'no text on the page to highlight');
      const wrong = [];
      for (const [step, size] of [['as drawn', null], ['sideways', [800, 412]], ['upright again', [412, 800]]]) {
        if (size) {
          await p.setViewportSize({ width: size[0], height: size[1] });
          await settle(p);
        }
        const off = await p.evaluate(marksOff);
        if (off) wrong.push(`${step}: ${off}`);
      }
      expect(wrong.length === 0, `marks off their text (dx, dy, dw, dh): ${wrong.join('; ')}`);
    } finally {
      await p.close();
    }
  }],

  ['a highlight is drawn on its text however the reader comes to its chapter', async () => {
    // epub.js draws a chapter's marks before the chapter has the reader's
    // text size and spacing, and then again only if its page count changes.
    const wrong = [];
    for (const mode of ['vertical-rl', 'horizontal-tb']) {
      const dir = mode === 'vertical-rl' ? 'rtl' : 'ltr';
      for (const [flow, twoPage, size] of layouts) {
        const p = await openBook('book.epub',
          `"", "${dir}", "${flow}", false, "17", "#000000", null, 28, 28, "${mode}", "book", 1, null, ${twoPage ? 600 : null}`, size);
        try {
          const [one, two] = await highlightLastParagraphs(p);
          // Already as the chapter is shown: a mark that jumps is seen.
          await p.evaluate(`rendition.on('displayed', () => { window.__shown = (${marksOff})(); })`);
          for (const js of [`toCfi("${two}")`, `toCfi("${one}")`, 'next()', 'previous()']) {
            // In scroll view next() moves on by a screen before the chapter.
            await turned(p, js);
            const off = await p.evaluate(`window.__shown || (${marksOff})()`);
            if (off) wrong.push(`${mode} ${flow}${twoPage ? ' two pages' : ''}, ${js}: ${off}`);
          }
          expect(p.thrown.length === 0, `the page threw ${p.thrown.join(' | ')}`);
        } finally {
          await p.close();
        }
      }
    }
    expect(wrong.length === 0, `marks off their text (dx, dy, dw, dh): ${wrong.join('; ')}`);
  }],

  ['a highlight stays on its text when the text moves under it, and a page turn does not draw it again', async () => {
    // What moves a chapter's text while it is on screen: furigana that comes,
    // goes or changes, a font or a picture that arrives late.
    const p = await openBook('book.epub', `"", "ltr", "paginated", false, "17", "#000000", null, 28, 28, "horizontal-tb", "book", 1, null`);
    try {
      await serveLate(p);
      await highlightLastParagraphs(p);
      await settle(p);
      const at = inChapter(
        'const box = doc.body.lastElementChild.getBoundingClientRect(); return [box.left, box.top, box.right, box.bottom].join();');
      const soon = (js) => p.waitForFunction(js, null, { timeout: 3000 }).then(() => true, () => false);
      const wrong = [];
      for (const [what, js] of [
        ['furigana made longer', inChapter(`doc.querySelector('rt').firstChild.nodeValue = 'かんじ'.repeat(30);`)],
        ['furigana hidden', 'setFuriganaMode("hide")'],
        ['furigana shown', 'setFuriganaMode("book")'],
        ['furigana made', 'setFuriganaMode("all")'],
        ['a late picture', inChapter(latePicture)],
        ['a late font', inChapter(lateFont)],
      ]) {
        const before = await p.evaluate(at);
        await p.evaluate(js);
        expect(await soon(`${at} !== '${before}'`), `${what}: the text did not move, so this checks nothing`);
        if (!await soon(`(${marksOff})() === null`)) wrong.push(`${what}: ${await p.evaluate(marksOff)}`);
      }
      expect(wrong.length === 0, `marks off their text (dx, dy, dw, dh): ${wrong.join('; ')}`);

      const drawn = () => p.evaluate(() => {
        const marks = [];
        rendition.views().forEach((view) => marks.push(...Object.values(view.highlights).map((h) => h.element)));
        const same = window.__drawn?.length === marks.length && marks.every((m, i) => m === window.__drawn[i]);
        window.__drawn = marks;
        return same;
      });
      await settle(p);
      await drawn();
      await turned(p, 'next()');
      expect(await drawn(), 'a page turn inside the chapter drew its highlight again');
      expect(p.thrown.length === 0, `the page threw ${p.thrown.join(' | ')}`);
    } finally {
      await p.close();
    }
  }],

  ['text that moves under the reader is shown to its end, and the place stays on screen', async () => {
    // Chapter one opened on its last page. Furigana, a picture or a font that
    // comes then makes it a page longer, or takes one away: epub.js did not
    // see that, and next() went on to chapter two.
    const css = JSON.stringify({ 'body, body :not(rt):not(rp)': { 'line-height': '1.2 !important' } });
    const answerLate = `(() => {
      const call = window.flutter_inappwebview.callHandler;
      window.flutter_inappwebview.callHandler = function (name) {
        const reply = call.apply(this, arguments);
        return name !== 'generateFurigana' ? reply
          : reply.then((r) => new Promise((resolve) => setTimeout(() => resolve(r), 60)));
      };
    })()`;
    const wrong = [];
    for (const mode of ['vertical-rl', 'horizontal-tb']) {
      for (const [flow, twoPage, size] of layouts) {
        const args = (cfi, theme, furigana) =>
          `"${cfi}", "${mode === 'vertical-rl' ? 'rtl' : 'ltr'}", "${flow}", false, "20", "#000000", ${theme}, 28, 28, "${mode}", "${furigana}", 1, null, ${twoPage ? 600 : null}`;
        // Its last page: one turn back from chapter two.
        const lastPage = async (theme, furigana) => {
          const p = await openBook('book.epub', args('', theme, furigana), size);
          try {
            await turned(p, 'toCfi("c2.xhtml")');
            await turned(p, 'previous()');
            return (await lastRelocated(p)).startCfi;
          } finally {
            await p.close();
          }
        };
        const plain = await lastPage(css, 'book');
        const moves = [['furigana that comes late', 'all', css, null]];
        if (flow === 'paginated' && !twoPage) {
          moves.push(['furigana switched on', 'book', css, 'setFuriganaMode("all")'],
            ['furigana switched off', 'all', css, 'setFuriganaMode("book")'],
            ['a late picture', 'book', css, inChapter(latePicture)], ['a late font', 'book', 'null', inChapter(lateFont)]);
        }
        for (const [what, furigana, theme, js] of moves) {
          const place = what === 'furigana switched off' ? await lastPage(css, 'all')
            : theme === css ? plain : await lastPage(theme, 'book');
          const p = await openBook('book.epub', args(place, theme, furigana), size, js === null ? answerLate : null);
          try {
            const label = `${mode} ${flow}${twoPage ? ' two pages' : ''}, ${what}`;
            await serveLate(p);
            if (js) {
              await settle(p);
              await p.evaluate(js);
            }
            await new Promise((resolve) => setTimeout(resolve, js && js.includes('late') ? 700 : 200));
            await settle(p);
            const seen = new Set();
            const { shown, total, placeAt } = await p.evaluate(charsShown);
            if (!shown.includes(placeAt)) wrong.push(`${label}: shows ${shown[0]} to ${shown.at(-1)}, the place is ${placeAt}`);
            shown.forEach((n) => seen.add(n));
            for (let turns = 0; turns < 9; turns++) {
              await turned(p, 'next()', 'relocated');
              if (await p.evaluate(() => rendition.getContents()[0].sectionIndex) !== 0) break;
              (await p.evaluate(charsShown)).shown.forEach((n) => seen.add(n));
            }
            const missed = Array.from({ length: total }, (_, n) => n).filter((n) => n >= placeAt && !seen.has(n));
            if (missed.length) wrong.push(`${label}: characters ${missed[0]} to ${missed.at(-1)} of ${total} never shown`);
            expect(p.thrown.length === 0, `the page threw ${p.thrown.join(' | ')}`);
          } finally {
            await p.close();
          }
        }
      }
    }
    // Come to from chapter two, with furigana that comes late: a jump to a
    // place on a page, a page back to the chapter's end, and a link to an anchor.
    for (const mode of ['vertical-rl', 'horizontal-tb']) {
      const p = await openBook('book.epub',
        `"epubcfi(/6/4!/4/2/1:0)", "${mode === 'vertical-rl' ? 'rtl' : 'ltr'}", "paginated", false, "20", "#000000", ${css}, 28, 28, "${mode}", "all", 1, null`, undefined, answerLate);
      try {
        await p.evaluate(`void rendition.hooks.content.register((c) => { c.document.querySelectorAll('p')[5].id = 'q'; })`);
        for (const [js, target] of [
          ['toCfi("epubcfi(/6/2!/4/14/1:100)")', 1213],
          ['previous()', 1664],
          ['toCfi("c1.xhtml#q")', 1113],
        ]) {
          await p.evaluate('toCfi("c2.xhtml")');
          await settle(p);
          // So that its furigana is late again: chapter two has the same sentences.
          await p.evaluate('_furiganaCache.clear()');
          await p.evaluate(js);
          await new Promise((resolve) => setTimeout(resolve, 700));
          const { shown } = await p.evaluate(charsShown);
          const { href } = await lastRelocated(p);
          if (href !== 'c1.xhtml' || !shown.includes(target)) wrong.push(`${mode}, ${js}: shows ${shown[0]} to ${shown.at(-1)} of ${href}, not ${target}`);
        }
      } finally {
        await p.close();
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a page turned just as the text moves is turned once, and skips nothing', async () => {
    const wrong = [];
    // The space above the text before and after: it moves by most of a page.
    for (const [js, from, to] of [['next()', 0, 300], ['next()', 300, 0], ['previous()', 0, 300]]) {
      const p = await openBook('book.epub',
        `"", "rtl", "paginated", false, "24", "#000000", null, 28, 28, "vertical-rl", "book", 1, null`);
      try {
        const above = (px) => `doc.querySelector('h1').style.blockSize = '${px}px';`;
        await p.evaluate(inChapter(above(from)));
        await settle(p);
        await turned(p, 'next()');
        await turned(p, 'next()');
        const before = await p.evaluate(charsShown);
        const start = await p.evaluate(() => window.__calls.length);
        await p.evaluate(inChapter(`${above(to)} setTimeout(() => ${js}, 0);`));
        await settle(p);
        const turns = await p.evaluate((f) => window.__calls.slice(f).filter((c) => c.name === 'pageChars').length, start);
        const after = await p.evaluate(charsShown);
        const [first, last] = [after.shown[0], after.shown.at(-1)];
        // On, it goes on without a gap where the last page seen ended.
        const isRight = js === 'next()'
          ? first <= before.shown.at(-1) + 1 && last > before.shown.at(-1)
          : first < before.shown[0];
        if (turns !== 1 || !isRight) wrong.push(`${js}, ${from} to ${to} px: ${turns} turns, from ${before.shown[0]}-${before.shown.at(-1)} to ${first}-${last}`);
      } finally {
        await p.close();
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a page with only a picture stays when the text moves, and is turned from', async () => {
    const wrong = [];
    for (const mode of ['vertical-rl', 'horizontal-tb']) {
      for (const picture of [0, 1, 2, 3]) {
        // Turned from once all furigana is in, or as it comes.
        for (const js of picture ? [''] : ['', 'next()', 'previous()']) {
          const page = await openPicture(picture, mode, 'all', wrong, holdFurigana);
          const { p, see, check } = page;
          try {
            const { placeAt: at } = await see(); // how many characters come before it
            if (!js) {
              // Two pages leave a pin of epub.js's behind, of a view that is gone.
              for (const [width, height] of [[900, 640], [412, 800]]) {
                await p.setViewportSize({ width, height });
                await settle(p);
              }
              await p.evaluate('__release(0)');
              await settle(p);
              await page.isPicture('with furigana');
              await turnFromPicture(page);
              continue;
            }
            await p.evaluate(`__release(0); setTimeout(() => ${js}, 20)`);
            await settle(p);
            let { shown, is } = await see();
            if (js === 'next()') check(js, is, shown[0] === at);
            else {
              let last = shown[0] - 1;
              for (let turns = 0; shown.length && shown[0] <= last + 1 && turns < 4; turns++) {
                last = shown.at(-1);
                await turned(p, 'next()', 'relocated');
                ({ shown, is } = await see());
              }
              check(`${js} and on from there to character ${last} of ${at}`, is, last === at - 1 && is === '0');
            }
          } finally {
            await p.close();
          }
        }
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a long chapter is not measured for each part of its furigana', async () => {
    // Measuring goes over all text before the page. Done for each answer it
    // held taps up for seconds.
    for (const [mode, dir] of [['vertical-rl', 'rtl'], ['horizontal-tb', 'ltr']]) {
      const p = await openBook('many_lines.epub',
        `"epubcfi(/6/2!/4/600/1:0)", "${dir}", "paginated", false, "18", "#000000", {"body, body :not(rt)":{"line-height":"1.2 !important"}}, 28, 28, "${mode}", "all", 1, null`,
        undefined, holdFurigana);
      try {
        await settle(p);
        await p.evaluate(() => {
          window.__measured = 0;
          const measure = rendition.manager.currentLocation;
          rendition.manager.currentLocation = function () {
            window.__measured++;
            return measure.apply(this, arguments);
          };
        });
        const all = p.evaluate('__release(60)');
        const start = await p.evaluate(() => window.__calls.length);
        for (let i = 0; i < 3; i++) {
          await new Promise((resolve) => setTimeout(resolve, 300));
          await p.evaluate('next()');
        }
        const answers = await all;
        await settle(p);
        const measured = await p.evaluate('__measured');
        expect(answers >= 12, `only ${answers} answers with furigana`);
        // To report the turns, and once all furigana is in.
        expect(measured <= 4, `${mode}: measured ${measured} times for ${answers} answers and 3 page turns`);
        const turns = await p.evaluate((f) => window.__calls.slice(f).filter((c) => c.name === 'pageChars').length, start);
        const { shown, placeAt } = await p.evaluate(charsShown);
        expect(turns === 3 && shown.includes(placeAt), `${mode}: ${turns} turns, shows ${shown[0]} to ${shown.at(-1)}, the place is ${placeAt}`);
        // Each Range is updated with every change to the text, until it is collected.
        const ranges = await p.evaluate(() => {
          const doc = rendition.getContents()[0].document;
          let n = 0;
          doc.createRange = () => { n++; return Document.prototype.createRange.call(doc); };
          rendition.currentLocation();
          delete doc.createRange;
          return n;
        });
        expect(ranges < 50, `${mode}: ${ranges} ranges made to measure the chapter once`);
      } finally {
        await p.close();
      }
    }
  }],

  // epub.js took the strip to be as long as at the last report, and the bridge
  // looked for more text only when the page reported last was the chapter's last.
  ...[['vertical-rl', 'rtl'], ['horizontal-tb', 'ltr']].map(([mode, dir]) => [
    `a chapter is read to its last line while its furigana comes, from any page near its end (${mode})`,
    async () => {
      const wrong = [];
      // How many pages before the last (null: the last, turned back to from
      // chapter two), how many answers are still to come, on which it depends
      // where the reader's page is in the strip, and the first turn. Two at once
      // are made after the text has moved, or as it does.
      const runs = [[0, 1], [1, 2], [2, 3], [2, 2], [3, 5], [null, 2], [2, 1, 'next(); next()'],
        [2, 1, 'next(); setTimeout(next, 40)'], [1, 1, 'next(); next()', true]];
      for (const twoPage of [false, true]) {
        for (const [back, keep, js, isAsItMoves] of twoPage ? runs.slice(0, 3) : runs) {
          const label = `${twoPage ? 'two pages, ' : ''}${back === null ? 'back on the last page' : `${back} before the last`}, ${js ?? 'next()'} with ${keep} to come${isAsItMoves ? ' as the text moves' : ''}`;
          const p = await openBook('many_lines.epub',
            `"epubcfi(/6/2!/4/1202/1:0)", "${dir}", "paginated", false, "18", "#000000", {"body, body :not(rt)":{"line-height":"1.2 !important"}}, 28, 28, "${mode}", "all", 1, null, ${twoPage ? 600 : null}`,
            twoPage ? [900, 600] : undefined, holdFurigana);
          try {
            if (back === null) {
              await turned(p, 'toCfi("c2.xhtml")');
              await turned(p, 'previous()');
            } else {
              for (let i = 0; i <= back; i++) await turned(p, 'previous()');
              await turned(p, 'next()');
            }
            let from = (await p.evaluate(charsShown)).placeAt;
            // The characters on each page turned to in chapter one, also one that the next turn follows at once.
            await p.evaluate(`(() => {
              const next = rendition.manager.next;
              window.__seen = new Set();
              window.__see = () => {
                if (rendition.getContents()[0]?.sectionIndex === 0) (${charsShown})().shown.forEach((n) => __seen.add(n));
              };
              rendition.manager.next = function () {
                const turn = next.apply(this, arguments);
                __see();
                return turn;
              };
            })()`);
            if (isAsItMoves) await p.evaluate(`__see(); ${js}; void __release(0, 1)`);
            else {
              await p.evaluate(`__release(40, ${keep})`);
              await settle(p);
              // The chapter's last page stays the last, wherever that is now.
              if (back === null) from = (await p.evaluate(charsShown)).shown[0];
              await p.evaluate(`__see(); ${js ?? ''}`);
            }
            await settle(p);
            for (let turns = 0; turns < 30; turns++) {
              if (await p.evaluate(() => rendition.getContents()[0]?.sectionIndex !== 0)) break;
              await p.evaluate('__see()');
              await turned(p, 'next()', 'relocated');
            }
            // The chapter has a title of three characters and 600 times 48.
            const seen = new Set(await p.evaluate(() => [...window.__seen]));
            const missed = Array.from({ length: 28803 }, (_, n) => n).filter((n) => n >= from && !seen.has(n));
            if (missed.length) wrong.push(`${label}: from ${from}, ${missed[0]} to ${missed.at(-1)} never shown`);
            expect(p.thrown.length === 0, `the page threw ${p.thrown.join(' | ')}`);
          } finally {
            await p.close();
          }
        }
      }
      expect(wrong.length === 0, wrong.join('; '));
    },
  ]),

  ['a page back while furigana comes goes to the start of the chapter when that is on it', async () => {
    const wrong = [];
    for (const [mode, dir] of [['vertical-rl', 'rtl'], ['horizontal-tb', 'ltr']]) {
      const p = await openBook('many_lines.epub',
        `"", "${dir}", "paginated", false, "17", "#000000", {"body, body :not(rt)":{"line-height":"1.2 !important"}}, 28, 28, "${mode}", "all", 1, null`,
        undefined, holdFurigana);
      try {
        // A jump to the first page's last character: a title of three, then paragraphs of 48.
        const at = (await p.evaluate(charsShown)).shown.at(-1) - 3;
        await turned(p, `toCfi("epubcfi(/6/2!/4/${4 + 2 * Math.floor(at / 48)}/1:${at % 48})")`);
        // It moves to the second page, at this text size.
        await p.evaluate('__release(0, 1)');
        await settle(p);
        const before = await p.evaluate(charsShown);
        expect(before.shown[0] > 0 && before.shown.includes(at + 3), `${mode}: shows ${before.shown[0]} to ${before.shown.at(-1)}, not ${at + 3}`);
        await p.evaluate('previous()');
        await settle(p);
        const { shown } = await p.evaluate(charsShown);
        if (shown[0] !== 0) wrong.push(`${mode}: from ${before.shown[0]} to ${shown[0]}`);
      } finally {
        await p.close();
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a page turned as the last furigana comes is counted once', async () => {
    const wrong = [];
    for (const [mode, dir] of [['vertical-rl', 'rtl'], ['horizontal-tb', 'ltr']]) {
      const p = await openBook('many_lines.epub',
        `"epubcfi(/6/2!/4/600/1:0)", "${dir}", "paginated", false, "18", "#000000", {"body, body :not(rt)":{"line-height":"1.2 !important"}}, 28, 28, "${mode}", "all", 1, null`,
        undefined, holdFurigana);
      try {
        const pages = () => p.evaluate(() => rendition.location.end.displayed.total);
        const first = await pages();
        await p.evaluate('__release(0, 1)');
        await settle(p);
        await p.evaluate('__release(0, 0, false)');
        await settle(p);
        if (await pages() <= first) wrong.push(`${mode}: ${await pages()} pages with furigana, ${first} without`);
        // From here on as if more came.
        for (const ms of [20, 10, 0]) {
          const before = await p.evaluate(charsShown);
          const start = await p.evaluate(() => window.__calls.length);
          await p.evaluate(`_onTextMoved(); setTimeout(() => next(), ${ms})`);
          await settle(p);
          const turns = await p.evaluate((f) => window.__calls.slice(f).filter((c) => c.name === 'pageChars').length, start);
          const after = await p.evaluate(charsShown);
          if (turns !== 1 || after.shown[0] !== before.shown.at(-1) + 1) {
            wrong.push(`${mode}, ${ms} ms before the turn: counted ${turns} times, from ${before.shown.at(-1)} to ${after.shown[0]}`);
          }
        }
      } finally {
        await p.close();
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a page turned right after a jump is not taken back when the text moves', async () => {
    const wrong = [];
    for (const [mode, dir] of [['vertical-rl', 'rtl'], ['horizontal-tb', 'ltr']]) {
      for (const [ms, twoPage] of [[0, false], [40, false], [0, true], [40, true]]) {
        // Two pages show all of chapter two.
        const p = await openBook('book.epub',
          `"epubcfi(${twoPage ? '/6/2' : '/6/4'}!/4/2/1:0)", "${dir}", "paginated", false, "20", "#000000", {"body, body :not(rt)":{"line-height":"1.2 !important"}}, 28, 28, "${mode}", "all", 1, null, ${twoPage ? 600 : null}`,
          twoPage ? [900, 600] : undefined, holdFurigana);
        try {
          const target = 'epubcfi(/6/2!/4/10/1:100)'; // character 661 of chapter one
          // The furigana waits until the page turned to is reported: on a slow
          // machine it came before that, and the place was then the start of that page.
          await turned(p, `_furiganaCache.clear(); toCfi("${target}"); setTimeout(() => next(), ${ms})`);
          await p.evaluate('__release(30)');
          await settle(p);
          const { shown, placeAt } = await p.evaluate(charsShown);
          if (placeAt <= 661 || !shown.includes(placeAt)) wrong.push(`${mode}${twoPage ? ', two pages' : ''}, turned after ${ms} ms: shows ${shown[0]} to ${shown.at(-1)}, the place is ${placeAt}`);
        } finally {
          await p.close();
        }
      }
    }
    expect(wrong.length === 0, wrong.join('; '));
  }],

  ['a page taken down leaves nothing behind that reads it', async () => {
    // A page measures itself a frame after its size changes
    // (Contents.resizeObservers()) and reads the selection 250 ms after it
    // changes (onSelectionChange()). A re-layout took the page down in
    // between (DefaultViewManager.resize() clears every view), and the late
    // call then read a window whose iframe was gone: Android 14's WebView
    // (Chromium 113) threw "this.window.getComputedStyle is not a function".
    // This Chrome answers such a call, so the check records the call itself.
    const p = await openBook('book.epub', `"", "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null`);
    try {
      const late = await p.evaluate(async () => {
        const calls = [];
        for (const name of ['resizeCheck', 'triggerSelectedEvent']) {
          const run = ePub.Contents.prototype[name];
          ePub.Contents.prototype[name] = function (...args) {
            if (!this.document.defaultView) calls.push(name);
            return run.apply(this, args);
          };
        }
        const contents = rendition.getContents()[0];
        const root = contents.document.documentElement;
        await new Promise((resolve) => {
          // Observers are told in the order they were made, so this runs
          // after the page's own has asked for its frame.
          const after = new ResizeObserver(() => {
            after.disconnect();
            rendition.manager.clear();
            resolve();
          });
          contents.document.dispatchEvent(new Event('selectionchange'));
          root.style.width = `${root.clientWidth + 10}px`;
          after.observe(root);
        });
        await new Promise((resolve) => setTimeout(resolve, 400));
        return calls;
      });
      expect(late.length === 0 && p.thrown.length === 0,
        `ran after the page was taken down: ${[...late, ...p.thrown].join(' | ')}`);
    } finally {
      await p.close();
    }
  }],

  ['a first chapter named in Japanese opens from the chapter list, a link and a saved place', async () => {
    // japanese_name.epub (make_epub.py): chapter 1 is 第一章.xhtml, and
    // chapter 2 links to it as written and percent-encoded.
    const args = (cfi) => `${JSON.stringify(cfi)}, "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null`;
    const missed = [];
    let p = await openBook('japanese_name.epub', args(''));
    try {
      const index = () => p.evaluate(() => rendition.currentLocation().start?.index);
      const href = argOf(await p.evaluate(() => window.__calls), 'chapters')[0].href;
      expect(href === '第一章.xhtml', `the chapter list links chapter 1 as ${href}`);
      const lands = async (label, js) => {
        await turned(p, 'toCfi("c2.xhtml")');
        await turned(p, js).catch(() => {});
        if (await index() !== 0) missed.push(label);
      };
      for (const target of [href, encodeURI(href)]) await lands(`toCfi('${target}')`, `toCfi(${JSON.stringify(target)})`);
      for (const id of ['raw', 'encoded']) {
        await lands(`the ${id} link`, `rendition.getContents()[0].document.getElementById('${id}').click()`);
      }
    } finally {
      await p.close();
    }
    p = await openBook('japanese_name.epub', args('epubcfi(/6/2!/4/4/1:10)'));
    try {
      const at = await p.evaluate(() => rendition.currentLocation().start?.index);
      if (at !== 0) missed.push('a saved place');
    } finally {
      await p.close();
    }
    expect(missed.length === 0, `not in chapter 1 after: ${missed.join(', ')}`);
  }],

  ["the book's own furigana gets its small kana, and gives it back when turned off", async () => {
    // small_kana.epub opens on 合宿 with ruby kanji by kanji, 合[がつ]宿[しゆく],
    // then 規約[きやく] and 結[けつ]婚[こん]. MeCab starts out not up, so Dart
    // answers null.
    const args = `"", "rtl", "paginated", false, "18", "#000000", null, 28, 28, "", "book", 1, null, undefined, true`;
    const p = await openBook('small_kana.epub', args, undefined, 'window.__mecabReady = false');
    const asked = () => p.evaluate(() => window.__calls.filter((c) => c.name === 'smallKanaRuby').length);
    const rts = () => p.evaluate(() =>
      [...rendition.getContents()[0].document.querySelectorAll('rt')].map((rt) => rt.textContent).join(' '));
    try {
      await p.waitForFunction(`window.__calls.some((c) => c.name === 'smallKanaRuby')`, null, { timeout: 5000 });
      const blocks = await p.evaluate(() => window.__calls.find((c) => c.name === 'smallKanaRuby').args[0]);
      const block = blocks.find((b) => b.text.includes('合宿'));
      expect(block, `no block with 合宿 was sent: ${JSON.stringify(blocks)}`);
      const at = block.text.indexOf('合宿');
      // こん has no kana that could be small, but 結 is only read with it.
      const kekkon = block.text.indexOf('結婚');
      const want = [
        { start: at, end: at + 1, rt: 'がつ' },
        { start: at + 1, end: at + 2, rt: 'しゆく' },
        { start: block.text.indexOf('規約'), end: block.text.indexOf('規約') + 2, rt: 'きやく' },
        { start: kekkon, end: kekkon + 1, rt: 'けつ' },
        { start: kekkon + 1, end: kekkon + 2, rt: 'こん' },
      ];
      expect(JSON.stringify(block.runs) === JSON.stringify(want), `sent ${JSON.stringify(block.runs)}`);
      expect(await rts() === 'がつ しゆく きやく けつ こん', `changed without an answer: ${await rts()}`);

      // MeCab is up now: turning it on again asks again, and the answer goes in.
      await p.evaluate(() => { window.__mecabReady = true; });
      const before = await asked();
      await p.evaluate('setSmallKanaFurigana(true)');
      await p.waitForFunction((n) => window.__calls.filter((c) => c.name === 'smallKanaRuby').length > n,
        before, { timeout: 3000 });
      await p.waitForFunction(() =>
        [...rendition.getContents()[0].document.querySelectorAll('rt')].some((rt) => rt.textContent === 'がっ'),
        null, { timeout: 3000 });
      expect(await rts() === 'がっ しゅく きやく けっ こん', `after the answer: ${await rts()}`);

      await p.evaluate('setSmallKanaFurigana(false)');
      expect(await rts() === 'がつ しゆく きやく けつ こん', `turned off: ${await rts()}`);
      expect(p.thrown.length === 0, p.thrown.join(' | '));
    } finally {
      await p.close();
    }
  }],

];

inOrder.push(
  ['every handler the page calls is registered in Dart', async () => {
    // The calls seen so far, and every name written in reader_bridge.js.
    const source = fs.readFileSync(path.join(viewer, 'reader_bridge.js'), 'utf8');
    const called = new Set([
      ...(await calls(0)).map((c) => c.name),
      ...matches(source, /(?:callDart|callDartAsync|callHandler)\(\s*'(\w+)'/g),
    ]);
    const missing = [...called].filter((name) => !registered.has(name));
    expect(missing.length === 0, `not registered in custom_epub_viewer.dart: ${missing.join(', ')}`);
  }],

  ['every bridge function Dart calls is defined', async () => {
    expect(dartCalls.size > 0, 'found no bridge calls in the Dart files');
    const missing = await page.evaluate((fns) => fns.filter((f) => typeof window[f] !== 'function'), [...dartCalls]);
    expect(missing.length === 0, `called from Dart but not defined: ${missing.join(', ')}`);
  }],

  ['the page throws no uncaught errors', async () => {
    expect(pageErrors.length === 0, pageErrors.join(' | '));
  }],

  ['next() shows every page of a chapter before the next one', async () => {
    // The book again, in horizontal text. A page turn there lands on the
    // nearest device pixel, and epub.js added that error up turn by turn
    // until it left each chapter from its second to last page.
    await page.goto('http://viewer.localhost/reader.html');
    await until(0, `c.name === 'readyToLoad'`);
    const bytes = fs.readFileSync(path.join(here, 'book.epub'));
    await page.evaluate(`beginEpubTransfer(${bytes.length}); appendEpubChunk('${bytes.toString('base64')}')`);
    // What Dart sends with vertical text off: ltr and horizontal-tb.
    await page.evaluate(`loadBook("", "ltr", "paginated", false, "28", "#000000", null, 28, 28, "horizontal-tb", "off", 1, null)`);
    await until(0, `c.name === 'pageChars'`, 15000);
    const [pages, total] = await chapterStarts(page);
    const all = Array.from({ length: total }, (_, i) => i + 1).join();
    expect(total >= 3 && pages.join() === all, `chapter 1 showed pages ${pages.join()} of ${total}`);
  }],
);

const total = inOrder.length + onOwnPages.length;
let passed = 0;
// `isShared`: it runs on the page that all share, whose calls are printed.
async function run([name, body], isShared) {
  const from = isShared ? await mark() : 0;
  let problem = null;
  try {
    await body(from);
    passed++;
  } catch (e) {
    problem = e.message.split('\n')[0];
  }
  const sent = isShared && seq(await calls(from));
  console.log(`${problem ? 'FAIL' : 'PASS'}  ${name}${sent ? `\n      calls: ${sent}` : ''}`);
  if (problem) console.log(`      ${problem}`);
}
try {
  for (const check of inOrder) {
    await run(check, true);
    if (!firstPage) break; // the rest needs a book on screen
  }
  const oneByOne = async () => {
    while (onOwnPages.length) await run(onOwnPages.shift(), false);
  };
  if (firstPage) await Promise.all([oneByOne(), oneByOne(), oneByOne(), oneByOne()]);
} finally {
  await browser.close();
}
console.log(`${passed} of ${total} checks passed in ${(Date.now() - started) / 1000} s`);
process.exitCode = passed === total ? 0 : 1;
