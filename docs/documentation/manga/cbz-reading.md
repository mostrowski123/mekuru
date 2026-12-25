# Reading Manga

Read manga page by page, choose how pages are shown, and tap words to look them up.

## Before you start

- Import a manga first. See [Importing Manga](../getting-started/importing-manga.md).
- To tap words, the pages need text. Manga made with mokuro (a tool that adds OCR text to manga pages) already have it, and reading them is free. For other manga, Pro can add the text with [on-device OCR](on-device-ocr.md) or [remote OCR](cloud-ocr.md). OCR means reading the text in an image.

## Open a manga

1. Open the **Library** tab.
2. Tap the manga.

Mekuru opens it at the page where you stopped. PDFs open in the same reader.

## Turn pages

- Tap near the left or right edge of the screen.
- Or swipe left or right.

Tap the middle of the page to show or hide the controls.

Most Japanese manga read **Right to Left**, which is the default. The next page is then on the left: tap the left edge, or swipe from left to right. In a **Left to Right** manga it is the other way round.

## Jump to a page

1. Tap the middle of the page to show the controls.
2. Drag the slider at the bottom of the screen. It shows the page you are on and the total number of pages.

In a right-to-left manga the slider also runs from right to left.

A PDF with a table of contents also has a **Table of Contents** button (list icon) at the top. Tap a chapter to go to its page.

## Choose a view mode

1. Tap the middle of the page to show the controls.
2. Tap the gear icon (**Settings**) at the top of the screen.
3. Under **View Mode**, choose one:
    - **Single**: one page at a time.
    - **Spread**: two pages side by side, like an open book. The cover and wide two-page pictures are shown on their own.
    - **Scroll**: all pages in one long vertical strip. Scroll up and down to read. In this mode, tapping the page only shows or hides the controls.

![Manga reader with Quick Settings open](../screenshots/manga-reader-spread-settings.jpg)

This choice is saved for the manga you are reading. A manga where you have not picked one uses **View Mode** in **You › Settings › Reader Settings › Manga**.

## Change the reading direction

In Quick Settings, under **Only this book**, choose **Right to Left** or **Left to Right**.

This choice applies only to the manga you are reading. Until you choose, Mekuru uses the direction that the file gives. If the file gives none, Mekuru uses **Reading Direction** in **You › Settings › Reader Settings › Manga**.

## Zoom in

- Pinch with two fingers to zoom in, up to five times the page size.
- Drag with one finger to move around the page.
- Pinch again to zoom back out.

While you are zoomed in, tapping the edge does not turn the page. Drag past the edge of the page to go to the next one.

## Look up a word

On a page that has text, tap a word. The lookup sheet opens with the dictionary entries, and the word is highlighted on the page. If the word is in the lower half of the screen, the sheet opens at the top so it does not cover the word.

A page has text when:

- the manga was made with mokuro, or is a CBZ (a zip of comic page images) that includes mokuro text;
- the PDF was made from text, like most ebooks;
- you added the text with on-device OCR or remote OCR (Pro).

To fix a word that OCR read wrong, tap the word at the top of the sheet (it has a pencil icon), correct it, and confirm. Mekuru looks up the new word, and remembers your correction for this manga.

To learn more about the lookup sheet, see [Looking Up Words](../dictionary/lookups.md).

## Reader settings

Tap the gear icon at the top of the reader to open **Quick Settings**. It has two boxes.

**All books**

- The slider with the sun sets the screen brightness while you read. Tap the button next to the slider to **Follow system brightness** again.
- **Auto-Crop** (Pro): removes empty margins. See the next section.

**Only this book** (saved for this manga only)

- **View Mode**: **Single**, **Spread** or **Scroll**.
- **Reading Direction**: **Right to Left** or **Left to Right**.
- **Shift pairs by one page**: for a manga whose pages pair up wrongly in **Spread** view. It moves every pair by one page. You see it only in **Spread** view.

**All settings**, at the end of the sheet, opens **You › Settings › Reader Settings › Manga**. These settings apply to all your manga:

- **View Mode** and **Reading Direction**, under **Defaults**: for every manga that has no choice of its own.
- **Detect two-page spreads**: in **Spread** view, shows a wide page (one picture across two pages) on its own. It is on by default.
- **Background**: what you see around the page. Choose **Black** (the default), **Gray**, **White**, **Auto** (the color of the page's edge) or **Blur** (a blurred copy of the page). **Scroll** view has no background.
- **White Threshold** (Pro): for Auto-Crop. See the next section.
- **Page Turn Edge Zone**: how much of each side of the screen turns the page when you tap it, from 5% to 25%. The default is 15%. It does not change the EPUB reader, where the outer quarter of each side turns pages.
- **Custom OCR Server** (Pro): see [Custom OCR Server](custom-server.md).
- **Debug Word Overlay**: draws a box around every word Mekuru found on the page. Use it to check where the text is when a tap picks the wrong word.

The text size, transparency and translation of the lookup sheet are in **You › Settings › Reader Settings › Dictionary Popup**.

## Trim empty margins with Auto-Crop (Pro)

Auto-Crop cuts the empty white margins around each page, so the art fills more of the screen.

![The same manga page with Auto-Crop off and on](../assets/auto-crop-example.svg)

For example, most manga pages have a white border around the panels, often with the page number in it. A phone screen is narrower than a page, so Mekuru shrinks the whole page, border included, to fit. On the left, the border takes up space and the speech bubbles are small. With Auto-Crop on, Mekuru finds where the drawing starts on each side of the page and shows only the part inside the dashed line. On the right, the panels fill the width of the screen, and the text in the bubbles is bigger and easier to read. A page with a margin of a tenth of its width on each side shows about a quarter bigger.

- Mekuru measures every page on its own, so a page with wide margins loses more than a page with narrow ones. In **Spread** view, both pages keep the same top, bottom and inner edge, so they still line up.
- Page numbers and small specks in the margin are cut off with the margin. They do not stop the crop.
- Only white and near-white margins are cut. Black borders, colored backgrounds and art that runs to the edge of the page stay as they are.
- Your files do not change. Turn **Auto-Crop** off to see the whole pages again. Tapping words works the same either way.

To turn it on:

1. In the reader, tap the gear icon.
2. Under **All books**, turn on **Auto-Crop**.
3. The first time, Mekuru asks to scan every page of this manga. Tap **Continue** and wait. This can take a minute.

**Auto-Crop** is one switch for all your manga, but Mekuru scans each manga separately. When you open a manga it hasn't scanned yet, it asks to scan that one too. If you tap **Cancel**, the manga keeps its margins; it asks again the next time you open it.

If Auto-Crop cuts too much or too little:

1. Open **You › Settings › Reader Settings › Manga**.
2. Change **White Threshold**. It sets how light a mark must be to count as empty margin, from 200 to 255: at 255 only pure white counts, and lower values also count light gray. The default is 240.
    - If Auto-Crop leaves a border, for example on a scan with a gray tint or smudges near the edge, lower it to about 220.
    - If Auto-Crop cuts into pale art near the edge of the page, raise it.
3. Go back to the manga, open Quick Settings and tap **Re-run Auto-Crop**.

Without Pro, the **Auto-Crop** row shows **Unlock**, which opens the Pro screen.

## If something goes wrong

- **Tapping a word does nothing.** The page has no text yet. Add it with [on-device OCR](on-device-ocr.md) or [remote OCR](cloud-ocr.md).
- **In Spread view, the wrong pages are side by side.** Turn on **Shift pairs by one page** in Quick Settings.
- **Tapping the edge does not turn the page.** You are zoomed in, or the manga is in **Scroll** view. Pinch to zoom out, or scroll instead.
- **Page turns feel slow on an e-ink screen.** Turn off **Animations** in **You › Settings › Reader Settings › Both Readers**. Pages then change instantly.

!!! note "Android only"
    **Volume buttons turn pages** (in **You › Settings › Reader Settings › Both Readers**) lets you turn manga pages with the volume buttons. This feature is not available on iPhone and iPad.

## Related pages

- [Importing Manga](../getting-started/importing-manga.md)
- [On-device OCR](on-device-ocr.md)
- [Remote OCR (Pro)](cloud-ocr.md)
- [Looking Up Words](../dictionary/lookups.md)
- [App Settings](../settings/app-settings.md)
