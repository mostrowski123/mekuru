# App Settings

Change how Mekuru looks and works: language, theme, reader defaults, dictionaries, Anki, downloads, backups and Pro.

![The You tab with Free books, Reading stats and Settings](../screenshots/you-hub.jpg)

## Open Settings

1. Tap the **You** tab.
2. Tap **Settings**.

The **You** tab also has **Free books** and **Reading stats**. See [Free Books](../getting-started/free-books.md) and [Reading Stats](../stats/reading-stats.md).

If you hid the **You** tab, tap the **Settings** tab instead. With both of them hidden, tap the gear at the top of the **Library**.

The sections below follow the order of the **Settings** screen.

## Find a setting

Type in the **Search settings** field at the top of the screen. You can type the name of a setting, one of its choices (**sepia**), or a word from its description (**deck**). Each result shows where the setting is.

Tap a result to go to it. Mekuru opens the right page, scrolls to the setting and highlights it for a moment.

The search looks through **Settings**, the four **Reader Settings** pages, **Downloads** and **Backup & Restore**. It works in every language Mekuru has. If nothing matches in the language you use, it looks in the others too, so you can type **font** while Mekuru is in Japanese.

Settings that are only in the reader's quick settings, such as brightness, are not in the search. See [Display Settings](../reading/display-settings.md).

## Reading

- **Reader Settings**: the settings for every book, on four pages: **EPUB**, **Manga**, **Dictionary Popup** and **Both Readers**. With Pro, the **Manga** page also has **Custom OCR Server**. See [Display Settings](../reading/display-settings.md#reader-settings).
- **Pro**: opens the Mekuru Pro screen. See [Pro](#pro).

### Pro

Pro is a one-time purchase. It unlocks:

- **Auto-Crop**: trims the empty white margins around manga pages, so the art fills more of the screen. See [Reading Manga](../manga/cbz-reading.md#trim-empty-margins-with-auto-crop-pro).
- **Book Highlights**: save and review highlighted passages in EPUB books.
- **On-device OCR**: reads the text in manga pages on your device, offline. OCR means reading the text in an image.
- **Custom OCR Server**: remote manga OCR with your own server.

To buy Pro, tap **Unlock Pro**. The button shows the price. You pay through Google Play on Android and through the App Store on iPhone and iPad. There is no Mekuru account and no sign-in.

When Pro is active, the **Pro** row and its screen say **You have Mekuru Pro**.

To get Pro back after you reinstall Mekuru or move to a new phone, open the Pro screen and tap **Restore Purchase**. Mekuru asks the store for your purchase, so use the same Google or Apple account you bought it with. A purchase on Google Play does not unlock Pro on iPhone or iPad, or the other way round.

The OCR settings are in three places:

- the OCR models, in **Downloads**;
- **Custom OCR Server**, in **Reader Settings › Manga**;
- **Test device speed**, on the Pro screen and in **Downloads** (Android only).

See [On-device OCR](../manga/on-device-ocr.md) and [Remote OCR (Pro)](../manga/cloud-ocr.md).

## Dictionary

- **Manage Dictionaries**: import, reorder, turn on or off, and delete dictionaries. See [Managing Dictionaries](../dictionary/management.md).
- **Downloads**: installs and removes extra data. See [Downloads](#downloads).
- **Hide English Headwords**: hides the English words of an English-Japanese dictionary from the **Dictionary** tab search, so that searching for "dog" lists 犬 and not **dog**. See [Looking Up Words](../dictionary/lookups.md#hide-english-headwords).
- **Auto-Focus Search**: opens the keyboard when you switch to the **Dictionary** tab.

### Downloads

The **Downloads** screen has:

- **Dictionaries**: the starter pack (Jitendex and word frequency), **KANJIDIC** and **More Dictionaries**.
- **Assets**: **Kanji Stroke Order**, **Handwriting Recognition**, **Word Frequency**, the **Enhanced Furigana Dictionary**, **Word audio** and the **Word audio offline pack**.
- **Japanese translation** and **High-quality translation (Gemma 4)**, the translation models. Android only.
- **Japanese manga OCR — manga-ocr**: the manga OCR model pack.
- **Scanned-book reader — NDLOCR-Lite**: the NDL text model for scanned free books and the PDFs you import.

See [Downloads](../getting-started/downloadable-data.md).

## Connected apps

- **AnkiDroid Integration** on Android, or **Anki Integration** on iPhone and iPad: choose how the words you send to Anki become cards. See [Exporting to Anki](../vocabulary/anki-export.md).
- **WaniKani**: link your WaniKani account to hide furigana (small kana over kanji that show the reading) for kanji you have already learned. Once linked, the row shows **Linked as** and your user name. See [Furigana](../reading/furigana.md).
- **Book servers**: connect to your own Komga or Kavita server, browse and download its books, and keep your reading progress in sync. See [Book Servers](../library/book-servers.md).

## Appearance

- **Theme**: **Light**, **Dark** or **System default**.
- **Pure black dark theme**: makes the background black in dark mode and on the reader's dark pages. It is made for AMOLED screens.
- **Color Theme**: the app's accent color. **Mekuru Red** is the default. Others include **Indigo**, **Teal** and **Blue**.
- **Library columns**: how many columns of covers the **Library** tab shows. **Auto** is the default: 3 columns on Android, and a number that fits your screen on iPhone and iPad. You can also choose **2** to **6**. The books inside a collection use the same number.

## General

- **App Language**: the language of Mekuru's menus. Choose **System default**, **English**, **日本語**, **Español**, **Bahasa Indonesia**, **Русский** or **简体中文**. Sentence translations in the lookup sheet use this language too (English when Mekuru is in Japanese). If your phone uses another language, Mekuru uses English.
- **Startup Screen**: what Mekuru shows when it starts: **Last Read Book**, or any tab in the navigation bar.
- **Navigation bar**: the tabs at the bottom of the screen. Turn a tab on or off with its switch, and drag the handle to change the order. Up to 5 tabs fit. **Library** is always there.
    - Tabs you can add: **Recent** (every book you have opened, newest first), **Stats**, **Free books** and **Settings**.
    - A hidden tab's page opens from [Hidden tabs](#hidden-tabs). **Reading stats** and **Free books** are listed there only when the **You** tab is hidden too.
    - With only **Library** left, the bar disappears.
- **Backup & Restore**: makes two kinds of backup: a small reading data backup (`.mekuru`) and a full backup (`.zip`) of your whole library. See [Backup & Restore](backup-restore.md).
- **Low RAM mode** (Android only): makes Mekuru use less memory. See [Low RAM mode](#low-ram-mode).

### Low RAM mode

Low RAM mode is for e-ink readers and Android devices with 4 GB of memory or less. On such a device, Android is then less likely to close Mekuru when you switch apps. Mekuru may ask you to turn it on.

While it is on, these are turned off:

- sentence translation;
- on-device and remote OCR;
- the **Enhanced Furigana Dictionary**;
- animations.

Turn Low RAM mode off to use them again.

## Hidden tabs

Shown only when a page has no tab in the navigation bar. Tap a page to open it. See **Navigation bar** under [General](#general).

## About & Feedback

- **Send Feedback**: send a bug report or an idea from inside the app. Only **Message** is required. **Name** and **Email** are optional.
- **Rate Mekuru**: opens Mekuru's page in Google Play or the App Store, where you can leave a review.
- **Documentation**: opens this guide.
- **About Mekuru**: the app version, the **Privacy Policy**, and **Attributions**, which lists data sources, licenses and credits.

## Related pages

- [Display Settings](../reading/display-settings.md)
- [Downloads](../getting-started/downloadable-data.md)
- [Backup & Restore](backup-restore.md)
- [On-device OCR](../manga/on-device-ocr.md)
