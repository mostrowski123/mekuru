# Looking Up Words

Tap a word while you read to see what it means, or search your dictionaries in the app's **Dictionary** tab.

## Before you start

You need at least one dictionary. The quickest start is the starter pack. Tap **Get Dictionaries** on the empty library screen, or **Recommended starter pack** in the **Dictionary** tab. See [Setting Up Dictionaries](../getting-started/dictionaries.md).

## Look up a word while reading

1. Tap a word in the book. The lookup sheet opens, and the word is marked in the text.
2. To close the sheet, tap outside it.

The sheet opens at the bottom of the screen. If the word is in the lower half of the screen, the sheet opens at the top, so it does not cover the word.

The same sheet opens in the manga reader. There you tap text found by mokuro (a tool that adds OCR text to manga) or by on-device OCR. See [Reading Manga](../manga/cbz-reading.md) and [On-device OCR](../manga/on-device-ocr.md).

![Lookup sheet with a word and its definitions from two dictionaries](../screenshots/dictionary-lookup-grouped-results.jpg)

## What the lookup sheet shows

The sheet lists every word that matches. For each word you see:

- The word and its reading, with furigana (small kana) over the kanji.
- A frequency badge: **Very Common** (among the 5,000 most used words), **Common** (top 15,000), **Uncommon** (top 30,000) or **Rare**. It comes from a word frequency dictionary, such as the JPDB list in the starter pack. A word that no frequency dictionary lists has no badge.
- Part of speech tags, such as **Noun**, **Godan verb** or **Na-adjective**.
- Pitch accent diagrams, if you imported a dictionary with pitch accent data. Pitch accent is the pattern of high and low pitch in a word. Mekuru does not download a pitch accent dictionary for you, so import a Yomitan one yourself. See [Import a Yomitan dictionary](../getting-started/dictionaries.md#import-a-yomitan-dictionary).
- Definitions, grouped by dictionary. Each group is labeled with the dictionary's name. The groups follow your order in the Dictionary Manager.

Yomitan dictionaries (a common dictionary format) can bring their own layout. Jitendex, for example, shows example sentences. Dictionaries that include images show them too.

A kanji entry from KANJIDIC shows the kanji's Onyomi and Kunyomi readings.

When a word has long definitions, its header (the word, badge and buttons) stays at the top while you scroll.

To look up something you see in the sheet, tap a kanji in the word, or a Japanese word in a definition. Mekuru opens a dictionary search for it.

To change the text size in the sheet, go to **You › Settings › Reader Settings › Dictionary Popup** and use **Lookup Font Size**. It also sets the text size in the **Dictionary** tab.

## Conjugated words and compound words

Japanese has no spaces between words, so Mekuru works out where the word you tapped starts and ends.

- Conjugated words: tap 食べました and Mekuru looks up 食べる, the dictionary form.
- Compound words and set phrases: Mekuru checks whether the word you tapped is part of a longer entry in your dictionaries. If it is, the longest match comes first.

Only dictionaries that are turned on count.

## Switch between the Dictionary and Sentence tabs

When Mekuru knows the sentence around the word, the lookup sheet has two tabs:

- **Dictionary** shows the definitions.
- **Sentence** shows the whole sentence, with your word marked, and a translation. See [Sentence Translation](sentence-translation.md).

If **Sentence translation** in **You › Settings › Reader Settings › Dictionary Popup** is **Off**, the sheet shows only the definitions.

## Copy, save or send a word

Each word has these buttons:

- **Play word audio** (speaker icon) reads the word aloud. See [Hear a word](#hear-a-word).
- **Copy** copies the word.
- **Send to AnkiDroid** (lightning icon) makes an Anki card. The first time, it opens the Anki settings. A check mark means the word is already in your default deck. Press and hold the check mark to add the word again. See [Exporting to Anki](../vocabulary/anki-export.md).
- **Save to Vocabulary** saves the word, with the sentence you found it in, to the **Vocabulary** tab. A check mark means the word is already saved. See [Saving & Managing Words](../vocabulary/saving-words.md).

!!! note "On iPhone and iPad"
    The Anki button is called **Send to Anki**. It sends the card to AnkiMobile or, through AnkiConnect, to Anki on a computer. AnkiMobile cannot tell Mekuru which words you already have, so it shows no check mark.

## Hear a word

Tap **Play word audio** (speaker icon) next to a word. An AI voice reads it aloud.

- The first time, Mekuru downloads a word list (25.9 MB). After that, each word's sound downloads when you tap its speaker, so you need a connection.
- Once the word list is installed, words that have no audio show no speaker.
- To hear words without a connection, download the **Word audio offline pack** (2.4 GB) in **You › Settings › Downloads**.
- The pitch accents are Tokyo dialect. They can be wrong for rare words.

You can also put the audio on your Anki cards. See [Exporting to Anki](../vocabulary/anki-export.md).

## Add your own definition

If your dictionaries don't have a word, or you want to add something to an entry, write your own definition.

1. Under the results, tap **Add my definition**.
2. Check the **Word**, add a **Reading (optional)**, and type the **Definition**.
3. Tap **Save**.

Your definition then shows with the other results, under **My definitions**. To change it, tap **Edit my definition** (pencil icon) next to it. To remove it, tap **Delete** (trash icon).

## Search your dictionaries

1. Open the **Dictionary** tab at the bottom of the screen.
2. Type a word in the search box. You can use kanji, hiragana, katakana, romaji (like taberu) or English (like eat). Other forms of a word work too: 食べたい and tabetai both find 食べる.

The results update as you type. Exact matches come first, and common words come before rare ones.

You can also paste a phrase or a sentence. Quotes, brackets and punctuation around a word are ignored. If a Japanese sentence is not in your dictionaries as a whole, Mekuru lists its words in the order they appear.

When the search box is empty, your recent searches show under **Recent**. Tap one to search it again, or tap its **Remove** (X) button. Tap **Clear all** to delete the whole list.

If you search for a single kanji, its stroke order shows above the results. This needs **Kanji Stroke Order** from **You › Settings › Downloads**. Tap **Animate stroke order** to watch the strokes being drawn.

Two settings in **You › Settings** change the search:

- **Hide English Headwords** hides English words from the results, so that a search for an English word lists only Japanese ones. See below.
- **Auto-Focus Search** opens the keyboard when you open the **Dictionary** tab.

### Hide English Headwords

The headword is the word at the top of an entry. In an English-Japanese dictionary, the headwords are English. If you have one, a search for "dog" lists the English word **dog** above **犬**.

With **Hide English Headwords** on, the search lists only Japanese words. A search for "dog" shows **犬** first, and the English word is gone.

- It is off by default.
- It changes only the search in the **Dictionary** tab. Words you tap in a book or manga are never filtered.
- Japanese words written with English letters still show, such as **Ｔシャツ**, or **ＣＤ**, which is read シーディー.

## Find a kanji you can't type

Two buttons in the search box help you enter a kanji:

- **Search by radical** (部) opens a chart of kanji parts. Tap the parts you can see in the kanji. Mekuru lists the kanji that have all of them.
- **Draw a kanji** (pen icon) opens a drawing area. Write one kanji with your finger, in stroke order if you can. The first time, tap **Download** to get the handwriting model (about 20 MB).

Tap the kanji you want, and it goes into the search box.

## If something goes wrong

- **"Dictionary is still loading — try again in a moment."** Mekuru is still starting its word analyzer. Wait a few seconds and tap again.
- **"Dictionary failed to load. Restart the app to try again."** Close Mekuru completely and open it again.
- **"No dictionaries imported"** You have no dictionaries yet. Install the starter pack.
- **"Your dictionaries are turned off"** Turn on at least one dictionary in [Managing Dictionaries](management.md).
- **No word has a frequency badge.** You have no word frequency dictionary, or it is turned off. The starter pack includes one.
- **Tapping picks the wrong part of a word.** Try the **Enhanced Furigana Dictionary** in **You › Settings › Downloads**. It also improves word lookups.

## Related pages

- [Managing Dictionaries](management.md)
- [Sentence Translation](sentence-translation.md)
- [Saving & Managing Words](../vocabulary/saving-words.md)
- [Exporting to Anki](../vocabulary/anki-export.md)
