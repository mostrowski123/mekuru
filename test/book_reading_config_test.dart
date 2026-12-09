import 'package:flutter_test/flutter_test.dart';
import 'package:mekuru/features/reader/data/models/book_reading_config.dart';
import 'package:mekuru/features/reader/data/models/reader_settings.dart';

void main() {
  group('bookSupportsVerticalText', () {
    test('returns true for Japanese', () {
      expect(bookSupportsVerticalText('ja'), isTrue);
    });

    test('returns true for Chinese', () {
      expect(bookSupportsVerticalText('zh'), isTrue);
    });

    test('returns true for Korean', () {
      expect(bookSupportsVerticalText('ko'), isTrue);
    });

    test('returns true for null (legacy books)', () {
      expect(bookSupportsVerticalText(null), isTrue);
    });

    test('returns false for English', () {
      expect(bookSupportsVerticalText('en'), isFalse);
    });

    test('returns false for French', () {
      expect(bookSupportsVerticalText('fr'), isFalse);
    });

    test('returns false for German', () {
      expect(bookSupportsVerticalText('de'), isFalse);
    });

    test('returns false for Spanish', () {
      expect(bookSupportsVerticalText('es'), isFalse);
    });

    test('is case-insensitive', () {
      expect(bookSupportsVerticalText('JA'), isTrue);
      expect(bookSupportsVerticalText('Zh'), isTrue);
      expect(bookSupportsVerticalText('EN'), isFalse);
    });
  });

  group('bookIsNaturallyRtl', () {
    test('returns true for Japanese with no ppd', () {
      expect(bookIsNaturallyRtl(language: 'ja'), isTrue);
    });

    test('returns false for English with no ppd', () {
      expect(bookIsNaturallyRtl(language: 'en'), isFalse);
    });

    test('returns true for null language (legacy books)', () {
      expect(bookIsNaturallyRtl(), isTrue);
    });

    test('returns false for Chinese with no ppd', () {
      expect(bookIsNaturallyRtl(language: 'zh'), isFalse);
    });

    test('explicit rtl ppd overrides English language', () {
      expect(
        bookIsNaturallyRtl(language: 'en', pageProgressionDirection: 'rtl'),
        isTrue,
      );
    });

    test('explicit ltr ppd overrides Japanese language', () {
      expect(
        bookIsNaturallyRtl(language: 'ja', pageProgressionDirection: 'ltr'),
        isFalse,
      );
    });

    test('ignores unknown ppd values and falls back to language', () {
      expect(
        bookIsNaturallyRtl(language: 'ja', pageProgressionDirection: 'default'),
        isTrue,
      );
      expect(
        bookIsNaturallyRtl(language: 'en', pageProgressionDirection: 'default'),
        isFalse,
      );
    });
  });

  group('defaultReaderDirection', () {
    test('Japanese book defaults to RTL', () {
      expect(defaultReaderDirection(language: 'ja'), ReaderDirection.rtl);
    });

    test('English book defaults to LTR', () {
      expect(defaultReaderDirection(language: 'en'), ReaderDirection.ltr);
    });

    test('null language defaults to RTL (legacy assumed Japanese)', () {
      expect(defaultReaderDirection(), ReaderDirection.rtl);
    });

    test('ppd overrides language default', () {
      expect(
        defaultReaderDirection(language: 'en', pageProgressionDirection: 'rtl'),
        ReaderDirection.rtl,
      );
      expect(
        defaultReaderDirection(language: 'ja', pageProgressionDirection: 'ltr'),
        ReaderDirection.ltr,
      );
    });
  });

  group('defaultVerticalText', () {
    test('Japanese book defaults to true (fallback heuristic)', () {
      expect(defaultVerticalText(language: 'ja'), isTrue);
    });

    test('English book defaults to false', () {
      expect(defaultVerticalText(language: 'en'), isFalse);
    });

    test('null language defaults to true (legacy assumed Japanese)', () {
      expect(defaultVerticalText(), isTrue);
    });

    test('Japanese book with explicit ltr ppd defaults to false', () {
      expect(
        defaultVerticalText(language: 'ja', pageProgressionDirection: 'ltr'),
        isFalse,
      );
    });

    test('Chinese book without rtl ppd defaults to false', () {
      // Chinese supports vertical text but is not naturally RTL by our logic
      expect(defaultVerticalText(language: 'zh'), isFalse);
    });

    test('Chinese book with rtl ppd defaults to true', () {
      expect(
        defaultVerticalText(language: 'zh', pageProgressionDirection: 'rtl'),
        isTrue,
      );
    });

    test(
      'English book with rtl ppd still returns false (no vertical support)',
      () {
        // English doesn't support vertical text even if ppd is rtl
        expect(
          defaultVerticalText(language: 'en', pageProgressionDirection: 'rtl'),
          isFalse,
        );
      },
    );

    group('primaryWritingMode takes priority over ppd', () {
      test('vertical-rl writing mode enables vertical text', () {
        expect(
          defaultVerticalText(
            language: 'ja',
            pageProgressionDirection: 'ltr',
            primaryWritingMode: 'vertical-rl',
          ),
          isTrue,
        );
      });

      test(
        'horizontal-tb writing mode disables vertical text despite rtl ppd',
        () {
          expect(
            defaultVerticalText(
              language: 'ja',
              pageProgressionDirection: 'rtl',
              primaryWritingMode: 'horizontal-tb',
            ),
            isFalse,
          );
        },
      );

      test('horizontal-tb for Japanese book with no ppd', () {
        expect(
          defaultVerticalText(
            language: 'ja',
            primaryWritingMode: 'horizontal-tb',
          ),
          isFalse,
        );
      });

      test('vertical-rl for Chinese book with no ppd', () {
        expect(
          defaultVerticalText(
            language: 'zh',
            primaryWritingMode: 'vertical-rl',
          ),
          isTrue,
        );
      });

      test('writing mode ignored for non-CJK language', () {
        expect(
          defaultVerticalText(
            language: 'en',
            primaryWritingMode: 'vertical-rl',
          ),
          isFalse,
        );
      });
    });

    group('hasVerticalCss sniff (no primary-writing-mode meta)', () {
      test(
        'Japanese book with no ppd and no vertical CSS defaults to false',
        () {
          // The Calibre-conversion case: horizontally-authored ja EPUB with
          // no page-progression-direction and no vertical stylesheet.
          expect(
            defaultVerticalText(language: 'ja', hasVerticalCss: false),
            isFalse,
          );
        },
      );

      test('Japanese book with vertical CSS defaults to true', () {
        expect(
          defaultVerticalText(language: 'ja', hasVerticalCss: true),
          isTrue,
        );
      });

      test(
        'explicit rtl ppd keeps vertical default despite no vertical CSS',
        () {
          expect(
            defaultVerticalText(
              language: 'ja',
              pageProgressionDirection: 'rtl',
              hasVerticalCss: false,
            ),
            isTrue,
          );
        },
      );

      test('unknown sniff keeps legacy vertical default for Japanese', () {
        expect(
          defaultVerticalText(language: 'ja', hasVerticalCss: null),
          isTrue,
        );
      });

      test('primaryWritingMode wins over sniff result', () {
        expect(
          defaultVerticalText(
            language: 'ja',
            primaryWritingMode: 'horizontal-tb',
            hasVerticalCss: true,
          ),
          isFalse,
        );
      });

      test('vertical CSS ignored for non-CJK language', () {
        expect(
          defaultVerticalText(language: 'en', hasVerticalCss: true),
          isFalse,
        );
      });

      test('vertical CSS enables vertical for Chinese with no ppd', () {
        expect(
          defaultVerticalText(language: 'zh', hasVerticalCss: true),
          isTrue,
        );
      });

      test('null language with no vertical CSS defaults to false', () {
        // A freshly-imported book always has a sniff result; even when the
        // OPF lacks dc:language, a sniffed "no vertical CSS" wins over the
        // assumed-Japanese fallback.
        expect(defaultVerticalText(hasVerticalCss: false), isFalse);
      });
    });
  });

  group('bookStyledVertical', () {
    test('vertical CSS is vertical styling', () {
      expect(bookStyledVertical(language: 'ja', hasVerticalCss: true), isTrue);
    });

    test('an rtl spine without vertical CSS is not vertical styling', () {
      // Such a book opens with vertical text on (defaultVerticalText), and
      // the reader turns it vertical.
      expect(
        bookStyledVertical(
          language: 'ja',
          pageProgressionDirection: 'rtl',
          hasVerticalCss: false,
        ),
        isFalse,
      );
      expect(
        defaultVerticalText(
          language: 'ja',
          pageProgressionDirection: 'rtl',
          hasVerticalCss: false,
        ),
        isTrue,
      );
    });

    test('writing-mode metadata decides over the sniff', () {
      expect(
        bookStyledVertical(
          language: 'ja',
          primaryWritingMode: 'horizontal-lr',
          hasVerticalCss: true,
        ),
        isFalse,
      );
      expect(
        bookStyledVertical(
          language: 'ja',
          primaryWritingMode: 'vertical-rl',
          hasVerticalCss: false,
        ),
        isTrue,
      );
    });

    test('a book imported before sniffing keeps the old heuristic', () {
      expect(bookStyledVertical(language: 'ja'), isTrue);
      expect(bookStyledVertical(language: 'zh'), isFalse);
    });

    test('never for a language without vertical text', () {
      expect(
        bookStyledVertical(language: 'en', primaryWritingMode: 'vertical-rl'),
        isFalse,
      );
    });
  });

  group('writingModeOverride', () {
    test('vertical text off forces horizontal text', () {
      for (final styled in [true, false]) {
        expect(
          writingModeOverride(verticalText: false, styledVertical: styled),
          WritingModeOverride.horizontal,
        );
      }
    });

    test('vertical text on turns a book made horizontal vertical', () {
      expect(
        writingModeOverride(verticalText: true, styledVertical: false),
        WritingModeOverride.vertical,
      );
    });

    test("vertical text on keeps a vertical book's own writing mode", () {
      expect(
        writingModeOverride(verticalText: true, styledVertical: true),
        isNull,
      );
    });

    test('carries the CSS writing-mode value', () {
      expect(WritingModeOverride.horizontal.css, 'horizontal-tb');
      expect(WritingModeOverride.vertical.css, 'vertical-rl');
    });
  });
}
