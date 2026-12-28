// Clean epub.js bridge — all page navigation driven by Dart.
// No custom swipe detection. No rendition method overrides.
// snap: false — epub.js does NOT handle any gestures.

var book = ePub();
var rendition;
var displayed;
var chapters = [];
var hasSelection = false;
var currentMargins = { horizontal: 28, vertical: 28 };
var _lastTappedBlock = null;       // block element from last getTextAtPoint
var _lastTappedDoc = null;         // document from last getTextAtPoint
var _currentWordHighlightCfi = null; // CFI of current word highlight
var _highlightPressTs = 0;           // When a long press last opened a highlight
var _disableLinks = false;           // When true, links trigger dictionary instead of navigating
var _furiganaMode = 'book';          // 'hide' | 'book' | 'all' | 'aboveLevel' | 'wanikani'
var _furiganaProcessedDocs = new WeakSet(); // iframe documents already processed
var _smallKanaFurigana = false;      // The book's own furigana with its small kana (setSmallKanaFurigana)
// Armed by navigation (initial display, page turns, TOC/CFI/progress jumps)
// and consumed by the next 'relocated' event. Re-layout relocations (font
// size, margins, rotation → resize + re-display of the same page) never arm
// it, so they cannot inflate the reading-stats character count.
var _pendingNavChars = false;
// Counts the reader's navigations (page turns, jumps, links), so what one
// leaves for later (previous()'s snap to a chapter's last page) can tell
// that another has started since. Re-layouts are not navigations.
var _navigations = 0;
// The reader's place is rendition.place: the start last reported to Dart,
// which Dart saves and reopens at. Only the reader moves it (a page turn, a
// jump, scrolling). Anything else that lays the book out again (a resize or
// rotation, font size, margins, the book reopened in another mode) sets
// _holdPlace until the reader takes over (unpinScroll()). See keepPlace().
var _holdPlace = false;
// Scroll view: each chapter is one strip scrolled natively (epub.js
// 'scrolled' flow) instead of pages. Set by loadBook from its flow argument.
var _scrollView = false;
// Scroll view reading stats: the furthest end CFI already counted in the
// current section ({ index, cfi }), so scrolling back or settling twice on
// the same text never counts it again.
var _scrollCountedEnd = null;
// The writing mode Dart gives the book's text, or null for the book's own
// (forceSectionWritingMode() below). A fixed-layout book is never turned
// vertical ([MEKURU PATCH] in Rendition.start(), epub.js).
window._forcedWritingMode = null;
// Number of stacked text blocks per page for vertical writing modes
// (1 = full-height lines, 2 = top/bottom split). Read by the epub.js
// [MEKURU PATCH] in Contents.columns().
window._verticalBlockCount = 1;

// ── Document language ────────────────────────────────────────────────

// Chinese and Japanese fonts draw some shared Han characters differently
// (直, 骨, 角). The WebView picks the face from the document language, and a
// section that declares none follows the system locale, which on an English
// device means the Chinese glyphs. Screen readers also pick their voice from
// it. Such a section gets the book's language, else Japanese; a declared one
// is kept, so a Chinese book stays Chinese. A section is shown as HTML, where
// only `lang` names the language: one declared as `xml:lang` alone, as many
// EPUBs have it, is given as `lang` too. Done before epub.js serializes the
// section into the iframe, so the first layout already uses the right fonts.
// Attributes only: the node tree, and so every CFI, is unchanged.
function tagSectionLanguage(doc) {
  var root = doc.documentElement;
  if (root.getAttribute('lang')) return;
  var metadata = book.packaging && book.packaging.metadata;
  root.setAttribute('lang',
    root.getAttribute('xml:lang') || (metadata && metadata.language) || 'ja');
}

book.spine.hooks.content.register(tagSectionLanguage);

// The writing mode Dart gives the book's text in place of its own
// (writingModeOverride in book_reading_config.dart), as important inline
// style on the root and the body, which beats the book's stylesheets. Set
// before epub.js serializes the section, so the axis epub.js reads from the
// root and its first layout already follow it. Attributes only, as above.
function forceSectionWritingMode(doc) {
  var mode = window._forcedWritingMode;
  if (!mode) return;
  [doc.documentElement, doc.querySelector('body')].forEach(function (el) {
    if (!el || !el.style) return;
    el.style.setProperty('writing-mode', mode, 'important');
    el.style.setProperty('-webkit-writing-mode', mode, 'important');
  });
}

book.spine.hooks.content.register(forceSectionWritingMode);

// A book can give its root a box of its own: the IDPF's Kusamakura sample
// has html { margin: auto 1em; padding: 1em 0; max-height: 28em }. epub.js
// sizes the body and pages the root's whole height, so that root sat in the
// middle of its chapter's pages, which came up blank or cut lines in two.
// The page's margins are the reader's, so the root's own box goes before
// epub.js lays the section out. A fixed-layout book's pages are drawn for
// their size and keep it. Attributes only, as above.
function resetSectionRootBox(doc) {
  if (rendition && rendition.settings.layout === 'pre-paginated') return;
  var style = doc.documentElement.style;
  if (!style) return;
  style.setProperty('margin', '0', 'important');
  style.setProperty('padding', '0', 'important');
  style.setProperty('max-width', 'none', 'important');
  style.setProperty('max-height', 'none', 'important');
}

book.spine.hooks.content.register(resetSectionRootBox);

function callDart(name) {
  var args = Array.prototype.slice.call(arguments, 1);
  try {
    window.flutter_inappwebview.callHandler(name, ...args);
  } catch (e) {
    console.error('callDart error (' + name + '):', e);
  }
}

// Page-turn keys pressed while the page itself has keyboard focus, which on
// iOS it takes after a tap into the text (Flutter sees keys first
// otherwise). Dart turns the page, so the WebView must not scroll instead.
var PAGE_TURN_KEYS = ['ArrowLeft', 'ArrowRight', 'ArrowUp', 'ArrowDown', 'PageUp', 'PageDown', ' '];

function forwardPageTurnKey(e) {
  if (PAGE_TURN_KEYS.indexOf(e.key) === -1) return;
  e.preventDefault();
  callDart('pageKey', e.key, e.shiftKey);
}

document.addEventListener('keydown', forwardPageTurnKey);

function callDartAsync(name) {
  var args = Array.prototype.slice.call(arguments, 1);
  try {
    return Promise.resolve(
      window.flutter_inappwebview.callHandler(name, ...args)
    );
  } catch (e) {
    console.error('callDartAsync error (' + name + '):', e);
    return Promise.reject(e);
  }
}

// ── Book loading ──────────────────────────────────────────────────────

// The book bytes arrive from Dart in bounded base64 chunks (a single
// evaluateJavascript call with the whole book inlined OOMs on large
// EPUBs): beginEpubTransfer(totalBytes) preallocates the buffer,
// appendEpubChunk() decodes into it, then loadBook() consumes it.
var _epubBuf = null;
var _epubOffset = 0;

function beginEpubTransfer(totalBytes) {
  _epubBuf = new Uint8Array(totalBytes);
  _epubOffset = 0;
}

// Decodes one base64 chunk into buf at offset; returns the next offset.
function _decodeInto(buf, offset, base64) {
  var bin = atob(base64);
  for (var i = 0; i < bin.length; i++) buf[offset++] = bin.charCodeAt(i);
  return offset;
}

function appendEpubChunk(base64) {
  _epubOffset = _decodeInto(_epubBuf, _epubOffset, base64);
}

// A font the user added arrives the same way, before loadBook() or while a
// book is open: beginFontTransfer() + appendFontChunk(). Every chapter
// registers it under _userFontFamily (a new name per transfer, so two added
// fonts never collide); the theme CSS names that family.
var _userFontBuf = null;
var _userFontOffset = 0;
var _userFontFamily = null;

function beginFontTransfer(totalBytes, family) {
  _userFontBuf = new Uint8Array(totalBytes);
  _userFontOffset = 0;
  _userFontFamily = family;
}

function appendFontChunk(base64) {
  _userFontOffset = _decodeInto(_userFontBuf, _userFontOffset, base64);
}

// Back to a built-in font: later chapters stop parsing the added one, and
// the chapters on screen let go of it.
function clearUserFont() {
  _userFontBuf = null;
  _userFontFamily = null;
  var docs = _renderedIframeDocs();
  for (var i = 0; i < docs.length; i++) _dropUserFonts(docs[i]);
}

// One added font per chapter: each is a full copy of the font in memory.
function _dropUserFonts(doc) {
  if (!doc || !doc._mekuruUserFace) return;
  doc.fonts.delete(doc._mekuruUserFace);
  doc._mekuruUserFace = null;
}

// Names the family, so Dart can ignore a late failure of a replaced font.
function _reportUserFontFailed(family) {
  callDart('userFontFailed', family);
}

// Built with the chapter's own FontFace: a FontFace belongs to the window
// that made it, and each chapter is its own iframe.
function _registerUserFont(win, doc) {
  if (!_userFontBuf || !win || !win.FontFace || !doc || !doc.fonts) return;
  var family = _userFontFamily;
  _dropUserFonts(doc);
  try {
    var face = new win.FontFace(family, _userFontBuf);
    doc.fonts.add(face);
    doc._mekuruUserFace = face;
    face.loaded.then(null, function (e) {
      console.log('[EPUB_BRIDGE] user font failed to load: ' + e);
      _reportUserFontFailed(family);
    });
  } catch (e) {
    console.log('[EPUB_BRIDGE] user font rejected: ' + e);
    _reportUserFontFailed(family);
  }
}

// After a transfer while a book is open: the chapters already on screen.
function applyUserFont() {
  var docs = _renderedIframeDocs();
  for (var i = 0; i < docs.length; i++) _registerUserFont(docs[i].defaultView, docs[i]);
}

function loadBook(cfi, direction, flow, snap, fontSize, foregroundColor, customCss, horizontalMargin, verticalMargin, writingMode, furiganaMode, verticalBlocks, cachedLocations, twoPageMinWidth, smallKanaFurigana, progress) {
  if (typeof furiganaMode === 'string') _furiganaMode = furiganaMode;
  _smallKanaFurigana = smallKanaFurigana === true;
  _scrollView = (flow === 'scrolled');
  _twoPageMinWidth = typeof twoPageMinWidth === 'number' ? twoPageMinWidth : null;
  window._twoPage = twoPageAt(window.innerWidth);
  window._twoPageVertical = twoPageVerticalSupported();
  var uint8 = _epubBuf;
  _epubBuf = null;
  book.open(uint8);

  window._forcedWritingMode = writingMode || null;

  // Stacked block count for vertical text pagination (1 or 2).
  window._verticalBlockCount = (typeof verticalBlocks === 'number' && verticalBlocks >= 1)
    ? Math.floor(verticalBlocks) : 1;

  // Set initial margins from parameters
  if (typeof horizontalMargin === 'number') currentMargins.horizontal = horizontalMargin;
  if (typeof verticalMargin === 'number') currentMargins.vertical = verticalMargin;
  console.log('[EPUB_BRIDGE] initial margins h=' + currentMargins.horizontal + ' v=' + currentMargins.vertical);

  var options = {
    manager: 'default',
    flow: flow || 'paginated',
    spread: 'none',
    width: '100vw',
    height: '100vh',
    snap: false,
    allowScriptedContent: true,
    defaultDirection: direction || 'ltr'
  };
  if (window._twoPage) {
    // epub.js's own two-up layout. Dart already decided the page area is
    // wide enough, so epub.js's width test (800 px by default) must not.
    options.spread = 'auto';
    options.minSpreadWidth = 0;
    options.gap = twoPageGap();
  }
  rendition = book.renderTo('viewer', options);
  // A fixed-layout book keeps its own page handling.
  rendition.on('started', function () {
    if (window._twoPage && rendition.settings.layout === 'pre-paginated') {
      window._twoPage = false;
      applyTwoPageSpread(false);
      if (rendition.manager.isRendered()) rendition.manager.updateLayout();
    }
  });

  console.log('[EPUB_BRIDGE] rendition created with snap:false flow:' + (flow || 'paginated') + ' dir:' + (direction || 'ltr') + ' writingMode=' + window._forcedWritingMode + ' verticalBlocks=' + window._verticalBlockCount + ' twoPage=' + window._twoPage);
  console.log('[EPUB_BRIDGE] customCss: ' + JSON.stringify(customCss));

  // Apply initial theme
  updateTheme(foregroundColor, customCss);

  // Apply initial font size
  if (fontSize) {
    rendition.themes.fontSize(fontSize + 'px');
  }

  // Apply initial margins to .epub-container CSS before first display,
  // so Stage.size() reads the correct padding when calculating layout.
  applyMargins();

  // Display at CFI or beginning.
  // epub.js silently hangs when a spine item has no manifest entry (no href),
  // because rendition.display() never resolves or rejects. To avoid an
  // infinite loading spinner, when displaying from the start (no CFI) we
  // wait for the book to be ready, then check whether the default first
  // section has a valid href and skip to the first one that does.
  _pendingNavChars = true; // the initial display counts as a navigation
  // Reopened at a place (another mode, the library): show it, not move it.
  rendition.place = cfi || null;
  _holdPlace = !!cfi;
  if (cfi) {
    displayed = rendition.display(cfi);
  } else {
    // A server says how far along the book it was left, but not where. A
    // chapter that can't be read would never show: then it opens at its start.
    displayed = book.ready.then(function () {
      var chapter = progress > 0 && _chapterAt(progress);
      return chapter ? _placeIn(chapter, progress).catch(function (e) {
        console.warn('[EPUB_BRIDGE] opens at the start: ' + e);
      }) : null;
    }).then(function (place) {
      if (place) {
        _jumpedTo = place;
        return rendition.display(place);
      }
      var spine = book.spine;
      if (spine && spine.spineItems) {
        // Prefer the first *linear* item with an href. Non-linear sections
        // (e.g. InDesign covers with linear="no") have no next()/prev()
        // links in epub.js, so displaying one strands the reader — page
        // turning can never leave it. Fall back to the first item with an
        // href if nothing is linear.
        var fallback = -1;
        for (var i = 0; i < spine.spineItems.length; i++) {
          var spineItem = spine.spineItems[i];
          if (!spineItem.href) continue;
          if (spineItem.linear) {
            if (i > 0) {
              console.log('[EPUB_BRIDGE] skipping to first linear spine item at index ' + i);
            }
            return rendition.display(i);
          }
          if (fallback === -1) fallback = i;
        }
        if (fallback !== -1) {
          console.log('[EPUB_BRIDGE] no linear spine item found, displaying index ' + fallback);
          return rendition.display(fallback);
        }
      }
      return rendition.display();
    });
  }

  displayed.catch(function (err) {
    console.error('[EPUB_BRIDGE] display failed:', err);
  });

  // ── Events ────────────────────────────────────────────────────────

  rendition.on('displayed', function () {
    console.log('[EPUB_BRIDGE] displayed event fired');
    callDart('loaded');
    // WKWebView lays vertical text out once more after its page is shown.
    rendition.once('relocated', _followTextSoon);
  });

  rendition.on('rendered', function (section, view) {
    if (view.contents) _followText(view.contents);
  });

  // A resize, rotation, or new font size or margins (rendition.resize()).
  rendition.on('resized', function () {
    _holdPlace = true;
  });

  rendition.on('relocated', function (location) {
    if (!location || !location.start) return;
    location = _whereTargetIs(location);
    // A single-page spread has no `end`; the page is then its own end.
    var pageStart = location.start.cfi;
    var endCfi = location.end ? location.end.cfi : pageStart;
    // epub.js names a page by its text. One with only a picture gets the text
    // after it, or before it at a chapter's end; the picture is its place.
    var picture = _isShown(pageStart) ? null : _picturesShown()[0];
    if (picture) pageStart = endCfi = picture;
    _pageName = { byText: location.start.cfi, reported: pageStart };
    var start = { index: location.start.index, cfi: keepPlace(pageStart, endCfi) };
    _reportedScroll = stripScroll();
    // displayed.page (1-based) / total locates the page within the current
    // spine item; Readium locators want that as a 0-based fraction.
    var displayed = location.start.displayed;
    var hrefProgression = (displayed && displayed.total > 0)
      ? ((displayed.page - 1) / displayed.total)
      : null;
    callDart('relocated', {
      startCfi: start.cfi,
      // The page's own start, which a bookmark marks: startCfi is the place,
      // which keepPlace() can hold mid-page.
      pageStartCfi: pageStart,
      endCfi: endCfi,
      progress: _isCounted()
        ? book.locations.percentageFromCfi(start.cfi)
        : _uncountedProgress(start, hrefProgression || 0),
      href: location.start.href || null,
      hrefProgression: hrefProgression
    });
    if (_scrollView) {
      reportNewScrollChars(start, endCfi);
    } else if (_pendingNavChars) {
      _pendingNavChars = false;
      reportPageChars(start.cfi, endCfi);
    }
  });

  rendition.on('displayError', function (err) {
    console.log('[EPUB_BRIDGE] displayError event:', err);
    callDart('displayError', String(err || 'display error'));
  });

  // ── TOC ───────────────────────────────────────────────────────────

  book.loaded.navigation.then(function (toc) {
    chapters = parseToc(toc);
    console.log('[EPUB_BRIDGE] TOC parsed, ' + chapters.length + ' top-level chapters');
    callDart('chapters', chapters);
  }).catch(function (err) {
    console.error('[EPUB_BRIDGE] TOC loading failed:', err);
    callDart('chapters', []);
  });

  // ── Locations (for progress) ──────────────────────────────────────

  // Generating them loads every section of the book, so Dart saves them per
  // book and passes them back as cachedLocations (null when there are none
  // yet). A change to how they are made (the 1600 below, or epub.js) must
  // bump EpubLocationsCache.version.
  book.ready.then(function () {
    if (cachedLocations) {
      book.locations.load(cachedLocations);
      console.log('[EPUB_BRIDGE] locations loaded from cache');
      callDart('locationsReady');
      return;
    }
    book.locations.generate(1600).then(function () {
      console.log('[EPUB_BRIDGE] locations generated');
      callDart('locationsReady', book.locations.save());
    }).catch(function (err) {
      console.warn('[EPUB_BRIDGE] locations generation failed (non-fatal):', err);
      callDart('locationsReady');
    });
  });

  // ── Selection ─────────────────────────────────────────────────────

  rendition.on('selected', function (cfiRange, contents) {
    // The finger that opened a highlight stays down into the native long
    // press, which selects a word under the highlight's sheet: drop it.
    if (Date.now() - _highlightPressTs < 2000) {
      var held = contents.window.getSelection();
      if (held) held.removeAllRanges();
      return;
    }
    hasSelection = true;
    try {
      var selectedText = '';
      var rect = null;
      var sel = contents.window.getSelection();
      if (sel && sel.rangeCount > 0) {
        var range = sel.getRangeAt(0);
        // Not sel.toString(): that includes the furigana of any ruby the
        // selection crosses, which would end up in the highlight's excerpt.
        selectedText = textWithoutRuby(range).replace(/\s+/g, ' ').trim();
        var clientRect = range.getBoundingClientRect();
        var iframe = contents.document.defaultView.frameElement;
        var iframeRect = iframe.getBoundingClientRect();
        var ww = window.innerWidth;
        var wh = window.innerHeight;
        rect = {
          left: (iframeRect.left + clientRect.left) / ww,
          top: (iframeRect.top + clientRect.top) / wh,
          width: clientRect.width / ww,
          height: clientRect.height / wh
        };
      }
      callDart('selection', {
        cfi: cfiRange.toString(),
        text: selectedText,
        rect: rect
      });
    } catch (e) {
      callDart('selection', {
        cfi: cfiRange.toString(),
        text: '',
        rect: null
      });
    }
  });

  // A section that unloads takes its selection with it and fires no
  // selectionchange (below); Dart would keep ignoring taps and page turns.
  rendition.on('relocated', function () {
    if (!hasSelection) return;
    var kept = rendition.getContents().some(function (c) {
      var sel = c.window.getSelection();
      return sel && sel.toString().length > 0;
    });
    if (!kept) {
      hasSelection = false;
      callDart('selectionCleared');
    }
  });

  // Monitor for selection clearing
  rendition.hooks.content.register(function (contents) {
    var doc = contents.window.document;
    _registerUserFont(contents.window, doc);

    doc.addEventListener('keydown', forwardPageTurnKey);
    // epub.js follows a link itself (Rendition.handleLinks()). A tap has
    // already let go through its touch; a keyboard or a screen reader sends
    // none, and a place still held would take the next re-layout back.
    contents.on('linkClicked', function () {
      _navigations++;
      unpinScroll();
    });

    // Furigana: inject visibility style and (lazily) generate ruby for kanji.
    applyFuriganaStyleToDoc(doc);
    processSectionForFurigana(doc);
    fixBookFuriganaKana(doc);
    fitImagePage(contents);

    if (_scrollView) addScrollEndSpace(contents);

    doc.addEventListener('selectionchange', function () {
      var sel = contents.window.getSelection();
      var text = sel ? sel.toString() : '';

      if (!text && hasSelection) {
        hasSelection = false;
        callDart('selectionCleared');
      }
    });

    // ── Link click interception ───────────────────────────────────
    // When links are disabled, prevent <a> navigation so the
    // dictionary lookup (triggered by wordTapped) takes priority.
    doc.addEventListener('click', function (e) {
      if (!_disableLinks) return;
      var target = e.target;
      while (target && target.tagName !== 'A') {
        target = target.parentElement;
      }
      if (target && target.tagName === 'A') {
        e.preventDefault();
        e.stopPropagation();
        console.log('[EPUB_BRIDGE] link click prevented (disableLinks=true)');
      }
    }, true); // capture phase to intercept before epub.js

    // ── Input events (forward to Dart for tap-zone navigation) ────

    var lastTouchTs = 0;

    function forwardDown(clientX, clientY, source) {
      var coords = normalizedCoords({ clientX: clientX, clientY: clientY }, contents);
      if (!coords) return;
      console.log(
        '[EPUB_BRIDGE] touchDown(' + source + ') x=' +
          coords.x.toFixed(3) + ' y=' + coords.y.toFixed(3)
      );
      sendTouchDown(coords.x, coords.y);
    }

    function forwardUp(clientX, clientY, source) {
      // If text selection is active (native word or sentence),
      // don't trigger word lookup or page navigation.
      var sel = contents.window.getSelection();
      if (sel && sel.toString().length > 0) {
        console.log('[EPUB_BRIDGE] touchUp(' + source + ') skipped — selection active');
        return;
      }

      var coords = normalizedCoords({ clientX: clientX, clientY: clientY }, contents);
      if (!coords) return;

      // touchUp's fourth argument: this touch scrolled the strip (no lookup,
      // no tap-zone page turn).
      if (touchScrolledStrip()) {
        console.log('[EPUB_BRIDGE] touchUp(' + source + ') scrolled the strip');
        callDart('touchUp', coords.x, coords.y, false, true);
        return;
      }

      // Check if tap landed on a hyperlink
      var linkEl = getLinkAtPoint(clientX, clientY, doc);
      if (linkEl && !_disableLinks) {
        // Links are active — let epub.js handle navigation, skip dictionary
        console.log('[EPUB_BRIDGE] link tapped (active), skipping wordTapped: ' +
          (linkEl.getAttribute('href') || ''));
        return;
      }

      // Check if tap landed on text
      var textInfo = getTextAtPoint(clientX, clientY, doc);
      if (textInfo) {
        console.log(
          '[EPUB_BRIDGE] wordTapped(' + source + ') char="' +
            textInfo.tappedChar + '" offset=' + textInfo.charOffset +
            ' textLen=' + textInfo.surroundingText.length
        );
        callDart('wordTapped', {
          x: coords.x,
          y: coords.y,
          surroundingText: textInfo.surroundingText,
          charOffset: textInfo.charOffset,
          blockCharOffset: textInfo.blockCharOffset,
          tappedChar: textInfo.tappedChar
        });
      } else {
        // No text at tap point — send regular touchUp for page navigation,
        // naming the image under it: a double tap on one opens it.
        console.log(
          '[EPUB_BRIDGE] touchUp(' + source + ') x=' +
            coords.x.toFixed(3) + ' y=' + coords.y.toFixed(3)
        );
        callDart('touchUp', coords.x, coords.y, false, false,
          imageRef(contents, zoomableImageAt(doc, clientX, clientY)));
      }
    }

    doc.addEventListener('touchstart', function (e) {
      if (e.touches && e.touches.length > 0) {
        lastTouchTs = Date.now();
        var touch = e.touches[0];
        forwardDown(touch.clientX, touch.clientY, 'touch');
      }
    }, { passive: true });

    // ── Long press on an image or a highlight ───────────────────────
    // A finger held still on an image opens the zoom viewer; on one of the
    // reader's highlights, the highlight (a tap there still looks a word
    // up). The lift after it is no tap.
    var press = null;
    var pressOpened = false;

    function cancelPress() {
      if (press) clearTimeout(press.timer);
      press = null;
    }

    doc.addEventListener('touchstart', function (e) {
      cancelPress();
      pressOpened = false;
      if (!e.touches || e.touches.length !== 1) return;
      var touch = e.touches[0];
      press = {
        x: touch.clientX,
        y: touch.clientY,
        timer: setTimeout(function () {
          var x = press.x;
          var y = press.y;
          press = null;
          var sel = contents.window.getSelection();
          if ((sel && sel.toString().length > 0) || touchScrolledStrip()) {
            return;
          }
          var image = zoomableImageAt(doc, x, y);
          if (image) {
            pressOpened = true;
            sendImageLongPress(contents, image);
            return;
          }
          var highlightCfi = highlightAtPoint(contents, x, y);
          var coords = normalizedCoords({ clientX: x, clientY: y }, contents);
          if (!highlightCfi || !coords) return;
          pressOpened = true;
          _highlightPressTs = Date.now();
          console.log('[EPUB_BRIDGE] highlight long-pressed');
          callDart('highlightPressed', highlightCfi, coords.x, coords.y);
        }, IMAGE_LONG_PRESS_MS)
      };
    }, { passive: true });

    doc.addEventListener('touchmove', function (e) {
      if (!press) return;
      var touch = e.touches && e.touches.length === 1 ? e.touches[0] : null;
      if (!touch || Math.abs(touch.clientX - press.x) > 10 ||
          Math.abs(touch.clientY - press.y) > 10) {
        cancelPress();
      }
    }, { passive: true });

    doc.addEventListener('touchcancel', cancelPress, { passive: true });

    // Android's own long-press menu (save image) would cover the viewer.
    doc.addEventListener('contextmenu', function (e) {
      if (e.target && e.target.closest && e.target.closest('img, svg')) {
        e.preventDefault();
      }
    });

    doc.addEventListener('touchend', function (e) {
      cancelPress();
      if (pressOpened) {
        pressOpened = false;
        return;
      }
      if (e.changedTouches && e.changedTouches.length > 0) {
        lastTouchTs = Date.now();
        var touch = e.changedTouches[0];
        forwardUp(touch.clientX, touch.clientY, 'touch');
      }
    }, { passive: true });

    // iPad pointer/trackpad input can arrive as pointer events instead of
    // touch events. Forward those too, while skipping touch-pointer duplicates.
    doc.addEventListener('pointerdown', function (e) {
      if (e.pointerType === 'touch') return;
      forwardDown(e.clientX, e.clientY, 'pointer:' + e.pointerType);
    }, { passive: true });

    doc.addEventListener('pointerup', function (e) {
      if (e.pointerType === 'touch') return;
      forwardUp(e.clientX, e.clientY, 'pointer:' + e.pointerType);
    }, { passive: true });

    console.log('[EPUB_BRIDGE] content hook: input listeners attached');

    // Fallback for older engines without pointer events.
    if (!('PointerEvent' in contents.window)) {
      doc.addEventListener('mousedown', function (e) {
        if (Date.now() - lastTouchTs < 500) return;
        forwardDown(e.clientX, e.clientY, 'mouse');
      }, { passive: true });

      doc.addEventListener('mouseup', function (e) {
        if (Date.now() - lastTouchTs < 500) return;
        forwardUp(e.clientX, e.clientY, 'mouse');
      }, { passive: true });
    }
  });
}

// Scroll view: the strip's scroll position when the finger came down, so
// the lift can tell a drag (the strip moved) from a tap.
var _touchDownScroll = null;

// x and y are fractions of the viewport. In scroll view, also say where the
// strip stood when the finger came down: a drag only changes chapter when it
// started at an edge.
function sendTouchDown(x, y) {
  unpinScroll();
  _touchDownScroll = stripScroll();
  callDart('touchDown', x, y, _scrollView ? scrollEdges() : null);
}

function stripScroll() {
  return rendition && rendition.manager ? rendition.manager.scrollPosition() : null;
}

// True when the touch now lifting scrolled the scroll-view strip. Such a
// drag is never a tap, however short: native scrolling starts after a few
// pixels, well below Dart's swipe threshold.
function touchScrolledStrip() {
  return _scrollView && _scrolledSince(_touchDownScroll);
}

function _scrolledSince(before) {
  var now = stripScroll();
  return !!before && !!now &&
    (Math.abs(now[0] - before[0]) > 1 || Math.abs(now[1] - before[1]) > 1);
}

// ── Page margins ──────────────────────────────────────────────────────
// Touches on the margins around the epub.js container land on this page,
// never in the book's iframe, so the content hook above misses them.
// touchUp's third argument says the finger lifted above or below the text:
// Dart shows the controls for a tap there, like a tap in the center.

function forwardMarginDown(clientX, clientY) {
  sendTouchDown(clientX / window.innerWidth, clientY / window.innerHeight);
}

function forwardMarginUp(clientX, clientY) {
  var box = rendition && rendition.manager &&
    rendition.manager.container.getBoundingClientRect();
  var topOrBottom = !!box && (clientY < box.top || clientY > box.bottom);
  callDart('touchUp', clientX / window.innerWidth, clientY / window.innerHeight, topOrBottom);
}

document.addEventListener('touchstart', function (e) {
  forwardMarginDown(e.touches[0].clientX, e.touches[0].clientY);
}, { passive: true });

document.addEventListener('touchend', function (e) {
  forwardMarginUp(e.changedTouches[0].clientX, e.changedTouches[0].clientY);
}, { passive: true });

document.addEventListener('pointerdown', function (e) {
  if (e.pointerType !== 'touch') forwardMarginDown(e.clientX, e.clientY);
}, { passive: true });

document.addEventListener('pointerup', function (e) {
  if (e.pointerType !== 'touch') forwardMarginUp(e.clientX, e.clientY);
}, { passive: true });

// The start to report for the page from pageStart to pageEnd, which becomes
// the place. A re-layout shows the page that holds the place (epub.js
// Rendition.onResized() displays rendition.place), and that page usually
// starts before it: reporting the page's start moved the reader back with
// every re-layout. So while _holdPlace is set and the page holds the place,
// the place is reported again: what Dart saves, the progress it shows, and
// the page key and first character pageChars counts from.
function keepPlace(pageStart, pageEnd) {
  // A picture above all text of the page comes before pageStart.
  if (!_holdPlace || !(_isOnPage(rendition.place, pageStart, pageEnd) ||
      _picturesShown().includes(rendition.place))) {
    rendition.place = pageStart;
  }
  return rendition.place;
}

// Whether [place], a CFI, is on the page from pageStart to pageEnd, where the
// next page starts.
function _isOnPage(place, pageStart, pageEnd) {
  if (!place || place === pageStart) return !!place;
  try {
    var cfi = new ePub.CFI();
    return cfi.compare(pageStart, place) <= 0 && cfi.compare(place, pageEnd) < 0;
  } catch (e) {
    console.log('[EPUB_BRIDGE] place: compare failed:', e);
    return false;
  }
}

// The box, in the chapter's frame, of [target]: a CFI, or an href with an
// anchor. Null when it has none, as something that is hidden or a chapter's
// start.
function _placeBox(target) {
  var contents = rendition.getContents()[0];
  var doc = contents.document;
  var box = contents.charBox(target);
  var rect = box && box.rect;
  var id = !box && target.split('#')[1];
  var el = id && doc.getElementById(ePub.utils.decodeHref(id));
  if (el) {
    // A range's box, as Contents.locationOf() takes for WebKit.
    var range = doc.createRange();
    range.selectNode(el);
    rect = range.getBoundingClientRect();
  }
  // An empty anchor has a box without a size, but at its place.
  return rect && (rect.width || rect.height || rect.left || rect.top) ? rect : null;
}

// Whether [target], a place in the chapter on screen, is on the page.
function _isShown(target) {
  var rect = _placeBox(target);
  return !!rect && _overlapsPage(rendition.getContents()[0], rect);
}

// The CFIs of the pictures on the page.
function _picturesShown() {
  var contents = rendition.getContents()[0];
  return Array.from(contents.document.querySelectorAll('img, svg')).filter(function (picture) {
    return _overlapsPage(contents, picture.getBoundingClientRect());
  }).map(function (picture) {
    return contents.cfiFromNode(picture);
  });
}

// Whether [rect], a box in the chapter's frame, reaches into the page, which can
// be a pixel off. The box of an empty anchor has no width or height.
function _overlapsPage(contents, rect) {
  var frame = contents.window.frameElement.getBoundingClientRect();
  var page = rendition.manager.container.getBoundingClientRect();
  return frame.left + rect.right > page.left + 1 && frame.left + rect.left < page.right - 1 &&
    frame.top + rect.bottom > page.top + 1 && frame.top + rect.top < page.bottom - 1;
}

// ── Navigation (section-aware — bypasses epub.js broken scroll-delta logic) ──

// Where the reader is. epub.js reports no location for an empty section,
// which in scroll view is a strip with nothing to scroll, so fall back to
// the section on screen: next() and previous() can still leave it.
function currentStart() {
  if (!rendition) return null;
  if (rendition.location && rendition.location.start) return rendition.location.start;
  var view = rendition.manager && rendition.manager.views.last();
  return view ? { index: view.section.index, cfi: '', displayed: null } : null;
}

function next() {
  var view = _catchUp();
  _navigations++;
  unpinScroll();
  var start = currentStart();
  if (!start) {
    console.log('[EPUB_BRIDGE] next() called but nothing is displayed yet');
    return;
  }
  var currentPage = start.displayed ? start.displayed.page : 1;
  var totalPages = start.displayed ? start.displayed.total : 1;
  // Two pages on screen: more follow only while the pair's second page is
  // not the section's last.
  var end = rendition.location && rendition.location.end;
  if (isTwoUp() && end && end.index === start.index && end.displayed) {
    currentPage = end.displayed.page;
  }
  var mgrAxis = rendition.manager ? rendition.manager.settings.axis : '?';
  var mgrDir = rendition.manager ? rendition.manager.settings.direction : '?';
  console.log('[EPUB_BRIDGE] next() page=' + currentPage + '/' + totalPages +
    ' sectionIndex=' + start.index + ' cfi=' + start.cfi +
    ' axis=' + mgrAxis + ' dir=' + mgrDir);

  // Where the strip stands, not the page reported last: the text can have
  // moved since, or a turn can be on its way to being reported. While another
  // chapter is on its way there is no strip to go by.
  var edges = _scrollView || view ? scrollEdges() : null;
  var isMore = edges ? !edges.atEnd : currentPage < totalPages;
  if (isMore && _scrollView) {
    console.log('[EPUB_BRIDGE] next() scroll view: one screen forward');
    scrollStrip(screenLength());
  } else if (isMore) {
    // More pages within this section — epub.js scroll-within-section works fine
    console.log('[EPUB_BRIDGE] next() scrolling within section');
    _turnPage('next');
  } else {
    // At last page of section — directly navigate to next spine item
    // This bypasses the broken DefaultViewManager.next() delta comparison
    var spineItem = book.spine.get(start.index);
    if (spineItem) {
      var nextItem = spineItem.next();
      if (nextItem) {
        console.log('[EPUB_BRIDGE] next() jumping to section index=' +
          nextItem.index + ' href=' + nextItem.href);
        _pendingNavChars = true;
        rendition.display(nextItem.href);
      } else {
        console.log('[EPUB_BRIDGE] next() already at last section');
      }
    } else {
      console.log('[EPUB_BRIDGE] next() could not get spine item at index=' + start.index);
    }
  }
}

function previous() {
  var view = _catchUp();
  var turn = ++_navigations;
  unpinScroll();
  var start = currentStart();
  if (!start) {
    console.log('[EPUB_BRIDGE] previous() called but nothing is displayed yet');
    return;
  }
  var currentPage = start.displayed ? start.displayed.page : 1;
  var totalPages = start.displayed ? start.displayed.total : 1;
  var mgrAxis = rendition.manager ? rendition.manager.settings.axis : '?';
  var mgrDir = rendition.manager ? rendition.manager.settings.direction : '?';
  console.log('[EPUB_BRIDGE] previous() page=' + currentPage + '/' + totalPages +
    ' sectionIndex=' + start.index + ' cfi=' + start.cfi +
    ' axis=' + mgrAxis + ' dir=' + mgrDir);

  var edges = _scrollView || view ? scrollEdges() : null; // as in next()
  var isMore = edges ? !edges.atStart : currentPage > 1;
  if (isMore && _scrollView) {
    console.log('[EPUB_BRIDGE] previous() scroll view: one screen back');
    scrollStrip(-screenLength());
  } else if (isMore) {
    // More pages before this one in the section — scroll backwards within section
    console.log('[EPUB_BRIDGE] previous() scrolling within section');
    _turnPage('prev');
  } else {
    // At first page of section — navigate to LAST page of previous spine item
    var spineItem = book.spine.get(start.index);
    if (spineItem) {
      var prevItem = spineItem.prev();
      if (prevItem) {
        console.log('[EPUB_BRIDGE] previous() jumping to end of section index=' +
          prevItem.index + ' href=' + prevItem.href);
        // Display the previous section, then scroll the manager's container
        // to the last page. epub.js paginates using CSS columns; the axis
        // determines whether pagination is horizontal or vertical.
        // For vertical Japanese text (writing-mode: vertical-rl), the axis
        // is "vertical" and pages scroll top-to-bottom.
        _pendingNavChars = true;
        // The snap is this turn's: once another navigation has started, the
        // view on screen is that one's, or soon will be.
        var current = function () { return turn === _navigations; };
        rendition.display(prevItem.href).then(function () {
          if (!current()) return;
          // Scroll view: display() shows the new view in the same promise
          // chain, so it is moved to its end before anything is painted.
          if (_scrollView) {
            pinScrollEnd();
            return;
          }
          // Wait for a rAF + microtask so the browser has a chance to
          // finish layout (especially for sections containing images
          // whose height isn't known until the image loads).
          requestAnimationFrame(function () {
            setTimeout(function () {
              snapToLastPage('previous', current);
            }, 0);
          });
        });
      } else {
        console.log('[EPUB_BRIDGE] previous() already at first section');
      }
    } else {
      console.log('[EPUB_BRIDGE] previous() could not get spine item at index=' + start.index);
    }
  }
}

// Turns a page inside the chapter ('next' or 'prev'), when epub.js's queue
// comes to it. By then a jump before it can have pinned its target, and more
// text can have come.
function _turnPage(turn) {
  _pendingNavChars = true;
  rendition.q.enqueue(function () {
    var manager = rendition.manager;
    var view = manager.views.last();
    manager.unpinScroll();
    if (_textMoved && view && view.contents) view.expand();
    return manager[turn]();
  }).then(function () { rendition.reportLocation(); });
}

function toCfi(cfi) {
  _displayCfi(cfi);
}

// toCfi, as a promise for the page being on screen. A target the book does
// not have is no jump, and changes nothing: a table-of-contents entry with no
// link ('').
function _displayCfi(cfi) {
  var section = null;
  try {
    section = book.spine.get(cfi); // as rendition.display() looks it up
  } catch (e) {
    // A CFI that does not parse.
  }
  if (rendition && !section) {
    console.log('[EPUB_BRIDGE] toCfi: no such place in the book');
    return Promise.resolve();
  }
  _navigations++;
  unpinScroll();
  if (!rendition) return Promise.resolve();
  _jumpedTo = cfi;
  _pendingNavChars = true;
  return rendition.display(cfi).then(function () {
    requestAnimationFrame(function () {
      setTimeout(function () {
        snapToNearestPage();
      }, 0);
    });
  }).catch(function (err) {
    console.error('[EPUB_BRIDGE] toCfi display failed: ' + err);
  });
}

// Returns nothing: a returned promise logs an error on iOS (flutter_inappwebview).
function toProgress(progress) {
  if (_isCounted()) {
    _displayCfi(book.locations.cfiFromPercentage(progress));
  } else {
    _toUncountedProgress(progress);
  }
}

// ── Progress while the book is not counted ────────────────────────────

// epub.js counts the whole book (locations.generate()) before it can say how
// far along a place is, or find one by that: minutes for a thousand chapters.
// Until then, and in a book with too little text to count, a chapter is as
// long as its file, and the last page is all of the book.

// total is 0 while epub.js counts and with one location, and -1 with none, as
// in a book of pictures.
function _isCounted() {
  return book.locations.total > 0;
}

// As in the count, only the linear chapters that have a file. In order, each
// with where it starts and ends as a share of the book.
function _chapterShares() {
  var items = book.spine.spineItems.filter(function (item) {
    return item.linear && item.href;
  });
  var sizes = items.map(function (item) {
    var file = book.archive.zip.file(ePub.utils.decodeHref(item.url.slice(1)));
    return (file && file._data.uncompressedSize) || 1;
  });
  var total = sizes.reduce(function (sum, size) { return sum + size; }, 0);
  var at = 0;
  return items.map(function (item, i) {
    var start = at / total;
    at += sizes[i];
    return { item: item, start: start, end: at / total };
  });
}

// How far along the book the place on screen is ({ index, cfi }): by the text
// before it in its chapter, or in a chapter of pictures by [pagesBefore]
// (0..1).
function _uncountedProgress(place, pagesBefore) {
  var before = _textBefore(place.cfi);
  if (before === null) before = pagesBefore;
  var progress = 0;
  _chapterShares().forEach(function (chapter, i, chapters) {
    if (chapter.item.index < place.index) progress = chapter.end;
    if (chapter.item.index !== place.index) return;
    // Not epub.js's location.atEnd, which can come a page or a screen early.
    var isLastPage = i === chapters.length - 1 && scrollEdges().atEnd;
    progress = isLastPage ? 1 : chapter.start + before * (chapter.end - chapter.start);
  });
  return progress;
}

// How much of the text of the chapter on screen is before [cfi] (0..1), or
// null when it has none.
function _textBefore(cfi) {
  try {
    var doc = rendition.getContents()[0].document;
    var range = doc.createRange();
    range.selectNodeContents(doc.body);
    var length = range.toString().length;
    var at = new ePub.CFI(cfi).toRange(doc);
    range.setEnd(at.startContainer, at.startOffset);
    return length ? range.toString().length / length : null;
  } catch (e) {
    // In the 'relocated' listener: the page is reported all the same.
    console.log('[EPUB_BRIDGE] textBefore failed:', e);
    return null;
  }
}

async function _toUncountedProgress(progress) {
  var turn = ++_navigations;
  unpinScroll();
  var chapter = _chapterAt(progress);
  if (!chapter) return;
  var place = await _placeIn(chapter, progress).catch(function () {
    return chapter.item.href;
  });
  // Not when the reader has moved on since.
  if (turn === _navigations) _displayCfi(place);
}

// The chapter (of _chapterShares()) that is [progress] (0..1) of the way
// through the book. Undefined when it has none.
function _chapterAt(progress) {
  var chapters = _chapterShares();
  return chapters.find(function (c) { return progress < c.end; }) ||
    chapters[chapters.length - 1];
}

// The place in that [chapter]: a CFI, or its href when it has no text. Fails
// when it can't be read, for which 4 s are enough: a reader waits.
async function _placeIn(chapter, progress) {
  var doc = await _sectionDocument(chapter.item, 4000);
  return _placeInText(doc, chapter.item,
    (progress - chapter.start) / (chapter.end - chapter.start)) || chapter.item.href;
}

// The CFI of the character [share] (0..1) of the way through the text of
// [doc], a chapter of [section], or null when it has none.
function _placeInText(doc, section, share) {
  var nodes = _textNodes(doc);
  var left = share * nodes.reduce(function (sum, node) { return sum + node.length; }, 0);
  for (var i = 0; i < nodes.length; i++) {
    if (left >= nodes[i].length && i < nodes.length - 1) {
      left -= nodes[i].length;
      continue;
    }
    // A character that shows: white space can have no box on the page.
    var text = nodes[i].nodeValue;
    var at = Math.min(Math.floor(left), text.replace(/\s+$/, '').length - 1);
    at += text.slice(at).search(/\S/);
    var range = doc.createRange();
    range.setStart(nodes[i], at);
    range.collapse(true);
    return section.cfiFromRange(range);
  }
  return null;
}

// ── TOC parsing ───────────────────────────────────────────────────────

function parseToc(toc) {
  // epub.js may pass a Navigation object with .toc property, or a plain array
  console.log('[EPUB_BRIDGE] parseToc raw type=' + typeof toc +
    ' isArray=' + Array.isArray(toc) +
    ' has .toc=' + !!(toc && toc.toc) +
    ' length=' + (toc ? (toc.length || (toc.toc && toc.toc.length) || 0) : 0));
  var items = Array.isArray(toc) ? toc : (toc && toc.toc ? toc.toc : []);
  function walk(list) {
    var result = [];
    for (var i = 0; i < list.length; i++) {
      var item = list[i];
      if (!item) continue;
      result.push({
        title: (item.label || item.title || '').trim(),
        href: item.href || '',
        id: item.id || '',
        subitems: item.subitems ? walk(item.subitems) : []
      });
    }
    return result;
  }
  return walk(items);
}

function getChapters() {
  return chapters;
}

// The table of contents placed against the position `cfi`, for Dart's
// pickChapterTitle(): { spine: the position's spine index, toc: one
// [title, spine index (-1: none), anchorAfter] per entry, depth first }.
// Hrefs resolve as the chapter list's navigation does (spine.get()).
// anchorAfter is only checked in the position's own spine item, which is
// on screen: whether the entry's #anchor starts after the position, null
// when that cannot be told.
function tocPlacement(cfi) {
  var target = new ePub.CFI(cfi);
  var doc = null;
  var at = null;
  rendition.getContents().forEach(function (contents) {
    if (contents.sectionIndex !== target.spinePos) return;
    doc = contents.document;
    try {
      at = target.toRange(doc);
    } catch (e) {
      console.log('[EPUB_BRIDGE] tocPlacement: CFI not found:', e);
    }
  });
  var toc = [];
  (function walk(items) {
    items.forEach(function (item) {
      var section = book.spine.get(item.href);
      var index = section ? section.index : -1;
      var after = index === target.spinePos
        ? anchorIsAfter(item.href, doc, at)
        : false;
      toc.push([item.title, index, after]);
      walk(item.subitems);
    });
  })(chapters);
  return JSON.stringify({ spine: target.spinePos, toc: toc });
}

function anchorIsAfter(href, doc, at) {
  var hash = href.indexOf('#');
  if (hash === -1) return false; // the file's own start
  try {
    var el = doc.getElementById(ePub.utils.decodeHref(href.slice(hash + 1)));
    if (!el) return null;
    var anchor = doc.createRange();
    anchor.setStartBefore(el);
    return anchor.compareBoundaryPoints(Range.START_TO_START, at) > 0;
  } catch (e) {
    return null; // section not on screen, CFI not found
  }
}

// ── Display settings ──────────────────────────────────────────────────

function setFontSize(size) {
  if (!rendition) return;
  rendition.themes.fontSize(size + 'px');

  // Force epub.js to re-layout so annotation highlights (word highlight,
  // persistent highlights) update their visual position after the text
  // reflows. Same pattern as setMargins() — without this, SVG overlays stay
  // at stale coordinates.
  if (rendition.manager) relayoutInPlace();
}

// Lays the book out again at the place on screen: resize() clears the views
// and re-displays the current location (Rendition.onResized()).
function relayoutInPlace() {
  // resize() does nothing while the stage keeps its cached size.
  rendition.manager._stageSize = undefined;
  _pendingNavChars = false; // the same place laid out again, not a turn
  rendition.resize();
}

function updateTheme(foregroundColor, customCss) {
  if (!rendition) return;
  var rules = {};
  if (customCss) {
    try {
      var parsed = typeof customCss === 'string' ? JSON.parse(customCss) : customCss;
      for (var selector in parsed) {
        if (parsed.hasOwnProperty(selector)) {
          rules[selector] = parsed[selector];
        }
      }
    } catch (e) {
      console.error('updateTheme parse error:', e);
    }
  }
  if (foregroundColor) {
    if (!rules['body']) rules['body'] = {};
    rules['body']['color'] = foregroundColor + ' !important';
  }
  console.log('[EPUB_BRIDGE] updateTheme rules: ' + JSON.stringify(rules));
  // epub.js appends theme rules to the chapter's existing theme stylesheet,
  // so a rule the new theme drops (the font override, when going back to the
  // book's own font) would stay in force. Start loaded chapters from an empty
  // one; register() then injects the full new theme into a fresh sheet.
  rendition.getContents().forEach(function (contents) {
    var sheet = contents.document &&
        contents.document.getElementById('epubjs-inserted-css-default');
    if (sheet) sheet.remove();
  });
  rendition.themes.register('default', rules);
  rendition.themes.select('default');
}

// ── Background color ─────────────────────────────────────────────────

function setBodyBackground(color) {
  document.body.style.background = color;
  var viewer = document.getElementById('viewer');
  if (viewer) viewer.style.background = color;
  console.log('[EPUB_BRIDGE] setBodyBackground: ' + color);
}

// ── Disable links ────────────────────────────────────────────────────

function setDisableLinks(val) {
  _disableLinks = !!val;
  console.log('[EPUB_BRIDGE] setDisableLinks: ' + _disableLinks);
}

// ── Furigana ─────────────────────────────────────────────────────────

var _kanjiRegex = /[一-鿿㐀-䶿々〆ヵヶ]/;
// Module-level cache of generated annotations by text content. MeCab is
// deterministic, so re-rendered sections (resize, font change) reuse results.
var _furiganaCache = new Map();
var FURI_CACHE_MAX = 4000;

function _renderedIframeDocs() {
  var docs = [];
  if (!rendition || !rendition.manager || !rendition.manager.views) return docs;
  var views = rendition.manager.views._views || [];
  for (var i = 0; i < views.length; i++) {
    var v = views[i];
    var doc = (v && v.document) ||
      (v && v.iframe && v.iframe.contentDocument) ||
      null;
    if (doc) docs.push(doc);
  }
  return docs;
}

// What each furigana mode does. 'hide' and 'book' never generate; they only
// differ in which ruby the injected CSS hides. In 'book' the class selector
// matters after an all -> book switch mid-session: generated ruby already
// sits in the DOM and is never torn down, so CSS is what separates it from
// the publisher's own ruby. In the filtered modes ('aboveLevel' by JLPT
// level, 'wanikani' by the reader's known kanji) the Dart-side filter also
// wins over the publisher: _classifyAuthoredRuby tags authored ruby whose
// base is entirely below the threshold, and the mode's CSS hides only those
// tags — so switching back to 'book' restores the authored ruby untouched.
// Unknown mode strings fall back to 'book', matching furiganaModeFromString
// on the Dart side.
// Filtered modes hide the authored ruby _classifyAuthoredRuby tagged.
var FILTERED_RUBY_CSS =
  'ruby.mekuru-below-level > rt, ruby.mekuru-below-level > rp ' +
  '{ display: none !important; }';
var FURIGANA_MODES = {
  hide: {
    generate: false,
    css: 'ruby > rt, ruby > rp { display: none !important; }'
  },
  book: {
    generate: false,
    css: 'ruby.mekuru-furigana > rt, ruby.mekuru-furigana > rp ' +
         '{ display: none !important; }'
  },
  all: { generate: true, css: '' },
  // The two filtered modes share mechanics; only the Dart predicate differs.
  aboveLevel: { generate: true, filtered: true, css: FILTERED_RUBY_CSS },
  wanikani: { generate: true, filtered: true, css: FILTERED_RUBY_CSS }
};

function _furiganaBehavior() {
  return FURIGANA_MODES[_furiganaMode] || FURIGANA_MODES.book;
}

function _isFilteredMode(mode) {
  return !!(FURIGANA_MODES[mode] && FURIGANA_MODES[mode].filtered);
}

function applyFuriganaStyleToDoc(doc) {
  if (!doc || !doc.head) return;
  var styleEl = doc.getElementById('__mekuruFuriganaStyle');
  if (!styleEl) {
    styleEl = doc.createElement('style');
    styleEl.id = '__mekuruFuriganaStyle';
    doc.head.appendChild(styleEl);
  }
  styleEl.textContent = _furiganaBehavior().css;
}

// Unwraps every generated <ruby class="mekuru-furigana"> back to its base
// text node (generated ruby is always [text, <rt>], built in
// _applyFuriganaAnnotation). normalize() merges the fragments back into
// whole text nodes so a re-walk sees the original run and cache keys line
// up again.
function _removeGeneratedFurigana(doc) {
  if (!doc || !doc.body) return;
  var rubies = doc.body.querySelectorAll('ruby.mekuru-furigana');
  if (!rubies.length) return;
  for (var i = 0; i < rubies.length; i++) {
    var ruby = rubies[i];
    ruby.parentNode.replaceChild(ruby.firstChild, ruby);
  }
  doc.body.normalize();
}

function setFuriganaMode(mode) {
  var next = (typeof mode === 'string') ? mode : 'book';
  var prev = _furiganaMode;
  _furiganaMode = next;
  console.log('[EPUB_BRIDGE] setFuriganaMode: ' + _furiganaMode);
  // Filtered-mode annotations are decided per-word on the Dart side, so
  // entering, leaving, or re-selecting one (a threshold or known-kanji
  // change re-pushes the same mode) invalidates both the cache and
  // already-injected ruby. The re-walk also re-runs _classifyAuthoredRuby
  // against the new threshold.
  var rebuild = _isFilteredMode(next) || _isFilteredMode(prev);
  if (rebuild) _furiganaCache.clear();
  // A mode that generates nothing must leave nothing generated behind.
  // Generated <ruby> wrappers shift the child indices a CFI is built from,
  // and a section reloaded in such a mode (any re-layout reloads it) comes
  // back without them: a location CFI taken while they were still in the
  // DOM then resolves nowhere ("No startContainer found") and the reader
  // falls back to the start of the section.
  var strip = rebuild || !_furiganaBehavior().generate;
  var docs = _renderedIframeDocs();
  for (var i = 0; i < docs.length; i++) {
    if (strip) {
      _removeGeneratedFurigana(docs[i]);
      _furiganaProcessedDocs.delete(docs[i]);
    }
    applyFuriganaStyleToDoc(docs[i]);
    processSectionForFurigana(docs[i]);
    fixBookFuriganaKana(docs[i]);
  }
}

function setSmallKanaFurigana(on) {
  _smallKanaFurigana = on === true;
  var docs = _renderedIframeDocs();
  for (var i = 0; i < docs.length; i++) {
    if (_smallKanaFurigana) {
      fixBookFuriganaKana(docs[i]);
      continue;
    }
    var fixed = docs[i].querySelectorAll('rt[data-mekuru-rt]');
    for (var j = 0; j < fixed.length; j++) {
      fixed[j].firstChild.nodeValue = fixed[j].getAttribute('data-mekuru-rt');
      fixed[j].removeAttribute('data-mekuru-rt');
    }
  }
}

// Furigana with a full-size kana that MeCab's reading may have small:
// っ ゃ ゅ ょ, either script (the kana smallKanaRubyFix shrinks). A block
// with such furigana is sent whole.
var _largeKanaRegex = /[つやゆよツヤユヨ]/;
// Dart's answers by block (its text and furigana): a section laid out
// again (resize, font) asks MeCab nothing.
var _smallKanaCache = new Map();
var SMALL_KANA_CACHE_MAX = 2000;
// Blocks per call, so MeCab's work comes in pieces and frames draw between.
var SMALL_KANA_BATCH = 20;

// Shows the book's own furigana with its small kana (合宿 written がつしゆく
// shows がっしゅく), where MeCab's reading of the word agrees. Dart decides
// (smallKanaRubyFixBlocks) from each block's text without its furigana and
// where each ruby's base sits in it. The book's furigana is kept in
// data-mekuru-rt for setSmallKanaFurigana(false), which also marks it done.
// Only rt text changes, kana for kana: text lookups, page counts and CFIs
// never read it. A null answer (MeCab not up) leaves the furigana for the
// next pass (a toggle, a mode change, the section laid out again) to ask.
function fixBookFuriganaKana(doc) {
  if (!_smallKanaFurigana || _furiganaMode === 'hide' || !doc || !doc.body) return;

  // The rt of each ruby, and the blocks with one to fix. Every rt of such a
  // block goes: ruby kanji by kanji is read as one word, and
  // 結[けつ]婚[こん] is fixed only with こん beside けつ.
  var rtOf = new Map();
  var toFix = new Set();
  var rts = doc.body.querySelectorAll('ruby:not(.mekuru-furigana) > rt');
  for (var i = 0; i < rts.length; i++) {
    var rt = rts[i];
    if (rt.hasAttribute('data-mekuru-rt') || rt.childNodes.length !== 1 ||
        rt.firstChild.nodeType !== Node.TEXT_NODE) continue;
    rtOf.set(rt.parentElement, rt);
    if (_largeKanaRegex.test(rt.firstChild.nodeValue)) {
      toFix.add(nearestBlock(rt.parentElement));
    }
  }

  // Each block's text as lookups read it, with where each ruby's base sits.
  var asks = [];
  toFix.forEach(function (block) {
    var runs = [];
    var runRts = [];
    var text = getBlockTextWithoutRt(block, function (node, at) {
      var ruby = node.parentElement && node.parentElement.closest('ruby');
      var rt = ruby && rtOf.get(ruby);
      if (rt && runRts[runRts.length - 1] === rt) {
        runs[runs.length - 1].end = at + node.nodeValue.length;
      } else if (rt) {
        runs.push({ start: at, end: at + node.nodeValue.length,
                    rt: rt.firstChild.nodeValue });
        runRts.push(rt);
      }
    });
    if (!runs.length) return;
    var block = { text: text, runs: runs };
    var key = JSON.stringify(block);
    var cached = _smallKanaCache.get(key);
    if (cached) _applySmallKana(runRts, cached);
    else asks.push({ block: block, rts: runRts, key: key });
  });

  for (var start = 0; start < asks.length; start += SMALL_KANA_BATCH) {
    _askSmallKana(asks.slice(start, start + SMALL_KANA_BATCH));
  }
}

function _askSmallKana(asks) {
  callDartAsync('smallKanaRuby', asks.map(function (a) { return a.block; }))
    .then(function (fixes) {
      if (!Array.isArray(fixes)) {
        console.warn('[EPUB_BRIDGE] small kana: tokenizer unavailable; left for retry');
        return;
      }
      for (var i = 0; i < asks.length && i < fixes.length; i++) {
        _cachePut(_smallKanaCache, SMALL_KANA_CACHE_MAX, asks[i].key, fixes[i]);
        _applySmallKana(asks[i].rts, fixes[i]);
      }
    }, function (e) {
      console.error('[EPUB_BRIDGE] smallKanaRuby failed:', e);
    });
}

// Puts Dart's [fixes] (null: unchanged) into [rts], keeping the book's text.
function _applySmallKana(rts, fixes) {
  // Turned off while Dart was reading: the book's furigana stays.
  if (!_smallKanaFurigana) return;
  var changed = 0;
  for (var i = 0; i < rts.length; i++) {
    if (fixes[i] == null || rts[i].hasAttribute('data-mekuru-rt')) continue;
    rts[i].setAttribute('data-mekuru-rt', rts[i].firstChild.nodeValue);
    rts[i].firstChild.nodeValue = fixes[i];
    changed++;
  }
  if (changed) console.log('[EPUB_BRIDGE] small kana: ' + changed + ' rt changed');
}

// Tags publisher-authored ruby whose base text is entirely below the
// current filtered mode's threshold (JLPT level or known kanji) so the
// mode's CSS hides its rt. Tag-only — the ruby is never unwrapped, so
// leaving the mode restores it via the CSS swap. The verdict comes from
// Dart's authoredRubyStripFor (a pure character check, so no MeCab
// dependency) in one batched round-trip per section; if the call fails
// nothing is tagged and the authored ruby stays visible — the safe default.
function _classifyAuthoredRuby(doc) {
  var rubies = doc.body.querySelectorAll('ruby:not(.mekuru-furigana)');
  if (!rubies.length) return;
  var bases = [];
  for (var i = 0; i < rubies.length; i++) {
    // Base text = everything but rt/rp, same idiom as reportPageChars.
    var clone = rubies[i].cloneNode(true);
    var drops = clone.querySelectorAll('rt, rp');
    for (var j = 0; j < drops.length; j++) drops[j].remove();
    bases.push(clone.textContent);
  }
  callDartAsync('needsFurigana', bases).then(function (flags) {
    if (!Array.isArray(flags)) return;
    var below = 0;
    for (var i = 0; i < rubies.length && i < flags.length; i++) {
      var belowLevel = flags[i] === false;
      if (belowLevel) below++;
      rubies[i].classList.toggle('mekuru-below-level', belowLevel);
    }
    // Contract with integration_test/shared/word_tap_scenario.dart, which
    // asserts this exact phrasing (with the mode name in front).
    console.log('[EPUB_BRIDGE] ' + _furiganaMode + ' authored ruby: ' +
                below + ' of ' + rubies.length + ' below level');
  }, function (e) {
    console.error('[EPUB_BRIDGE] needsFurigana failed:', e);
  });
}

function processSectionForFurigana(doc) {
  if (!doc || !doc.body) return;
  if (!_furiganaBehavior().generate) return;
  if (_furiganaProcessedDocs.has(doc)) return;
  _furiganaProcessedDocs.add(doc);

  if (_isFilteredMode(_furiganaMode)) _classifyAuthoredRuby(doc);

  // SHOW_ELEMENT lets us FILTER_REJECT entire ruby/script/style subtrees
  // up-front; without it the walker would visit each text node and we'd
  // have to walk its ancestor chain.
  var walker = doc.createTreeWalker(
    doc.body,
    NodeFilter.SHOW_ELEMENT | NodeFilter.SHOW_TEXT,
    {
      acceptNode: function (node) {
        if (node.nodeType === 1) {
          var tag = node.nodeName && node.nodeName.toLowerCase();
          if (tag === 'ruby' || tag === 'rt' || tag === 'rp' ||
              tag === 'script' || tag === 'style') {
            return NodeFilter.FILTER_REJECT;
          }
          return NodeFilter.FILTER_SKIP;
        }
        if (!node.nodeValue || !_kanjiRegex.test(node.nodeValue)) {
          return NodeFilter.FILTER_REJECT;
        }
        return NodeFilter.FILTER_ACCEPT;
      }
    }
  );

  var cachedHits = []; // [node, annotation]
  var uncachedNodes = [];
  var uncachedInputs = [];
  var n;
  while ((n = walker.nextNode())) {
    var val = n.nodeValue;
    var cached = _furiganaCache.get(val);
    if (cached !== undefined) {
      // Failed lookups are cached too; skip them instead of re-requesting
      // the same un-annotatable text over the bridge on every re-render.
      if (!cached.failed) {
        cachedHits.push([n, cached]);
      }
    } else {
      uncachedNodes.push(n);
      uncachedInputs.push(val);
    }
  }

  for (var i = 0; i < cachedHits.length; i++) {
    _applyFuriganaAnnotation(doc, cachedHits[i][0], cachedHits[i][1]);
  }

  if (uncachedNodes.length === 0) {
    if (cachedHits.length > 0) callDart('furiganaApplied');
    return;
  }

  var BATCH = 50;
  var batchPromises = [];
  var tokenizerUnavailable = false;
  for (var start = 0; start < uncachedNodes.length; start += BATCH) {
    var sliceNodes = uncachedNodes.slice(start, start + BATCH);
    var sliceInputs = uncachedInputs.slice(start, start + BATCH);
    batchPromises.push(
      callDartAsync('generateFurigana', sliceInputs)
        .then((function (nodesRef, inputsRef) {
          return function (annotations) {
            if (!Array.isArray(annotations)) {
              // null = tokenizer unavailable (MeCab could not come up).
              // Cache nothing so these texts are re-requested later.
              tokenizerUnavailable = true;
              return;
            }
            for (var j = 0; j < nodesRef.length && j < annotations.length; j++) {
              var ann = annotations[j];
              _cacheFurigana(inputsRef[j], ann);
              _applyFuriganaAnnotation(doc, nodesRef[j], ann);
            }
          };
        })(sliceNodes, sliceInputs), function (e) {
          // Rejection of the bridge call itself; the batch produced nothing,
          // so treat it like an unavailable tokenizer and retry later.
          tokenizerUnavailable = true;
          console.error('[EPUB_BRIDGE] generateFurigana failed:', e);
        })
        .catch(function (e) {
          // Error while applying delivered annotations; they are cached, so
          // there is nothing to retry — log only.
          console.error('[EPUB_BRIDGE] furigana apply failed:', e);
        })
    );
  }
  // Ruby fills in progressively as batches resolve. When any batch came back
  // without a tokenizer, un-mark the doc once after all batches settle — not
  // per batch, which would let a concurrent trigger (mode toggle, re-render)
  // re-walk the section mid-flight — so a later pass retries instead of the
  // section staying furigana-less for the whole webview session.
  _furiganaComing.add(doc);
  Promise.all(batchPromises).then(function () {
    _furiganaComing.delete(doc);
    _followTextSoon(); // The last batch can have moved nothing.
    // Dart checks the bookmark icon again (see normalizeCfis()).
    callDart('furiganaApplied');
    if (tokenizerUnavailable) {
      _furiganaProcessedDocs.delete(doc);
      console.warn('[EPUB_BRIDGE] furigana tokenizer unavailable; section left for retry');
    }
  });
}

function _cacheFurigana(text, ann) {
  // Cache failures as a sentinel so the text isn't re-requested forever.
  _cachePut(_furiganaCache, FURI_CACHE_MAX, text, ann || { failed: true });
}

// Puts [key] in [cache], first dropping the oldest entry when it holds
// [max]: a Map keeps insertion order, so keys().next() is the oldest.
function _cachePut(cache, max, key, value) {
  if (cache.size >= max) cache.delete(cache.keys().next().value);
  cache.set(key, value);
}

function _applyFuriganaAnnotation(doc, node, ann) {
  if (!node.parentNode || !ann || ann.failed || !Array.isArray(ann.segments)) {
    return;
  }
  var hasRuby = false;
  for (var i = 0; i < ann.segments.length; i++) {
    if (ann.segments[i] && ann.segments[i].f) { hasRuby = true; break; }
  }
  if (!hasRuby) return;

  var fragment = doc.createDocumentFragment();
  for (var k = 0; k < ann.segments.length; k++) {
    var seg = ann.segments[k];
    if (!seg || typeof seg.t !== 'string') continue;
    if (seg.f) {
      // Put the base text directly inside <ruby>; the existing tap-redirect
      // code (getTextAtPoint) expects a text-node child, not <rb>.
      var ruby = doc.createElement('ruby');
      // Tag generated ruby so 'book' mode CSS can hide it without touching
      // the publisher's own ruby.
      ruby.setAttribute('class', 'mekuru-furigana');
      ruby.appendChild(doc.createTextNode(seg.t));
      var rt = doc.createElement('rt');
      rt.textContent = seg.f;
      ruby.appendChild(rt);
      fragment.appendChild(ruby);
    } else {
      fragment.appendChild(doc.createTextNode(seg.t));
    }
  }
  node.parentNode.replaceChild(fragment, node);
}

// ── Image pages ──────────────────────────────────────────────────────

// A section holding nothing but one image (a cover, an illustration, a
// two-page spread stored as one wide picture) fills the page inside the
// margins: centred, aspect ratio kept. An image under a third of the page
// both ways (an ornament) keeps its size and is only centred. Fixed-layout
// books are fitted by epub.js (Contents.fit()).
function fitImagePage(contents) {
  if (rendition._layout.name === 'pre-paginated') return;
  var doc = contents.document;
  var body = doc.body;
  if (!body) return;
  // Images first: a text chapter rarely has exactly one, so its text is
  // never copied out.
  var images = body.querySelectorAll('img, svg image');
  if (images.length !== 1 || /\S/.test(body.textContent)) return;
  var image = images[0];
  var target = image.localName === 'img' ? image : image.closest('svg');
  // A linked image keeps its size: filled, every tap on the page would
  // follow the link instead of turning the page.
  if (target.closest('a[href], a[*|href]')) return;

  var natural;
  if (target === image) {
    if (!image.complete) {
      image.addEventListener('load', function () { fitImagePage(contents); }, { once: true });
      return;
    }
    if (!image.naturalWidth) return; // broken
    natural = { w: image.naturalWidth, h: image.naturalHeight };
  } else {
    target.setAttribute('preserveAspectRatio', 'xMidYMid meet');
    if (!target.getAttribute('viewBox')) {
      var imageW = _svgLength(image.getAttribute('width'));
      var imageH = _svgLength(image.getAttribute('height'));
      if (imageW && imageH) target.setAttribute('viewBox', '0 0 ' + imageW + ' ' + imageH);
    }
    var box = target.viewBox && target.viewBox.baseVal;
    if (box && box.width) natural = { w: box.width, h: box.height };
  }

  var W = rendition._layout.width;
  var H = rendition._layout.height;
  // Two pages side by side: a picture of one page (taller than it is wide)
  // fills the pair's first page; a wider one, a spread, goes across both.
  var onePage = window._twoPage && rendition._layout.divisor > 1 &&
    (!natural || natural.h >= natural.w);
  var inset = 0;
  if (onePage) {
    W = rendition._layout.columnWidth;
    inset = rendition._layout.gap / 2;
  }
  // The box is always the whole page (that box is what sizes the section);
  // a small picture keeps its size in the middle of it: object-fit none, or
  // for an svg a viewBox the page's size around the picture.
  var small = natural && natural.w < W / 3 && natural.h < H / 3;
  if (small && target !== image) {
    var vb = target.viewBox.baseVal;
    target.setAttribute('viewBox', [vb.x - (W - vb.width) / 2,
      vb.y - (H - vb.height) / 2, W, H].join(' '));
  }
  var mode = contents.writingMode();
  var style = {
    position: 'absolute',
    top: '0',
    width: W + 'px',
    height: H + 'px',
    'max-width': 'none',
    'max-height': 'none',
    margin: '0',
    padding: '0',
    border: '0',
    'object-fit': small ? 'none' : 'contain',
    'object-position': '50% 50%'
  };
  // The first page of a right-to-left pair is the right one.
  var fromRight = mode === 'vertical-rl' ||
    (onePage && rendition.manager.settings.direction === 'rtl');
  style[fromRight ? 'right' : 'left'] = inset + 'px';
  for (var prop in style) target.style.setProperty(prop, style[prop], 'important');
  // Positioned against the page itself, whatever wraps the image.
  var outer = target;
  for (var el = target.parentElement; el; el = el.parentElement) {
    el.style.setProperty('position', 'static', 'important');
    el.style.setProperty('transform', 'none', 'important');
    if (el.parentElement === body) outer = el;
  }
  // epub.js sizes a scroll-view strip from the body's top-level boxes, which
  // the positioned image leaves empty: the strip would be a few pixels long.
  // The box holding the image gets one screen along its block axis, and
  // keeps its children's margins inside (flow-root).
  if (_scrollView && outer !== target) {
    var across = mode.indexOf('vertical') === 0;
    outer.style.setProperty('display', 'flow-root', 'important');
    outer.style.setProperty('min-block-size', (across ? W : H) + 'px', 'important');
    outer.style.setProperty('margin', '0', 'important');
  }
  // Nothing on an image page is text: no selection loupe (iOS) while a
  // finger is held on it.
  body.style.setProperty('-webkit-user-select', 'none', 'important');
  body.style.setProperty('user-select', 'none', 'important');
  contents.expand();
}

// An svg length attribute in user units, or 0 when it is missing or relative.
function _svgLength(value) {
  if (!value || /%/.test(value)) return 0;
  return parseFloat(value) || 0;
}

// ── Image zoom ───────────────────────────────────────────────────────

// Under the 0.5 s at which WebKit's own long-press handling (and the
// WebView plugin's recognizer on iOS) can cancel the touch.
var IMAGE_LONG_PRESS_MS = 400;

// The image under (x, y) in [doc] when it is big enough to be worth zooming
// into (64 px both ways): an img, or the image inside an svg.
function zoomableImageAt(doc, x, y) {
  var el = doc.elementFromPoint(x, y);
  if (!el || !el.closest) return null;
  var image = el.closest('img');
  if (!image) {
    var svg = el.closest('svg');
    image = svg && svg.querySelector('image');
  }
  if (!image) return null;
  var r = image.getBoundingClientRect();
  var w = r.width, h = r.height;
  // What is painted, not the box: a filled page's img box is the whole page.
  if (image.localName === 'img' && image.naturalWidth) {
    var nw = image.naturalWidth, nh = image.naturalHeight;
    if (doc.defaultView.getComputedStyle(image).objectFit === 'none') {
      w = Math.min(w, nw);
      h = Math.min(h, nh);
    } else {
      var s = Math.min(w / nw, h / nh);
      w = nw * s;
      h = nh * s;
    }
  }
  return w >= 64 && h >= 64 ? image : null;
}

// [image] as Dart names it: its section's spine href and its place among
// the section's `img, svg image` elements. Null for no image.
function imageRef(contents, image) {
  if (!image) return null;
  var images = contents.document.querySelectorAll('img, svg image');
  var index = Array.prototype.indexOf.call(images, image);
  var section = book.spine.get(contents.sectionIndex);
  return index < 0 || !section ? null : { href: section.href, index: index };
}

// Asks Dart to open the zoom viewer on [image].
function sendImageLongPress(contents, image) {
  var ref = imageRef(contents, image);
  if (!ref) return;
  console.log('[EPUB_BRIDGE] imageLongPressed ' + ref.href + ' #' + ref.index);
  callDart('imageLongPressed', ref);
}

// ── Margins ──────────────────────────────────────────────────────────

function applyMargins() {
  // Shrink .epub-container to create visible margins around it.
  // The white space of #viewer around the smaller container acts as margins.
  // Using width/height instead of padding avoids the CSS overflow:hidden
  // padding-box clipping issue (overflow:hidden clips at the padding edge,
  // not the content edge, so padding-based margins let content bleed through).
  // epub.js Stage.size() reads container.clientWidth/clientHeight which
  // reflects the reduced dimensions, so pagination is correct.
  var styleEl = document.getElementById('marginStyle');
  if (!styleEl) return;
  // Scroll view: no side margins, so the text runs to the screen edges.
  var h = _scrollView ? 0 : currentMargins.horizontal;
  var v = currentMargins.vertical;
  styleEl.textContent =
    '.epub-container {' +
    '  width: calc(100vw - ' + (h * 2) + 'px) !important;' +
    '  height: calc(100vh - ' + (v * 2) + 'px) !important;' +
    '  position: absolute !important;' +
    '  top: ' + v + 'px !important;' +
    '  left: ' + h + 'px !important;' +
    // Scroll view: no bounce or glow at the ends, so one more slide past
    // the end reaches the reader as a drag (it changes chapter).
    (_scrollView ? '  overscroll-behavior: none;' : '') +
    '}';
  console.log('[EPUB_BRIDGE] applyMargins container h=' + h + ' v=' + v);
}

function setMargins(horizontal, vertical) {
  currentMargins.horizontal = horizontal;
  currentMargins.vertical = vertical;
  console.log('[EPUB_BRIDGE] setMargins h=' + horizontal + ' v=' + vertical);

  // Update the container CSS rule
  applyMargins();
  if (window._twoPage && rendition && rendition.manager) {
    rendition.manager.settings.gap = twoPageGap();
  }

  if (rendition && rendition.manager) relayoutInPlace();
}

// ── Two pages ─────────────────────────────────────────────────────────

// The gutter between the two pages: the side margins, so the pages look
// like the screen's two halves.
function twoPageGap() {
  return Math.max(24, 2 * currentMargins.horizontal);
}

// Switches epub.js's two-up layout for the next lay-out. updateAxis() puts
// the spread back to rendition._layout.settings.spread on every axis change,
// so that one is set too. Not rendition.spread(): its updateLayout() would
// take in a new stage size before epub.js's own resize sees it, and that
// resize would then do nothing.
function applyTwoPageSpread(on) {
  var spread = on ? 'auto' : 'none';
  rendition.settings.spread = spread;
  rendition._layout.settings.spread = spread;
  rendition._layout.spread(spread, 0);
  rendition.manager.settings.gap = on ? twoPageGap() : undefined;
}

// The two-page switch: the narrowest page area, in CSS pixels, that shows
// two pages side by side (Dart's kEpubTwoPageMinWidth), or null with the
// switch off.
var _twoPageMinWidth = null;

// Whether a page area [width] wide shows two pages. (A section can still
// show one: vertical text in a web view that cannot page it sideways.)
function twoPageAt(width) {
  return _twoPageMinWidth != null && !_scrollView && width >= _twoPageMinWidth &&
    !(rendition && rendition.settings.layout === 'pre-paginated');
}

// epub.js calls this for each size it is about to lay the book out at
// (DefaultViewManager.render() and resize()): the first size, a rotation,
// a fold, split view, and relayoutInPlace(). The web view's own width is
// the page area's, whatever shares the screen with it. Deciding here, and
// not from a message of Dart's, gives one lay-out per size: a message can
// arrive before the web view has its new size or after it, and each guess
// laid the book out twice one way round, first with the wrong spread.
function syncTwoPage() {
  var on = twoPageAt(window.innerWidth);
  if (on === window._twoPage) return;
  window._twoPage = on;
  applyTwoPageSpread(on);
}

// The switch changed: [minWidth] as _twoPageMinWidth.
function setTwoPage(minWidth) {
  _twoPageMinWidth = typeof minWidth === 'number' ? minWidth : null;
  console.log('[EPUB_BRIDGE] setTwoPage(' + _twoPageMinWidth + ') innerWidth=' + window.innerWidth);
  // Before loadBook() there is nothing to switch: it brings its own value.
  if (!rendition) return;
  // The book is still opening, and its rendition was made with the old
  // value: switch once it has started.
  if (!rendition.manager) {
    rendition.started.then(function () { setTwoPage(minWidth); });
    return;
  }
  if (!rendition.manager.isRendered()) {
    // Not laid out yet: its first lay-out takes the new spread.
    syncTwoPage();
  } else if (twoPageAt(window.innerWidth) !== window._twoPage) {
    // Laid out again at the place on screen; that lay-out asks syncTwoPage().
    relayoutInPlace();
  }
}

// Whether this web view can run vertical text's pages leftwards, which two
// pages side by side need (epub.js Contents.columns()): Chromium 145 and
// later, or WebKit. Without it vertical text stays on one page.
function twoPageVerticalSupported() {
  return (CSS.supports('column-wrap', 'wrap') && CSS.supports('column-height', '1px')) ||
    CSS.supports('-webkit-column-axis', 'horizontal');
}

// Whether the section on screen is laid out two pages wide.
function isTwoUp() {
  var m = rendition && rendition.manager;
  return !!(window._twoPage && m && m.layout && m.layout.divisor > 1 &&
    m.settings.axis === 'horizontal');
}

// ── Search ────────────────────────────────────────────────────────────

// The search in progress; searchBook() stops when a newer one replaces it.
var _searchId = 0;
var SEARCH_MAX_HITS = 500;
// Excerpt text either side of a match: little before, so the match shows
// early in a results line.
var SEARCH_BEFORE_CHARS = 12;
var SEARCH_AFTER_CHARS = 40;

// Searches the book for [query], one chapter at a time: each is parsed on
// its own and dropped before the next, so memory holds one chapter beyond
// what the reader shows. Sends Dart a searchProgress message per chapter
// ({id, searched, total, hits, toc}) and a last one ({id, done, capped}).
// A newer call ends this one (an empty query just stops it). Returns
// nothing: a returned promise logs an error on iOS (flutter_inappwebview).
function searchBook(id, query) {
  _searchId = id;
  _runSearch(id, foldForSearch(query));
}

async function _runSearch(id, needle) {
  var found = 0;
  try {
    await book.ready;
    // Linear chapters only, as locations: a jump into the others strands
    // the reader.
    var items = needle
      ? book.spine.spineItems.filter(function (item) { return item.linear; })
      : [];
    for (var i = 0; i < items.length && found < SEARCH_MAX_HITS; i++) {
      var hits = await _searchSection(items[i], needle, SEARCH_MAX_HITS - found);
      if (_searchId !== id) return;
      found += hits.length;
      callDart('searchProgress', {
        id: id,
        searched: i + 1,
        total: items.length,
        hits: hits,
        toc: hits.length ? _searchToc(hits[0].cfi) : null
      });
      // Let the page draw between chapters.
      await new Promise(function (resolve) { setTimeout(resolve, 0); });
      if (_searchId !== id) return;
    }
  } catch (e) {
    console.error('[EPUB_BRIDGE] search failed: ' + e);
  }
  if (_searchId === id) {
    callDart('searchProgress', {
      id: id,
      done: true,
      capped: found >= SEARCH_MAX_HITS
    });
  }
}

// One chapter's matches (see _searchDocument); none when it can't be read.
async function _searchSection(item, needle, limit) {
  try {
    return _searchDocument(await _sectionDocument(item, 10000), item, needle, limit);
  } catch (e) {
    console.warn('[EPUB_BRIDGE] search: skipping section ' + item.index +
      ': ' + (e && e.message || e));
    return [];
  }
}

// Never item.load()/unload(): the section caches its document, and an unload
// clears a load the reader or locations has in flight. The document
// book.load() parses for the caller alone is freed once that is done with it.
// ponytail: a chapter whose zip entry never settles (a corrupt archive) fails
// after [ms]; its parse may still finish in the background.
async function _sectionDocument(item, ms) {
  return item.document || await _withTimeout(book.load(item.url), ms);
}

function _withTimeout(promise, ms) {
  var timer;
  return Promise.race([
    promise,
    new Promise(function (resolve, reject) {
      timer = setTimeout(function () { reject(new Error('timed out')); }, ms);
    })
  ]).finally(function () {
    // Pending, the timer would keep the parsed chapter reachable until it
    // fired: every chapter of the last 10 s alive at once.
    clearTimeout(timer);
  });
}

function _searchToc(cfi) {
  try {
    return tocPlacement(cfi);
  } catch (e) {
    return null;
  }
}

// Folds text for matching one UTF-16 unit for one, so an index into the
// folded text is an index into the original: full-width ASCII to ASCII,
// the ideographic space to a space, ASCII letters to lowercase.
function foldForSearch(text) {
  return text.replace(/[\uFF01-\uFF5E\u3000A-Z]/g, function (c) {
    var code = c.charCodeAt(0);
    if (code === 0x3000) return ' ';
    if (code > 0xFF00) code -= 0xFEE0;
    return String.fromCharCode(code).toLowerCase();
  });
}

// The nodes that hold the text of [doc] as it reads: no ruby readings, no
// script and style contents, and none that are only white space.
function _textNodes(doc) {
  var nodes = [];
  var body = doc.body || doc.getElementsByTagName('body')[0];
  if (!body) return nodes;
  var walker = doc.createTreeWalker(body, NodeFilter.SHOW_TEXT, null, false);
  var node;
  while ((node = walker.nextNode())) {
    var parent = node.parentNode.localName;
    if (!/\S/.test(node.nodeValue) || parent === 'script' || parent === 'style' ||
        isInRubyAnnotation(node, body)) {
      continue;
    }
    nodes.push(node);
  }
  return nodes;
}

// The matches of [needle] (folded) in [doc], a chapter of [section], at
// most [limit]: {cfi, before, match, after}. A word split by ruby matches as
// it reads and its furigana never does (_textNodes()).
function _searchDocument(doc, section, needle, limit) {
  var nodes = _textNodes(doc);
  var starts = [];
  var text = '';
  nodes.forEach(function (node) {
    starts.push(text.length);
    text += node.nodeValue;
  });
  var folded = foldForSearch(text);
  var hits = [];
  // Matches come in text order, so the nodes they start and end in only
  // move forward.
  var first = 0;
  var last = 0;
  var at = folded.indexOf(needle);
  while (at !== -1 && hits.length < limit) {
    var end = at + needle.length;
    while (first + 1 < nodes.length && starts[first + 1] <= at) first++;
    if (last < first) last = first;
    while (last + 1 < nodes.length && starts[last + 1] < end) last++;
    var range = doc.createRange();
    range.setStart(nodes[first], at - starts[first]);
    range.setEnd(nodes[last], end - starts[last]);
    hits.push({
      cfi: section.cfiFromRange(range),
      before: _excerpt(text, at - SEARCH_BEFORE_CHARS, at),
      match: text.slice(at, end),
      after: _excerpt(text, end, end + SEARCH_AFTER_CHARS)
    });
    at = folded.indexOf(needle, end);
  }
  return hits;
}

// text[from, to) with its whitespace collapsed, widened rather than cut
// through a surrogate pair.
function _excerpt(text, from, to) {
  from = Math.max(0, from);
  to = Math.min(text.length, to);
  if (from > 0 && /[\uDC00-\uDFFF]/.test(text.charAt(from))) from--;
  if (to < text.length && /[\uDC00-\uDFFF]/.test(text.charAt(to))) to++;
  return text.slice(from, to).replace(/\s+/g, ' ');
}

// Shows a search hit (a range CFI from searchBook) and marks it for a
// moment.
function showSearchHit(cfi, text) {
  _displayCfi(cfi).then(function () {
    if (!_markWord(cfi, text)) return;
    setTimeout(function () {
      if (_currentWordHighlightCfi === cfi) clearWordHighlight();
    }, 2500);
  });
}

// ── Text that moves ───────────────────────────────────────────────────

// A chapter's text still moves while it is on screen: furigana comes, goes or
// changes, a picture or a font arrives. epub.js goes by where the text was:
// - A mark (a highlight, an underline, the tapped word, a search hit) is boxes
//   it draws beside the chapter. It does so before the chapter has the
//   reader's text size, spacing and furigana, and later only when the
//   chapter's page count changes.
// - It counts a chapter's pages when it reports one. Its own check for a new
//   size watches the root, whose size is the page's. So text that ran onto one
//   more page was never shown: next() left the chapter before it.
// So the bridge follows the text itself, two frames after it moved: by then it
// is where it will stay (in WKWebView vertical text moves a last time after
// its chapter got its size).
var _textMoved = false;    // Since the chapter was last measured
var _followDue = false;
// Where the reader jumped to, until they move on (unpinScroll()): the place is
// the start of the page that holds it, and the text can part the two.
var _jumpedTo = null;
var _reportedScroll = null; // Where the strip stood as its page was reported
var _furiganaComing = new WeakSet(); // Chapters with more furigana on its way
var _textObserver = new MutationObserver(_onTextMoved);

// A fixed-layout page is drawn for its size, and stays the page it is.
function _onTextMoved() {
  _textMoved = rendition.settings.layout !== 'pre-paginated';
  _followTextSoon();
}

// A chapter that has all the reader's settings and is about to be shown.
function _followText(contents) {
  _redrawMarks();
  var doc = contents.document;
  _textObserver.observe(doc.documentElement, {
    subtree: true,
    childList: true,
    characterData: true,
    attributeFilter: ['class', 'style']
  });
  doc.addEventListener('load', _onTextMoved, true);
  contents.window.addEventListener('resize', _followTextSoon);
}

function _followTextSoon() {
  if (_followDue) return;
  _followDue = true;
  requestAnimationFrame(function () {
    requestAnimationFrame(function () {
      _followDue = false;
      _followPlace();
      _redrawMarks();
      // What measuring changed itself is no reason to measure again.
      _textObserver.takeRecords();
      _renderedIframeDocs().forEach(function (doc) {
        if (doc.fonts && doc.fonts.status === 'loading') {
          doc.fonts.ready.then(_onTextMoved);
        }
      });
    });
  });
}

// Generated furigana replaces the text nodes a mark was drawn on, which
// empties its range: the marks are found in the chapter again too.
function _redrawMarks() {
  rendition.views().forEach(function (view) {
    if (!view.contents) return;
    rendition.annotations.clear(view);
    rendition.annotations.inject(view);
  });
}

// The chapter on screen, when it is the one reported last and no other is on
// its way.
function _shownView() {
  var location = rendition && rendition.location;
  var view = location && rendition.manager.views.last();
  return view && view.contents && !rendition.displaying &&
    view.index === location.start.index ? view : null;
}

// Whether the strip is on its way to another page than the one reported last.
function _isTurning() {
  return rendition.q.length() > 0 || _scrolledSince(_reportedScroll);
}

// When the text has moved, turns to the page that has the reader's place now,
// and once all furigana is in, measures the chapter anew and reports it. That
// goes over all text before the page, which in a long chapter takes too long
// to do for each of the many parts furigana comes in.
function _followPlace() {
  var view = _shownView();
  if (!_textMoved || !view) return;
  var isTurning = _isTurning();
  if (!isTurning) _turnTo(_jumpedTo || rendition.place);
  if (_furiganaComing.has(view.contents.document)) return;
  _textMoved = false;
  var was = rendition.location;
  var now = rendition.currentLocation(); // epub.js sizes the chapter here
  if (!now || !now.start || !now.end) return;
  rendition.location = now;
  if (isTurning || now.start.cfi === was.start.cfi && now.end.cfi === was.end.cfi &&
      now.end.displayed.total === was.end.displayed.total) return;
  _pendingNavChars = false; // the same place, not a turn
  _holdPlace = true;
  // Not reportLocation(), which a turn could overtake.
  rendition.emit('relocated', now);
}

// Before a page turn: when the text has moved, brings the reader's place back
// on screen and makes the strip as long as the text is now, which is cheap. The
// chapter's end that epub.js pinned is let go of first: it would move on with
// the text and take the reader along. Returns _shownView().
function _catchUp() {
  var view = _shownView();
  if (!_textMoved || !view) return view;
  rendition.manager.unpinScroll();
  if (!_isTurning()) _turnTo(_jumpedTo || rendition.place);
  view.expand();
  return view;
}

// The page to report, when the text moved after it was turned to: another one
// can have the place that was jumped to or is held.
function _whereTargetIs(location) {
  var target = _jumpedTo || (_holdPlace && rendition.place);
  if (!_textMoved || !target || !_turnTo(target)) return location;
  var now = rendition.currentLocation();
  return rendition.location = now && now.start && now.end ? now : location;
}

// Turns to the page of the chapter on screen that has [target], or that epub.js
// holds in place (pinScroll(); it keeps the pin of a view that a re-layout took
// down). Says whether that was needed. A place without a box is on no page.
function _turnTo(target) {
  var manager = rendition.manager;
  var isAway = function () {
    var rect = _placeBox(target);
    return !!rect && !_overlapsPage(rendition.getContents()[0], rect);
  };
  if (!isAway()) return false;
  var view = manager.views.last();
  var turn = function () {
    if (manager._pin && manager._pin.view === view) manager._pin.apply();
    else manager.display(view.section, target);
  };
  turn();
  // A page that there was not before. Only then, as the chapter is laid out
  // once more for its new size.
  if (isAway()) {
    view.expand();
    turn();
  }
  _reportedScroll = stripScroll();
  return true;
}

// ── Annotations ───────────────────────────────────────────────────────

// What the page on screen is called: by epub.js, which goes by its text, and as
// it was reported.
var _pageName = { byText: '', reported: '' };

// Each CFI as the reader writes one now, found in the displayed section, or
// null. A bookmark saved while generated furigana still counted in CFIs
// (before the epub.js hasFurigana() patch) never equals the current
// location's CFI as stored; found and written again, it does, so the
// bookmark icon still shows it.
// So does one of a page that had another name: with only a picture it was named
// by the text beside it, and others by text that is hidden, or a reading
// (Mapping.walk() in epub.js).
function normalizeCfis(cfis) {
  var contents = rendition ? rendition.getContents() : [];
  return JSON.stringify(cfis.map(function (cfi) {
    try {
      var parsed = new ePub.CFI(cfi);
      for (var i = 0; i < contents.length; i++) {
        if (contents[i].sectionIndex !== parsed.spinePos) continue;
        var range = parsed.toRange(contents[i].document);
        var written = range ? contents[i].cfiFromRange(range) : null;
        var isThisPage = cfi === _pageName.byText || written === _pageName.byText ||
          !!range && _isUnseen(range) && _isShown(cfi);
        return isThisPage ? _pageName.reported : written;
      }
    } catch (e) {
      console.log('[EPUB_BRIDGE] normalizeCfis failed:', e);
    }
    return null;
  }));
}

// Whether [range], a place, is in text that names no page: without a box, or a
// reading.
function _isUnseen(range) {
  var node = range.startContainer;
  if (node.nodeType !== Node.TEXT_NODE) return false;
  var box = ePub.utils.nodeBounds(node);
  return !box.width && !box.height || isInRubyAnnotation(node, node.ownerDocument.body);
}

// text is the highlight's saved text, which picks the reading of its CFI
// while generated furigana is on the page (epub.js EpubCFI.textRange()).
function addHighlight(cfi, color, opacity, text) {
  if (!rendition) return;
  rendition.annotations.highlight(
    cfi, { text: text || '' },
    function () {},
    'epub-highlight',
    { 'fill': color || 'yellow', 'fill-opacity': opacity || '0.3' }
  );
}

function removeHighlight(cfi) {
  if (!rendition) return;
  rendition.annotations.remove(cfi, 'highlight');
}

// The CFI (as passed to addHighlight) of the reader's highlight drawn under
// (x, y), a point in contents' viewport, or null; never the tapped-word
// mark. Hit-tested here because epub.js's mark callbacks fire on touchstart
// (a swipe too) and on click, after touchend already sent the tap to Dart.
function highlightAtPoint(contents, x, y) {
  if (!rendition) return null;
  var annotations = rendition.annotations;
  var hashes = annotations._annotationsAt(contents.sectionIndex) || [];
  // Newest first: the one drawn on top.
  for (var i = hashes.length - 1; i >= 0; i--) {
    var a = annotations._annotations[hashes[i]];
    if (!a || a.type !== 'highlight' || !a.mark ||
        a.cfiRange === _currentWordHighlightCfi) {
      continue;
    }
    var rects = a.mark.range.getClientRects();
    for (var j = 0; j < rects.length; j++) {
      var r = rects[j];
      if (x >= r.left && x < r.right && y >= r.top && y < r.bottom) {
        return a.cfiRange;
      }
    }
  }
  return null;
}

function addUnderline(cfi) {
  if (!rendition) return;
  rendition.annotations.underline(cfi, {}, function () {}, 'epub-underline');
}

function removeUnderline(cfi) {
  if (!rendition) return;
  rendition.annotations.remove(cfi, 'underline');
}

// ── Selection ─────────────────────────────────────────────────────────

function clearSelection() {
  if (!rendition) return;
  try {
    rendition.getContents().forEach(function (contents) {
      try {
        var sel = contents.window.getSelection();
        if (sel) sel.removeAllRanges();
      } catch (e) { /* ignore */ }
    });
  } catch (e) { /* ignore */ }
  hasSelection = false;
  callDart('selectionCleared');
}

function expandToSentence() {
  if (!rendition) return;
  try {
    var contentsArr = rendition.getContents();
    if (contentsArr && contentsArr.length > 0) {
      var contents = contentsArr[0];
      var doc = contents.document;
      expandSelectionToSentence(doc, contents);
    }
  } catch (e) {
    console.error('[EPUB_BRIDGE] expandToSentence error:', e);
  }
}

// Reports the approximate visible-character count of the current page for
// reading stats. Failures report nothing (Dart treats a missing count as 0
// for the session).
function reportPageChars(startCfi, endCfi) {
  var count = countChars(startCfi, endCfi);
  if (count === null) return;
  // pageKey lets the Dart session tracker drop duplicate reports for the
  // page that is already displayed (defense in depth on top of the
  // _pendingNavChars gate).
  callDart('pageChars', { count: count, pageKey: startCfi });
}

// The number of characters between two CFIs of the displayed section, with
// whitespace stripped, or null when they do not resolve.
// A range's text without ruby annotations: the <rt> readings (furigana,
// injected or the book's own) and the <rp> fallback parentheses.
function textWithoutRuby(range) {
  var frag = range.cloneContents();
  var ruby = frag.querySelectorAll('rt, rp');
  for (var i = 0; i < ruby.length; i++) {
    ruby[i].parentNode.removeChild(ruby[i]);
  }
  return frag.textContent || '';
}

function countChars(startCfi, endCfi) {
  if (!rendition) return null;
  try {
    // Resolve each page boundary as its own point CFI against the document
    // that is already rendered. Joining the two CFIs into one range CFI
    // ("epubcfi(a),epubcfi(b)") does not work: EpubCFI.parse strips the
    // leading "epubcfi(" and the trailing ")" of the whole string, so the
    // join parses into garbage and silently yields no range.
    var contents = rendition.getContents()[0];
    if (!contents || !contents.document) return null;
    var doc = contents.document;
    var r1 = new ePub.CFI(startCfi).toRange(doc);
    var r2 = new ePub.CFI(endCfi).toRange(doc);
    if (!r1 || !r2) {
      console.log('[EPUB_BRIDGE] pageChars: CFI did not resolve in rendered doc');
      return null;
    }
    var range = doc.createRange();
    range.setStart(r1.startContainer, r1.startOffset);
    range.setEnd(r2.startContainer, r2.startOffset);
    // Strip ruby annotations (<rt> readings, <rp> fallback parens) before
    // counting: the raw text would include injected furigana, so the count
    // would jump when a user toggles furigana on/off. Keeping counts
    // furigana-invariant stops the lookups-per-1,000-characters metric from
    // shifting for a reason that has nothing to do with reading behaviour.
    return textWithoutRuby(range).replace(/\s+/g, '').length;
  } catch (e) {
    // Malformed CFIs and out-of-order boundaries both throw synchronously;
    // this runs inside the 'relocated' listener, so it must never escape.
    console.log('[EPUB_BRIDGE] pageChars failed:', e);
    return null;
  }
}

// Scroll view has no page turns to arm _pendingNavChars, so every settle
// counts the text revealed past the furthest point already counted in this
// section: text that only flew past between two settles is never counted,
// nor is text counted again on the way back. It goes without a pageKey:
// a reader scrolling a few lines at a time never stays on one settle for
// the Dart page dwell, which dropped almost everything read that way.
// screens (that text as a fraction of the screen) counts pages.
function reportNewScrollChars(start, endCfi) {
  var from = start.cfi;
  if (_scrollCountedEnd && _scrollCountedEnd.index === start.index) {
    try {
      var cfi = new ePub.CFI();
      if (cfi.compare(_scrollCountedEnd.cfi, from) > 0) from = _scrollCountedEnd.cfi;
      if (cfi.compare(endCfi, from) <= 0) return;
    } catch (e) {
      console.log('[EPUB_BRIDGE] scroll chars: compare failed:', e);
      return;
    }
  }
  _scrollCountedEnd = { index: start.index, cfi: endCfi };
  var count = countChars(from, endCfi);
  if (count === null) return;
  var screen = from === start.cfi ? count : countChars(start.cfi, endCfi);
  callDart('pageChars', {
    count: count,
    pageKey: null,
    screens: screen > 0 ? Math.min(1, count / screen) : 0
  });
}

// ── Scroll view ───────────────────────────────────────────────────────

// Where the strip stands along its scroll axis. Right-to-left containers
// report scrollLeft as 0 at the start going negative ("negative" scroll
// type, current Chromium and WebKit) or as the maximum at the start
// ("default"); both become a distance from the start.
function scrollEdges() {
  var manager = rendition && rendition.manager;
  var container = manager && manager.container;
  if (!container) return null;
  var axis = manager.settings.axis;
  var dir = manager.settings.direction;
  var pos, max;
  if (axis === 'vertical') {
    pos = container.scrollTop;
    max = container.scrollHeight - container.clientHeight;
  } else {
    pos = container.scrollLeft;
    max = container.scrollWidth - container.clientWidth;
    if (dir === 'rtl') {
      pos = manager.settings.rtlScrollType === 'default' ? max - pos : -pos;
    }
  }
  return { axis: axis, dir: dir, atStart: pos <= 1, atEnd: pos >= max - 1 };
}

// Blank space after a vertical chapter's last line, so the end of the strip
// doesn't leave that line against the screen edge (there are no side
// margins in scroll view). padding-block-end is the left side in
// vertical-rl, and the strip covers the whole document ([MEKURU PATCH] in
// IframeView.expand()). Horizontal text keeps the vertical margin below it,
// and image-only sections get none, so an illustration still fits a screen.
var SCROLL_END_SPACE = '2em';

function addScrollEndSpace(contents) {
  var body = contents.document.body;
  if (!body || !body.textContent.trim()) return;
  var mode = contents.window.getComputedStyle(body).writingMode || '';
  if (mode.indexOf('vertical') !== 0) return;
  body.style.setProperty('padding-block-end', SCROLL_END_SPACE, 'important');
}

// Opens the strip at its end (going back into the previous chapter) and
// keeps it there while the chapter settles (epub.js pinScroll()). The pin's
// scrolls are silent, so the new place is reported directly.
function pinScrollEnd() {
  var manager = rendition.manager;
  var view = manager.views.last();
  if (!view) return;
  manager.pinScroll(view, function () {
    var container = manager.container;
    // The strip's length along either axis is at most this.
    scrollStrip(container.scrollWidth + container.scrollHeight, true);
    rendition.reportLocation();
  });
}

// The reader is taking over (a touch, a page turn, a jump): stop holding a
// position in place (epub.js pinScroll()), and the place (keepPlace()).
function unpinScroll() {
  _holdPlace = false;
  _jumpedTo = null;
  if (rendition && rendition.manager) rendition.manager.unpinScroll();
}

// Moves the strip `px` forward along its scroll axis (back when negative).
// epub.js's scrollBy flips the sign for right-to-left text, browsers clamp
// at the ends, and (unless [silent]) the scroll event reports the new
// location.
function scrollStrip(px, silent) {
  var manager = rendition.manager;
  if (manager.settings.axis === 'vertical') {
    manager.scrollBy(0, px, silent);
  } else {
    manager.scrollBy(px, 0, silent);
  }
}

// One screen along the strip's scroll axis, for edge taps.
function screenLength() {
  var manager = rendition.manager;
  var container = manager.container;
  return manager.settings.axis === 'vertical' ? container.clientHeight : container.clientWidth;
}

// ── Link-at-point detection ───────────────────────────────────────────

function getLinkAtPoint(clientX, clientY, doc) {
  try {
    var el = doc.elementFromPoint(clientX, clientY);
    while (el) {
      if (el.tagName === 'A' && el.hasAttribute('href')) return el;
      el = el.parentElement;
    }
    return null;
  } catch (e) {
    return null;
  }
}

// ── Word-at-point detection ───────────────────────────────────────────

// How far (CSS px) outside a character's box a tap still counts as on it.
var TAP_SLOP_PX = 8;

// How far the point lies outside the box of the character of text node
// `node` at `index` (0 inside it); Infinity when that character has no box
// (no such index, or collapsed white space).
function distanceToChar(node, index, x, y) {
  if (index < 0 || index >= node.length) return Infinity;
  var range = node.ownerDocument.createRange();
  range.setStart(node, index);
  range.setEnd(node, index + 1);
  var rect = range.getBoundingClientRect();
  if (!rect || !rect.width || !rect.height) return Infinity;
  return Math.max(rect.left - x, x - rect.right, rect.top - y, y - rect.bottom, 0);
}

function getTextAtPoint(clientX, clientY, doc) {
  try {
    var range = doc.caretRangeFromPoint(clientX, clientY);
    if (!range) return null;

    var node = range.startContainer;
    var offset = range.startOffset;

    // Must be a text node
    if (node.nodeType !== 3) return null;

    // caretRangeFromPoint snaps to the nearest caret position even far from
    // any text, so the tap must be on a character beside it: the one after
    // the caret (tapped in its first half) or before it (its second half).
    // Boxes are screen rectangles, so this holds in every writing mode.
    var after = distanceToChar(node, offset, clientX, clientY);
    var before = distanceToChar(node, offset - 1, clientX, clientY);
    if (Math.min(after, before) > TAP_SLOP_PX) return null;
    if (before < after) offset -= 1;

    // In the furigana (or its brackets): use the ruby's base text.
    if (isInRubyAnnotation(node, null)) {
      var ruby = node.parentElement.closest('ruby');
      var baseNode = ruby ? rubyBaseNode(ruby) : null;
      if (baseNode) {
        node = baseNode;
        offset = Math.min(offset, node.textContent.length - 1);
        if (offset < 0) offset = 0;
      }
    }

    var block = nearestBlock(node);

    // Collect full text content and compute character offset
    // by walking text nodes in document order
    var walker = doc.createTreeWalker(block, NodeFilter.SHOW_TEXT, null, false);
    var charOffset = 0;
    var foundTarget = false;
    var current;

    while ((current = walker.nextNode())) {
      // Skip text nodes inside <rt> elements (furigana)
      if (isInRubyAnnotation(current, block)) continue;

      if (current === node) {
        charOffset += offset;
        foundTarget = true;
        break;
      }
      charOffset += current.textContent.length;
    }

    if (!foundTarget) return null;

    // Store block reference for later highlighting
    _lastTappedBlock = block;
    _lastTappedDoc = doc;

    // The raw offset within the block text (before any trimming)
    var blockCharOffset = charOffset;

    // Build surrounding text (excluding <rt> content)
    var surroundingText = getBlockTextWithoutRt(block);

    // Limit to ~500 characters around the tap point
    var maxLen = 500;
    if (surroundingText.length > maxLen) {
      var sentenceDelimiters = '\u3002\uff01\uff1f\n';
      var start = Math.max(0, charOffset - Math.floor(maxLen / 2));
      var end = Math.min(surroundingText.length, charOffset + Math.floor(maxLen / 2));

      // Try to snap to sentence boundaries
      for (var s = start; s > Math.max(0, start - 100); s--) {
        if (sentenceDelimiters.indexOf(surroundingText[s]) !== -1) {
          start = s + 1;
          break;
        }
      }
      for (var e = end; e < Math.min(surroundingText.length, end + 100); e++) {
        if (sentenceDelimiters.indexOf(surroundingText[e]) !== -1) {
          end = e + 1;
          break;
        }
      }

      charOffset = charOffset - start;
      surroundingText = surroundingText.substring(start, end);
    }

    var tappedChar = charOffset < surroundingText.length
        ? surroundingText[charOffset]
        : '';

    // If the resolved character is empty or whitespace, the tap landed on
    // blank space (caretRangeFromPoint snaps to the nearest text node even
    // when tapping far from any text).  Treat this as "no text at point".
    if (!tappedChar || !tappedChar.trim()) return null;

    return {
      surroundingText: surroundingText,
      charOffset: charOffset,
      blockCharOffset: blockCharOffset,
      tappedChar: tappedChar
    };
  } catch (e) {
    console.error('[EPUB_BRIDGE] getTextAtPoint error:', e);
    return null;
  }
}

// [block]'s text without its ruby annotations, as text lookups read it.
// [onText], when given, is told each text node kept and where it starts.
function getBlockTextWithoutRt(block, onText) {
  var text = '';
  var walker = block.ownerDocument.createTreeWalker(
    block, NodeFilter.SHOW_TEXT, null, false
  );
  var current;
  while ((current = walker.nextNode())) {
    if (isInRubyAnnotation(current, block)) continue;
    if (onText) onText(current, text.length);
    text += current.textContent;
  }
  return text;
}

var BLOCK_TAGS = ['p', 'div', 'li', 'td', 'th', 'blockquote', 'section',
                  'article', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'body'];

// The nearest block-level element around [node], else its document's body.
// localName: lowercase in XHTML documents too, unlike tagName.
function nearestBlock(node) {
  var block = node.nodeType === Node.ELEMENT_NODE ? node : node.parentElement;
  while (block && BLOCK_TAGS.indexOf(block.localName) === -1) {
    block = block.parentElement;
  }
  return block || node.ownerDocument.body;
}

// Whether [node] sits in a ruby annotation below [root] (null: anywhere):
// the furigana in <rt>, or the <rp> brackets shown where ruby isn't
// supported. Text lookups skip both, so brackets never reach MeCab.
function isInRubyAnnotation(node, root) {
  var p = node.parentElement;
  while (p && p !== root) {
    // localName: lowercase in XHTML documents too, unlike tagName.
    if (p.localName === 'rt' || p.localName === 'rp') return true;
    p = p.parentElement;
  }
  return false;
}

// The base text of [ruby]: its first text outside the annotation, written
// directly in <ruby> or inside <rb>.
function rubyBaseNode(ruby) {
  var walker = ruby.ownerDocument.createTreeWalker(
    ruby, NodeFilter.SHOW_TEXT, null, false
  );
  var current;
  while ((current = walker.nextNode())) {
    if (current.textContent.trim().length > 0 &&
        !isInRubyAnnotation(current, ruby)) {
      return current;
    }
  }
  return null;
}

// ── Word highlighting ─────────────────────────────────────────────────

function highlightWordInBlock(blockCharStart, wordLength) {
  try {
    // Clear any previous word highlight
    clearWordHighlight();

    if (!_lastTappedBlock || !_lastTappedDoc) {
      console.warn('[EPUB_BRIDGE] highlightWordInBlock: no stored block');
      return;
    }
    if (!rendition) return;

    var block = _lastTappedBlock;
    var doc = _lastTappedDoc;

    // Walk text nodes (skipping <rt>) to find the Range for the word
    var walker = doc.createTreeWalker(block, NodeFilter.SHOW_TEXT, null, false);
    var runningOffset = 0;
    var startNode = null, startOffset = 0;
    var endNode = null, endOffset = 0;
    var current;
    var wordEnd = blockCharStart + wordLength;

    while ((current = walker.nextNode())) {
      // Skip <rt> text nodes
      if (isInRubyAnnotation(current, block)) continue;

      var nodeLen = current.textContent.length;
      var nodeEnd = runningOffset + nodeLen;

      // Find start node
      if (!startNode && blockCharStart >= runningOffset && blockCharStart < nodeEnd) {
        startNode = current;
        startOffset = blockCharStart - runningOffset;
      }

      // Find end node
      if (!endNode && wordEnd > runningOffset && wordEnd <= nodeEnd) {
        endNode = current;
        endOffset = wordEnd - runningOffset;
      }

      runningOffset = nodeEnd;
      if (startNode && endNode) break;
    }

    if (!startNode || !endNode) {
      console.warn('[EPUB_BRIDGE] highlightWordInBlock: could not find text nodes');
      return;
    }

    // Create a Range spanning the word
    var range = doc.createRange();
    range.setStart(startNode, startOffset);
    range.setEnd(endNode, endOffset);

    // Convert Range to CFI using epub.js contents
    var contents = rendition.getContents();
    if (contents && contents.length > 0) {
      var cfi = contents[0].cfiFromRange(range);
      if (cfi) {
        _markWord(cfi);
        console.log('[EPUB_BRIDGE] highlighted word CFI: ' + cfi);
      }
    }
  } catch (e) {
    console.error('[EPUB_BRIDGE] highlightWordInBlock error:', e);
  }
}

// Marks [cfi] in the word-highlight slot (the tapped word, a search hit)
// and says whether it did: not over the reader's own highlight of that very
// range, which clearing the slot would remove. [text] as for addHighlight.
function _markWord(cfi, text) {
  clearWordHighlight();
  if (!rendition ||
      rendition.annotations._annotations[encodeURI(cfi + 'highlight')]) {
    return false;
  }
  addHighlight(cfi, '#4FC3F7', '0.4', text);
  _currentWordHighlightCfi = cfi;
  return true;
}

function clearWordHighlight() {
  if (_currentWordHighlightCfi) {
    try {
      removeHighlight(_currentWordHighlightCfi);
    } catch (e) { /* ignore */ }
    _currentWordHighlightCfi = null;
  }
}

// ── Sentence expansion (long-press) ──────────────────────────────
//
// Called by the 1-second long-press timer. At this point the browser
// has already selected a word (~500ms native long-press). This function
// expands the selection to full sentence boundaries using the word
// selection's anchor as the reference point.

function expandSelectionToSentence(doc, contents) {
  try {
    var sel = contents.window.getSelection();
    if (!sel || sel.rangeCount === 0) return;

    // Use the anchor of the current selection as the expansion point
    var node = sel.anchorNode;
    var offset = sel.anchorOffset;

    if (!node || node.nodeType !== 3) return;

    // In the furigana (or its brackets): use the ruby's base text.
    if (isInRubyAnnotation(node, null)) {
      var ruby = node.parentElement.closest('ruby');
      var baseNode = ruby ? rubyBaseNode(ruby) : null;
      if (baseNode) {
        node = baseNode;
        offset = Math.min(offset, node.textContent.length - 1);
        if (offset < 0) offset = 0;
      }
    }

    var block = nearestBlock(node);

    // Get block text (excluding furigana) and find character offset
    var blockText = getBlockTextWithoutRt(block);
    var walker = doc.createTreeWalker(block, NodeFilter.SHOW_TEXT, null, false);
    var charOffset = 0;
    var foundTarget = false;
    var current;
    while ((current = walker.nextNode())) {
      if (isInRubyAnnotation(current, block)) continue;
      if (current === node) {
        charOffset += offset;
        foundTarget = true;
        break;
      }
      charOffset += current.textContent.length;
    }
    if (!foundTarget) return;

    // Expand to sentence boundaries
    var sentenceDelimiters = '\u3002\uff01\uff1f.!?\n';
    var sentStart = charOffset;
    var sentEnd = charOffset;

    while (sentStart > 0) {
      if (sentenceDelimiters.indexOf(blockText[sentStart - 1]) !== -1) break;
      sentStart--;
    }
    while (sentEnd < blockText.length) {
      if (sentenceDelimiters.indexOf(blockText[sentEnd]) !== -1) {
        sentEnd++; // include the delimiter
        break;
      }
      sentEnd++;
    }

    var sentenceText = blockText.substring(sentStart, sentEnd).trim();
    if (!sentenceText) return;

    // Walk text nodes to find DOM positions for sentence boundaries
    walker = doc.createTreeWalker(block, NodeFilter.SHOW_TEXT, null, false);
    var runningOffset = 0;
    var startNode = null, startOff = 0;
    var endNode = null, endOff = 0;

    while ((current = walker.nextNode())) {
      if (isInRubyAnnotation(current, block)) continue;

      var nodeLen = current.textContent.length;
      var nodeEnd = runningOffset + nodeLen;

      if (!startNode && sentStart >= runningOffset && sentStart < nodeEnd) {
        startNode = current;
        startOff = sentStart - runningOffset;
      }
      if (!endNode && sentEnd > runningOffset && sentEnd <= nodeEnd) {
        endNode = current;
        endOff = sentEnd - runningOffset;
      }

      runningOffset = nodeEnd;
      if (startNode && endNode) break;
    }

    if (!startNode || !endNode) return;

    // Replace the word selection with the full sentence selection.
    var sentenceRange = doc.createRange();
    sentenceRange.setStart(startNode, startOff);
    sentenceRange.setEnd(endNode, endOff);
    sel.removeAllRanges();
    sel.addRange(sentenceRange);

    var cfi = null;
    var contentsArr = rendition.getContents();
    if (contentsArr && contentsArr.length > 0) {
      try {
        cfi = contentsArr[0].cfiFromRange(sentenceRange);
      } catch (e) {
        console.warn('[EPUB_BRIDGE] cfiFromRange failed for sentence:', e);
      }
    }

    var clientRect = sentenceRange.getBoundingClientRect();
    var iframe = contents.document.defaultView.frameElement;
    var iframeRect = iframe.getBoundingClientRect();
    var ww = window.innerWidth;
    var wh = window.innerHeight;
    var normalizedRect = {
      left: (iframeRect.left + clientRect.left) / ww,
      top: (iframeRect.top + clientRect.top) / wh,
      width: clientRect.width / ww,
      height: clientRect.height / wh
    };

    hasSelection = true;
    console.log('[EPUB_BRIDGE] long-press sentence expanded: "' +
      sentenceText.substring(0, 40) + '..."');
    callDart('sentenceSelected', {
      cfi: cfi || '',
      text: sentenceText,
      rect: normalizedRect
    });
  } catch (e) {
    console.error('[EPUB_BRIDGE] expandSelectionToSentence error:', e);
  }
}

// ── Snap to last page (for backward navigation) ──────────────────

/**
 * After navigating to a previous section via rendition.display(),
 * scroll to the LAST page of that section.
 *
 * The core problem: epub.js paginates using CSS columns but
 * scrollHeight/scrollWidth may be inaccurate when images haven't
 * loaded yet (the browser reports a smaller scroll dimension).
 * Instead of relying on scrollHeight, we use the page count from
 * epub.js's location data: offset = (totalPages - 1) * delta.
 *
 * This function is called after a rAF + setTimeout so the browser
 * has had at least one frame to lay out the new section. It snaps only
 * while current() holds: no other navigation has started.
 */
function snapToLastPage(caller, current) {
  if (!rendition || !rendition.manager) {
    console.log('[EPUB_BRIDGE] ' + caller + ' snapToLastPage: no manager');
    return;
  }

  var manager = rendition.manager;
  var views = manager.views;
  if (!views || !views._views || views._views.length === 0) {
    console.log('[EPUB_BRIDGE] ' + caller + ' snapToLastPage: no views');
    return;
  }

  var view = views._views[views._views.length - 1];
  var container = manager.container;
  var layout = rendition.settings;
  var axis = manager.settings.axis;
  var dir = manager.settings.direction;

  // Get delta (scroll distance per page) from the layout
  var delta = manager.layout ? manager.layout.delta : 0;
  if (!delta || delta <= 0) {
    console.log('[EPUB_BRIDGE] ' + caller + ' snapToLastPage: delta=' + delta + ', cannot snap');
    return;
  }

  // Helper: perform the actual snap using page-count-based offset.
  // This avoids the scrollHeight inaccuracy with unloaded images.
  var snappedSize = null;
  function doSnap() {
    // A resize that left the strip's length alone has not moved its last
    // page.
    var size = axis === 'vertical' ? container.scrollHeight : container.scrollWidth;
    if (size === snappedSize) return;
    snappedSize = size;

    // Re-read scroll dimensions after images may have loaded
    var scrollDim, offsetDim, totalPages, offset;

    if (axis === 'vertical') {
      scrollDim = container.scrollHeight;
      offsetDim = container.offsetHeight;
      // A vertical page is one container height. layout.delta is that only
      // right after a section renders; epub.js then puts it back to the
      // column width, which is more than a page when the screen is sideways.
      totalPages = Math.ceil(scrollDim / offsetDim);
      // Use page-count-based offset: go to last page
      offset = (totalPages - 1) * offsetDim;
      // Sanity: clamp to maximum possible scroll
      var maxScroll = scrollDim - offsetDim;
      if (maxScroll < 0) maxScroll = 0;
      offset = Math.min(offset, maxScroll);
      if (offset < 0) offset = 0;
      console.log('[EPUB_BRIDGE] ' + caller + ' snapToLastPage vertical: ' +
        'scrollH=' + scrollDim + ' offsetH=' + offsetDim +
        ' totalPages=' + totalPages + ' offset=' + offset);
      container.scrollTo({ top: offset, left: 0, behavior: 'instant' });
    } else {
      // Horizontal axis
      scrollDim = container.scrollWidth;
      offsetDim = container.offsetWidth;
      totalPages = Math.ceil(scrollDim / delta);
      offset = (totalPages - 1) * delta;
      var maxScroll = scrollDim - offsetDim;
      if (maxScroll < 0) maxScroll = 0;
      offset = Math.min(offset, maxScroll);
      if (offset < 0) offset = 0;

      if (dir === 'rtl') {
        // RTL horizontal: scroll position is negative (or use default RTL scroll)
        console.log('[EPUB_BRIDGE] ' + caller + ' snapToLastPage horizontal RTL: ' +
          'scrollW=' + scrollDim + ' offsetW=' + offsetDim +
          ' delta=' + delta + ' totalPages=' + totalPages +
          ' offset=-' + offset);
        container.scrollTo({ top: 0, left: -offset, behavior: 'instant' });
      } else {
        console.log('[EPUB_BRIDGE] ' + caller + ' snapToLastPage horizontal LTR: ' +
          'scrollW=' + scrollDim + ' offsetW=' + offsetDim +
          ' delta=' + delta + ' totalPages=' + totalPages +
          ' offset=' + offset);
        container.scrollTo({ top: 0, left: offset, behavior: 'instant' });
      }
    }

    // Tell epub.js to re-check current position so it reports
    // the correct page/section after the scroll.
    rendition.reportLocation();
  }

  // The view can still grow after the snap (epub.js lays a section out
  // twice, and fonts or images arrive late), which moves its last page
  // further on: snap again on every resize until the reader moves on
  // (epub.js pinScroll()).
  function snap() {
    if (current()) manager.pinScroll(view, doSnap);
  }

  // Check if there are any images in the current view that haven't loaded yet.
  // If so, wait for them before snapping (their dimensions affect scroll size).
  var pendingImages = [];
  try {
    var iframes = container.querySelectorAll('iframe');
    for (var i = 0; i < iframes.length; i++) {
      var iDoc = iframes[i].contentDocument;
      if (!iDoc) continue;
      var imgs = iDoc.querySelectorAll('img, image, svg image');
      for (var j = 0; j < imgs.length; j++) {
        if (!imgs[j].complete) {
          pendingImages.push(imgs[j]);
        }
      }
    }
  } catch (e) {
    // Cross-origin or access errors — proceed without waiting
  }

  if (pendingImages.length > 0) {
    console.log('[EPUB_BRIDGE] ' + caller + ' snapToLastPage: waiting for ' +
      pendingImages.length + ' image(s) to load');
    var loaded = 0;
    var snapped = false;
    var timeout = null;
    function onImageReady() {
      loaded++;
      if (loaded >= pendingImages.length && !snapped) {
        snapped = true;
        if (timeout) clearTimeout(timeout);
        // Give one more frame for layout to settle after image load
        requestAnimationFrame(function () {
          setTimeout(snap, 0);
        });
      }
    }
    for (var k = 0; k < pendingImages.length; k++) {
      pendingImages[k].addEventListener('load', onImageReady);
      pendingImages[k].addEventListener('error', onImageReady);
    }
    // Safety timeout: don't wait forever (500ms max)
    timeout = setTimeout(function () {
      if (!snapped) {
        snapped = true;
        console.log('[EPUB_BRIDGE] ' + caller + ' snapToLastPage: image timeout, snapping anyway');
        snap();
      }
    }, 500);
  } else {
    // No pending images — snap immediately
    snap();
  }
}

/**
 * Snap to the nearest page boundary after navigating to a CFI or progress.
 * Without this, rendition.display(cfi) can leave the view between two pages,
 * causing a "cut in half" rendering artefact.
 */
function snapToNearestPage() {
  // Scroll view has no pages to snap to; display() already placed the target.
  if (_scrollView || !rendition || !rendition.manager) return;

  var manager = rendition.manager;
  var container = manager.container;
  var axis = manager.settings.axis;
  var dir = manager.settings.direction;

  // prev()/next() scroll by offsetHeight (vertical) or offsetWidth
  // (horizontal). rendition.display(cfi) places vertical pages by the page
  // height too (see moveTo() in epub.js), but horizontal ones by
  // layout.delta, so a horizontal offset is converted from delta-space to
  // offset-space to align with the boundaries page navigation uses.
  var step = (axis === 'vertical') ? container.offsetHeight : container.offsetWidth;
  var unit = (axis === 'vertical') ? step
      : (manager.layout ? manager.layout.delta : 0);

  if (!unit || unit <= 0 || !step || step <= 0) return;

  var currentScroll, pageIndex, snappedOffset, maxScroll;

  if (axis === 'vertical') {
    currentScroll = container.scrollTop;
    pageIndex = Math.round(currentScroll / unit);
    snappedOffset = pageIndex * step;
    maxScroll = container.scrollHeight - step;
    if (maxScroll < 0) maxScroll = 0;
    snappedOffset = Math.min(snappedOffset, maxScroll);
    if (snappedOffset < 0) snappedOffset = 0;
    container.scrollTo({ top: snappedOffset, left: 0, behavior: 'instant' });
  } else if (dir === 'rtl') {
    currentScroll = container.scrollLeft;
    pageIndex = Math.round(Math.abs(currentScroll) / unit);
    snappedOffset = -(pageIndex * step);
    maxScroll = container.scrollWidth - step;
    if (maxScroll < 0) maxScroll = 0;
    if (Math.abs(snappedOffset) > maxScroll) snappedOffset = -maxScroll;
    container.scrollTo({ top: 0, left: snappedOffset, behavior: 'instant' });
  } else {
    currentScroll = container.scrollLeft;
    pageIndex = Math.round(currentScroll / unit);
    snappedOffset = pageIndex * step;
    maxScroll = container.scrollWidth - step;
    if (maxScroll < 0) maxScroll = 0;
    snappedOffset = Math.min(snappedOffset, maxScroll);
    if (snappedOffset < 0) snappedOffset = 0;
    container.scrollTo({ top: 0, left: snappedOffset, behavior: 'instant' });
  }

  rendition.reportLocation();
}

// ── Helpers ───────────────────────────────────────────────────────────

function normalizedCoords(point, contents) {
  try {
    var iframe = contents.document.defaultView.frameElement;
    var iframeRect = iframe.getBoundingClientRect();
    // Normalize against the outer viewport (not the iframe), so coordinates
    // reflect the actual screen position. point.clientX/Y are relative to
    // the iframe viewport, so add the iframe's offset first.
    var outerW = window.innerWidth || iframeRect.width;
    var outerH = window.innerHeight || iframeRect.height;
    var x = (iframeRect.left + point.clientX) / outerW;
    var y = (iframeRect.top + point.clientY) / outerH;
    x = Math.max(0, Math.min(1, x));
    y = Math.max(0, Math.min(1, y));
    return { x: x, y: y };
  } catch (e) {
    return null;
  }
}

// ── Init signal ───────────────────────────────────────────────────────

window.flutter_inappwebview.callHandler('readyToLoad');
