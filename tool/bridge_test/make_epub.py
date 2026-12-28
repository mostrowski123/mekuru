# Writes the fixtures run.mjs loads. book.epub: two vertical-rl Japanese
# chapters (the first two pages long at run.mjs's viewport, with one
# authored ruby), and a nav. bad_href.epub: three chapters whose links
# carry a '%' that does not decode, see bad_href_entries. The others are
# variants of book.epub, each described where it is built. Entries carry a
# fixed date, so a rerun writes the same bytes. Run it only to change a
# fixture; commit it with the script.
import base64
import pathlib
import zipfile
from urllib.parse import quote

here = pathlib.Path(__file__).parent
para = ('吾輩は猫である。名前はまだ無い。どこで生れたかとんと見当がつかぬ。'
        '何でも薄暗いじめじめした所でニャーニャー泣いていた事だけは記憶している。') * 4


VERTICAL = '<style>html{writing-mode:vertical-rl;-webkit-writing-mode:vertical-rl;}</style>'


def chapter(title, n, ruby=False, style=VERTICAL, root='xml:lang="ja"', text=para):
    body = ''.join(f'<p>{text}</p>' for _ in range(n))
    if ruby:
        body = '<p><ruby>漢字<rt>かんじ</rt></ruby>を読む。</p>' + body
    return f'''<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml" {root}><head><title>{title}</title>
{style}</head>
<body><h1>{title}</h1>{body}</body></html>'''


opf = '''<?xml version="1.0" encoding="UTF-8"?>
<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="id" xml:lang="ja">
<metadata xmlns:dc="http://purl.org/dc/elements/1.1/"><dc:identifier id="id">bridge-test-1</dc:identifier>
<dc:title>試験</dc:title><dc:language>ja</dc:language><meta property="dcterms:modified">2026-01-01T00:00:00Z</meta></metadata>
<manifest><item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>
<item id="c1" href="c1.xhtml" media-type="application/xhtml+xml"/>
<item id="c2" href="c2.xhtml" media-type="application/xhtml+xml"/></manifest>
<spine page-progression-direction="rtl"><itemref idref="c1"/><itemref idref="c2"/></spine></package>'''

nav = '''<?xml version="1.0" encoding="UTF-8"?>
<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops"><head><title>目次</title></head>
<body><nav epub:type="toc"><ol><li><a href="c1.xhtml">第一章</a></li><li><a href="c2.xhtml">第二章</a></li></ol></nav></body></html>'''

container = '''<?xml version="1.0"?>
<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">
<rootfiles><rootfile full-path="OEBPS/content.opf" media-type="application/oebps-package+xml"/></rootfiles></container>'''

entries = [
    ('mimetype', 'application/epub+zip', zipfile.ZIP_STORED),  # stored, first
    ('META-INF/container.xml', container, zipfile.ZIP_DEFLATED),
    ('OEBPS/content.opf', opf, zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
    ('OEBPS/c1.xhtml', chapter('第一章', 6, ruby=True), zipfile.ZIP_DEFLATED),
    ('OEBPS/c2.xhtml', chapter('第二章', 2), zipfile.ZIP_DEFLATED),
]

# bad_href.epub. The zip entries are named with the links' literal text:
# 'c%FF.xhtml' escapes a byte that is not UTF-8, '100%.xhtml' has a '%'
# that starts no escape, and chapter two's picture is 'i%FF.png'. The nav
# links chapter two with a fragment after the bad escape.
bad_opf = opf.replace('bridge-test-1', 'bridge-test-2').replace(
    '<item id="c2" href="c2.xhtml" media-type="application/xhtml+xml"/>',
    '<item id="c2" href="c%FF.xhtml" media-type="application/xhtml+xml"/>'
    '<item id="c3" href="100%.xhtml" media-type="application/xhtml+xml"/>'
    '<item id="i" href="i%FF.png" media-type="image/png"/>',
).replace('<itemref idref="c2"/>', '<itemref idref="c2"/><itemref idref="c3"/>')
bad_nav = nav.replace(
    '<a href="c2.xhtml">第二章</a></li>',
    '<a href="c%FF.xhtml#top">第二章</a></li><li><a href="100%.xhtml">第三章</a></li>',
)
png = base64.b64decode('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==')
bad_href_entries = entries[:2] + [
    ('OEBPS/content.opf', bad_opf, zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', bad_nav, zipfile.ZIP_DEFLATED),
    ('OEBPS/c1.xhtml', chapter('第一章', 1), zipfile.ZIP_DEFLATED),
    ('OEBPS/c%FF.xhtml', chapter('第二章', 2).replace(
        '<h1>', '<h1 id="top"><img src="i%FF.png" alt=""/>'), zipfile.ZIP_DEFLATED),
    ('OEBPS/100%.xhtml', chapter('第三章', 1), zipfile.ZIP_DEFLATED),
    ('OEBPS/i%FF.png', png, zipfile.ZIP_STORED),
]

# horizontal_rtl.epub: book.epub's pages run right to left (the spine says
# rtl) but its text is horizontal, as no stylesheet makes it vertical.
# arabic_rtl.epub: the same, in Arabic, which its markup makes right to left.
horizontal_rtl_entries = entries[:2] + [
    ('OEBPS/content.opf', opf.replace('bridge-test-1', 'bridge-test-3'), zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
    ('OEBPS/c1.xhtml', chapter('第一章', 6, style=''), zipfile.ZIP_DEFLATED),
    ('OEBPS/c2.xhtml', chapter('第二章', 2, style=''), zipfile.ZIP_DEFLATED),
]
arabic = 'هذه فقرة قصيرة باللغة العربية تتكرر حتى تملأ الصفحة. ' * 6 + 'النهاية.'
arabic_root = 'dir="rtl" xml:lang="ar" lang="ar"'
arabic_entries = entries[:2] + [
    ('OEBPS/content.opf', opf.replace('bridge-test-1', 'bridge-test-4')
     .replace('<dc:language>ja</dc:language>', '<dc:language>ar</dc:language>'), zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
    ('OEBPS/c1.xhtml', chapter('الفصل الأول', 6, style='', root=arabic_root, text=arabic), zipfile.ZIP_DEFLATED),
    ('OEBPS/c2.xhtml', chapter('الفصل الثاني', 2, style='', root=arabic_root, text=arabic), zipfile.ZIP_DEFLATED),
]

# japanese_name.epub: book.epub with chapter one's file named in Japanese, as
# the manifest and the nav write it. Chapter two links to it as written and
# percent-encoded.
first = '第一章.xhtml'
japanese_name_entries = entries[:2] + [
    ('OEBPS/content.opf', opf.replace('bridge-test-1', 'bridge-test-5')
     .replace('href="c1.xhtml"', f'href="{first}"'), zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', nav.replace('href="c1.xhtml"', f'href="{first}"'), zipfile.ZIP_DEFLATED),
    (f'OEBPS/{first}', chapter('第一章', 6), zipfile.ZIP_DEFLATED),
    ('OEBPS/c2.xhtml', chapter('第二章', 2).replace(
        '<h1>', f'<p><a id="raw" href="{first}">一</a> <a id="encoded" href="{quote(first)}">一</a></p><h1>'),
     zipfile.ZIP_DEFLATED),
]

# small_kana.epub: book.epub with chapter one opening on the book's own
# furigana in full-size kana: 合宿 kanji by kanji as がつ and しゆく, 規約 as
# きやく, whose や is really full size, and 結婚 as けつ and こん, whose こん
# has no kana that could be small.
small_kana_entries = entries[:2] + [
    ('OEBPS/content.opf', opf.replace('bridge-test-1', 'bridge-test-6'), zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
    ('OEBPS/c1.xhtml', chapter('第一章', 2).replace(
        '<h1>', '<p><ruby>合<rt>がつ</rt></ruby><ruby>宿<rt>しゆく</rt></ruby>に行く。'
        '<ruby>規約<rt>きやく</rt></ruby>を読む。'
        '<ruby>結<rt>けつ</rt></ruby><ruby>婚<rt>こん</rt></ruby>する。</p><h1>'), zipfile.ZIP_DEFLATED),
    ('OEBPS/c2.xhtml', chapter('第二章', 2), zipfile.ZIP_DEFLATED),
]

# fixed_layout.epub: horizontal_rtl.epub's chapters as fixed-layout
# (pre-paginated) pages, which keep their horizontal text when the reader
# turns a horizontally made book vertical.
viewport = '<meta name="viewport" content="width=600, height=800"/>'
fixed_layout_entries = entries[:2] + [
    ('OEBPS/content.opf', opf.replace('bridge-test-1', 'bridge-test-7').replace(
        '</meta></metadata>',
        '</meta><meta property="rendition:layout">pre-paginated</meta></metadata>'), zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
    ('OEBPS/c1.xhtml', chapter('第一章', 1, style=viewport), zipfile.ZIP_DEFLATED),
    ('OEBPS/c2.xhtml', chapter('第二章', 1, style=viewport), zipfile.ZIP_DEFLATED),
]

# calibre_en.epub: a Japanese book as Calibre converts one that names no
# language. EPUB 2, the package file at the zip's root, an NCX and no nav,
# English as its language, no language on its pages and no direction on its
# spine. Nothing styles it vertical.
calibre_opf = '''<?xml version='1.0' encoding='utf-8'?>
<package xmlns="http://www.idpf.org/2007/opf" version="2.0" unique-identifier="uuid_id">
<metadata xmlns:opf="http://www.idpf.org/2007/opf" xmlns:dc="http://purl.org/dc/elements/1.1/">
<dc:title>試験</dc:title><dc:language>en</dc:language>
<dc:identifier id="uuid_id" opf:scheme="uuid">bridge-test-8</dc:identifier></metadata>
<manifest><item id="html" href="index.html" media-type="application/xhtml+xml"/>
<item id="html1" href="index_split_001.html" media-type="application/xhtml+xml"/>
<item id="css" href="stylesheet.css" media-type="text/css"/>
<item id="ncx" href="toc.ncx" media-type="application/x-dtbncx+xml"/></manifest>
<spine toc="ncx"><itemref idref="html"/><itemref idref="html1"/></spine></package>'''
calibre_ncx = '''<?xml version='1.0' encoding='utf-8'?>
<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1" xml:lang="en">
<head><meta name="dtb:uid" content="bridge-test-8"/></head><docTitle><text>試験</text></docTitle>
<navMap><navPoint id="n1" playOrder="1"><navLabel><text>Start</text></navLabel>
<content src="index.html"/></navPoint></navMap></ncx>'''
calibre_css = '''.calibre { display: block; font-size: 1em; padding-left: 0; padding-right: 0; margin: 0 5pt; }
.calibre1 { display: block; margin: 1em 0; }
'''


def calibre_page(n):
    body = ''.join(f'<p class="calibre1">{para}</p>' for _ in range(n))
    return f'''<?xml version='1.0' encoding='utf-8'?>
<html xmlns="http://www.w3.org/1999/xhtml"><head><title>試験</title>
<link rel="stylesheet" type="text/css" href="stylesheet.css"/></head>
<body class="calibre">{body}</body></html>'''


calibre_entries = [
    entries[0],
    ('META-INF/container.xml', container.replace('OEBPS/content.opf', 'content.opf'), zipfile.ZIP_DEFLATED),
    ('content.opf', calibre_opf, zipfile.ZIP_DEFLATED),
    ('toc.ncx', calibre_ncx, zipfile.ZIP_DEFLATED),
    ('stylesheet.css', calibre_css, zipfile.ZIP_DEFLATED),
    ('index.html', calibre_page(6), zipfile.ZIP_DEFLATED),
    ('index_split_001.html', calibre_page(2), zipfile.ZIP_DEFLATED),
]

# nav_subfolder.epub: book.epub with its nav and chapters in a folder below
# the package file. The nav's links are relative to the nav, so they are not
# what the manifest calls the chapters. ncx_subfolder.epub: the same with an
# NCX in that folder and no nav, as an EPUB 2 has.
subfolder_opf = opf.replace('bridge-test-1', 'bridge-test-9')
for name in ['nav', 'c1', 'c2']:
    subfolder_opf = subfolder_opf.replace(f'href="{name}.xhtml"', f'href="xhtml/{name}.xhtml"')
subfolder_chapters = [
    ('OEBPS/xhtml/c1.xhtml', chapter('第一章', 6), zipfile.ZIP_DEFLATED),
    ('OEBPS/xhtml/c2.xhtml', chapter('第二章', 2), zipfile.ZIP_DEFLATED),
]
nav_subfolder_entries = entries[:2] + [
    ('OEBPS/content.opf', subfolder_opf, zipfile.ZIP_DEFLATED),
    ('OEBPS/xhtml/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
] + subfolder_chapters
ncx = '''<?xml version="1.0" encoding="UTF-8"?>
<ncx xmlns="http://www.daisy.org/z3986/2005/ncx/" version="2005-1">
<head><meta name="dtb:uid" content="bridge-test-10"/></head><docTitle><text>試験</text></docTitle><navMap>
<navPoint id="n1" playOrder="1"><navLabel><text>第一章</text></navLabel><content src="c1.xhtml"/></navPoint>
<navPoint id="n2" playOrder="2"><navLabel><text>第二章</text></navLabel><content src="c2.xhtml"/></navPoint>
</navMap></ncx>'''
ncx_subfolder_entries = entries[:2] + [
    ('OEBPS/content.opf', subfolder_opf.replace('bridge-test-9', 'bridge-test-10').replace(
        '<item id="nav" href="xhtml/nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>',
        '<item id="ncx" href="xhtml/toc.ncx" media-type="application/x-dtbncx+xml"/>').replace(
        '<spine ', '<spine toc="ncx" '), zipfile.ZIP_DEFLATED),
    ('OEBPS/xhtml/toc.ncx', ncx, zipfile.ZIP_DEFLATED),
] + subfolder_chapters

# root_box.epub: book.epub with margins and a height limit on each chapter's
# root, as the IDPF's Kusamakura sample has, and a width limit, as that
# sample's stylesheet for horizontal text has.
ROOT_BOX = VERTICAL + ('<style>html{margin:auto 1em;padding:1em 0;max-height:28em;max-width:12em;'
                       'font-size:14pt;}</style>')
root_box_entries = entries[:2] + [
    ('OEBPS/content.opf', opf.replace('bridge-test-1', 'bridge-test-11'), zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
    ('OEBPS/c1.xhtml', chapter('第一章', 6, style=ROOT_BOX), zipfile.ZIP_DEFLATED),
    ('OEBPS/c2.xhtml', chapter('第二章', 2, style=ROOT_BOX), zipfile.ZIP_DEFLATED),
]

# float_page.epub: book.epub with chapter one a heading and then a floated
# picture too large for the rest of the page, in vertical text and in
# horizontal, with a line of text after it, as the portrait on the cover of
# the IDPF's Kusamakura sample is. The page break moves the picture to a
# page of its own while the text stays on the first.
float_page_entries = entries[:2] + [
    ('OEBPS/content.opf', opf.replace('bridge-test-1', 'bridge-test-12'), zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
    ('OEBPS/c1.xhtml', chapter('第一章', 0).replace(
        '</h1>', '</h1><div><img style="float:left;width:300px;height:700px" src="i.png" alt=""/>'
        '<p>短い文。</p></div>'), zipfile.ZIP_DEFLATED),
    ('OEBPS/c2.xhtml', chapter('第二章', 2), zipfile.ZIP_DEFLATED),
    ('OEBPS/i.png', png, zipfile.ZIP_STORED),
]

# pictures.epub: five chapters, each a picture and nothing else, so epub.js
# has no text to count the book by. short_text.epub: the third is a short text,
# which is too little: one location, so no share of the book.
PICTURE = '<img src="i.png" alt=""/>'


def picture_book(number, text):
    chapters = range(1, 6)
    manifest = ''.join(f'<item id="c{i}" href="c{i}.xhtml" media-type="application/xhtml+xml"/>' for i in chapters)
    book = opf.replace('bridge-test-1', f'bridge-test-{number}')
    book = book[:book.index('<item id="c1"')] + manifest + (
        '<item id="i" href="i.png" media-type="image/png"/></manifest>'
        '<spine page-progression-direction="rtl">' + ''.join(f'<itemref idref="c{i}"/>' for i in chapters)
        + '</spine></package>')
    return entries[:2] + [
        ('OEBPS/content.opf', book, zipfile.ZIP_DEFLATED),
        ('OEBPS/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
    ] + [
        (f'OEBPS/c{i}.xhtml', chapter(str(i), 1, text=text if text and i == 3 else PICTURE)
         .replace(f'<h1>{i}</h1>', ''), zipfile.ZIP_DEFLATED) for i in chapters
    ] + [('OEBPS/i.png', png, zipfile.ZIP_STORED)]


# illustrated.epub: chapter one is text with a picture of a page's size in it,
# then two in a row, and one at its end.
FULL_PAGE = ('<div style="break-before:column;break-after:column">'
             '<img src="i.png" alt="" style="width:300px;height:600px"/></div>')
paras = f'<p>{para}</p>' * 4
illustrated_entries = entries[:2] + [
    ('OEBPS/content.opf', opf.replace('bridge-test-1', 'bridge-test-15').replace(
        '</manifest>', '<item id="i" href="i.png" media-type="image/png"/></manifest>'), zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
    ('OEBPS/c1.xhtml', chapter('第一章', 0, style='').replace(
        '</h1>', f'</h1>{paras}{FULL_PAGE}{paras}{FULL_PAGE * 2}{paras}{FULL_PAGE}'), zipfile.ZIP_DEFLATED),
    ('OEBPS/c2.xhtml', chapter('第二章', 2, style=''), zipfile.ZIP_DEFLATED),
    ('OEBPS/i.png', png, zipfile.ZIP_STORED),
]

# many_lines.epub: chapter one has 600 paragraphs, so its furigana is asked for
# in 12 calls. They are longer than a line: above the first line of a paragraph
# there is room for it, and it would move nothing.
many_lines_entries = entries[:2] + [
    ('OEBPS/content.opf', opf.replace('bridge-test-1', 'bridge-test-16'), zipfile.ZIP_DEFLATED),
    ('OEBPS/nav.xhtml', nav, zipfile.ZIP_DEFLATED),
    ('OEBPS/c1.xhtml', chapter('第一章', 600, style='', text='名前はまだ無い。' * 6), zipfile.ZIP_DEFLATED),
    ('OEBPS/c2.xhtml', chapter('第二章', 2, style=''), zipfile.ZIP_DEFLATED),
]

for file, files in [('book.epub', entries), ('bad_href.epub', bad_href_entries),
                    ('horizontal_rtl.epub', horizontal_rtl_entries), ('arabic_rtl.epub', arabic_entries),
                    ('japanese_name.epub', japanese_name_entries), ('small_kana.epub', small_kana_entries),
                    ('fixed_layout.epub', fixed_layout_entries),
                    ('calibre_en.epub', calibre_entries), ('nav_subfolder.epub', nav_subfolder_entries),
                    ('ncx_subfolder.epub', ncx_subfolder_entries), ('root_box.epub', root_box_entries),
                    ('float_page.epub', float_page_entries), ('pictures.epub', picture_book(13, None)),
                    ('short_text.epub', picture_book(14, '短い文。')), ('illustrated.epub', illustrated_entries),
                    ('many_lines.epub', many_lines_entries)]:
    out = here / file
    with zipfile.ZipFile(out, 'w') as z:
        for name, data, method in files:
            info = zipfile.ZipInfo(name, date_time=(2026, 1, 1, 0, 0, 0))
            info.compress_type = method
            z.writestr(info, data)
    print(out, out.stat().st_size)

# damaged.epub: book.epub with chapter two's packed bytes overwritten, as in a
# file that was not copied whole. It can't be unpacked.
data = bytearray((here / 'book.epub').read_bytes())
with zipfile.ZipFile(here / 'book.epub') as z:
    info = z.getinfo('OEBPS/c2.xhtml')
start = info.header_offset + 30 + len(info.filename)
data[start:start + info.compress_size] = b'\xff' * info.compress_size
(here / 'damaged.epub').write_bytes(data)
