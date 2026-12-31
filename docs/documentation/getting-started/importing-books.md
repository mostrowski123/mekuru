# Importing Books (EPUB and PDF)

Add your own EPUB and PDF books to your Mekuru library. EPUB is the usual file format for ebooks.

## Before you start

- EPUB files can be up to 400 MB.
- Mekuru can't open books locked with DRM (copy protection), or PDFs that need a password.
- Importing is free. You don't need Pro.

## Import an EPUB

1. Open the **Library** tab.
2. Tap **+**.
3. Tap **Import EPUB**.
4. Choose one or more `.epub` files.

The book appears in your library. Tap its cover to start reading.

Mekuru takes the title, author and cover from the book. Books written in tategaki (vertical writing) open in vertical text, and other books open in horizontal text. To change this for one book, use **Vertical Text** in the reader's settings. See [Display Settings](../reading/display-settings.md).

## Import a PDF

1. Open the **Library** tab.
2. Tap **+**.
3. Tap **Import PDF**.
4. Choose one or more `.pdf` files.

Mekuru keeps its own copy of the book, so you can move or delete the file afterwards. You read the book page by page, like manga.

PDFs you imported before Mekuru 1.86.5 can look blurry on a tablet or when you zoom in. To make one sharp, delete it from the library and import the file again.

- **PDFs made from text**, like most ebooks, work right away. You can tap their words, and pages stay sharp however far you zoom in.
- **Scanned PDFs** are pictures of pages. Mekuru saves them at up to 300 dpi, so they look as sharp as the scan itself. Mekuru tells you **This PDF looks like a scan**. You can still read the book, but you can't tap its words yet. OCR (reading the text in an image) can make them tappable. OCR is a Pro feature. Tap **Run OCR** to start, or **OK** to read without it. See [On-device OCR](../manga/on-device-ocr.md).

If the PDF has a table of contents, the reader shows a **Table of Contents** button (list icon) at the top. Tap a chapter to go to its page. PDFs you imported before Mekuru 1.82 don't have the button. Import the file again to get it.

## Open a file from another app

You can also start from the file, for example in your file manager, your browser's downloads or an email. This works for EPUB, PDF, CBZ, CBR, ZIP and RAR files.

- **On Android:** tap the file and choose **Mekuru**, or share it and choose **Mekuru**. You can share several files at once.
- **On iPhone and iPad:** share the file and choose **Mekuru**.

Mekuru adds the book to your library and opens it. If you open the same file again, Mekuru opens the book you already have. (A book you imported before Mekuru 1.82 is added a second time.) If you share several files, Mekuru adds them all and stays in the library.

## Import manga sold as EPUB

Some manga are sold as EPUB files where every page is one picture. Import them with **Import EPUB**, then convert them to manga so they open in the manga reader. See [Convert an image-only EPUB](importing-manga.md#convert-an-image-only-epub).

## Other ways to get books

- **Free books:** download graded readers and Aozora Bunko classics in the app. See [Free Books](free-books.md).
- **Book servers:** after you add a Komga or Kavita server, the **+** menu lists **Download from** followed by your server's name. Books from a server, PDFs included, arrive in your library like imported ones. See [Book Servers](../library/book-servers.md).

## After you import

Press and hold a book in the library to see its options. Every book has these:

- **Add to favorites** puts the book first in the library. See [Favorites](../library/collections.md#favorites).
- **Add to collection** puts the book in a folder. See [Collections & Folders](../library/collections.md).
- **Rename**, **Change Cover** and **Delete Book**.

An EPUB also has these:

- **Bookmarks** and **Highlights** (Highlights needs Pro). See [Bookmarks & Highlights](../reading/bookmarks-highlights.md).
- **Export as EPUB** saves a copy of the book with the furigana you choose. See [Furigana EPUB Export](../library/furigana-export.md).
- **Convert to manga** is for image-only EPUBs (see above).

A PDF also has these:

- **Recognize text** reads the text of scanned pages with OCR (Pro). See [On-device OCR](../manga/on-device-ocr.md).
- **Export as CBZ** saves the pages as a manga archive. See [Export manga as CBZ](importing-manga.md#export-manga-as-cbz).

## If something goes wrong

- **Large Book:** on a phone with 4 GB of memory or less, Mekuru warns you before it imports an EPUB over 200 MB. Very large books may not open on that phone. Tap **Import Anyway** to continue, or **Cancel**.
- **An import fails:** Mekuru names each file that failed. Check that the EPUB is under 400 MB and has no DRM, and that the PDF has no password.
- **This is a dictionary, not a book** or **This is a Mekuru backup, not a book:** the `.zip` file you opened is not a book. Import a dictionary in the Dictionary Manager (see [Import a Yomitan dictionary](dictionaries.md#import-a-yomitan-dictionary)). Restore a backup in **You › Settings › Backup & Restore**.

!!! note "On iPhone and iPad"
    Mekuru opens the Files picker. Choose files saved on your device, in iCloud Drive, or in any other place Files shows.

## Related pages

- [Importing Manga](importing-manga.md)
- [Free Books](free-books.md)
- [Book Servers](../library/book-servers.md)
- [Navigation & Gestures](../reading/navigation.md)
