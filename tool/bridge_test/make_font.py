# Writes square.ttf: every Japanese character is a box, one em wide and high,
# on lines as far apart as Meiryo's.
# harness.mjs sets the books in it, so that their pages end at the same
# characters on every machine: GitHub's runner has no Japanese font, and draws
# such a character narrower. Needs fontTools. Run it only to change the font;
# commit it with the script.
import pathlib

from fontTools.fontBuilder import FontBuilder
from fontTools.pens.ttGlyphPen import TTGlyphPen
from fontTools.ttLib.tables._c_m_a_p import CmapSubtable

EM, ASCENT, DESCENT = 1000, 1060, 440


def box():
    pen = TTGlyphPen(None)
    pen.moveTo((60, -60))
    for point in ((60, 820), (940, 820), (940, -60)):
        pen.lineTo(point)
    pen.closePath()
    return pen.glyph()


font = FontBuilder(EM, isTTF=True)
font.setupGlyphOrder(['.notdef', 'box'])
font.setupCharacterMap({})
# Format 13 names one glyph for a whole range.
ranges = [(0x3000, 0x30FF), (0x3400, 0x9FFF), (0xF900, 0xFAFF), (0xFF00, 0xFFEF)]
table = CmapSubtable.newSubtable(13)
table.platformID, table.platEncID, table.language = 3, 10, 0
table.cmap = {c: 'box' for first, last in ranges for c in range(first, last + 1)}
font.font['cmap'].tables = [table]
font.setupGlyf({'.notdef': box(), 'box': box()})
font.setupHorizontalMetrics({'.notdef': (EM, 60), 'box': (EM, 60)})
font.setupHorizontalHeader(ascent=ASCENT, descent=-DESCENT)
font.setupVerticalMetrics({'.notdef': (EM, 60), 'box': (EM, 60)})
font.setupVerticalHeader(ascent=EM // 2, descent=-EM // 2)
font.setupNameTable({'familyName': 'Square', 'styleName': 'Regular'})
font.setupOS2(sTypoAscender=ASCENT, sTypoDescender=-DESCENT, usWinAscent=ASCENT, usWinDescent=DESCENT)
font.setupPost()
font.font['head'].created = font.font['head'].modified = 0
font.font.recalcTimestamp = False
font.save(pathlib.Path(__file__).parent / 'square.ttf')
