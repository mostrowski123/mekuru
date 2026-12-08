"""Builds assets/radicals/radicals.json, the data behind search by radical.

Sources, each pinned by release and SHA-256 (jmdict-simplified's JSON exports):
- RADKFILE: which kanji contain each of its 253 components, and each
  component's stroke count.
- KANJIDIC2: each kanji's stroke count and newspaper frequency rank, which
  set the order the picker lists matches in.

Both are EDRDG files under CC BY-SA 4.0; the app credits them on the
attributions screen. Only the 6,355 JIS X 0208 kanji are kept: RADKFILE2's
extra kanji are Jim Rose's, under terms the EDRDG licence does not state.
EDRDG asks apps to keep the data current, so rerun this when dictionary pins
are bumped. Then rerun tools/subset_japanese_font.py, which keeps the glyphs
of every component this writes in the bundled Android font.

Run from the project root with Python 3.11+ (no packages needed):
  python tools/build_radical_data.py [--cache build/radical-data]
"""
import argparse
import hashlib
import io
import json
import zipfile
from pathlib import Path

from build_aozora_catalog import fetch as download

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets" / "radicals" / "radicals.json"
RELEASE = "3.6.2+20261201004531"
BASE = "https://github.com/scriptin/jmdict-simplified/releases/download/{release}/{name}-{release}.json.zip"
SOURCES = {
    "radkfile": "52954896310977c98fdaf397af95efd5a61d5a306fa6628d4528c928d96de4bf",
    "kanjidic2-en": "f931e5bc830398607b886cc276ab7872cc6a88030ee039c09723a879ad3ff763",
}

# RADKFILE writes a component that has no JIS X 0208 code point as a kanji
# that contains it. The picker shows the component itself.
DISPLAY = {
    "化": "亻",
    "并": "丷",
    "刈": "刂",
    "込": "辶",
    "尚": "⺌",
    "忙": "忄",
    "扎": "扌",
    "汁": "氵",
    "犯": "犭",
    "艾": "艹",
    "邦": "⻏",
    "阡": "⻖",
    "老": "耂",
    "杰": "灬",
    "礼": "礻",
    "疔": "疒",
    "禹": "禸",
    "初": "衤",
    "買": "罒",
    "滴": "啇",
    "｜": "丨",
}
# Stand-ins shown as they are: their components (𠆢, 𠂉) lie outside the
# Basic Multilingual Plane, which the bundled font and many phones lack.
KEEP = {"个", "乞"}


def check_display(radk: dict) -> None:
    """Every component RADKFILE marks as a stand-in (it gives a better glyph's
    code) is mapped or kept on purpose, and every mapping still applies, so a
    re-pin cannot ship a stand-in kanji in the grid unnoticed."""
    marked = {element for element, data in radk.items() if data["code"]}
    unhandled = marked - DISPLAY.keys() - KEEP
    stale = (DISPLAY.keys() | KEEP) - radk.keys()
    if unhandled or stale:
        raise SystemExit(f"DISPLAY needs updating: unmapped {unhandled}, gone {stale}")


def fetch(name: str, cache: Path) -> dict:
    path = cache / f"{name}-{RELEASE}.json.zip"
    data = download(BASE.format(release=RELEASE.replace("+", "%2B"), name=name), path)
    digest = hashlib.sha256(data).hexdigest()
    if digest != SOURCES[name]:
        path.unlink()
        raise SystemExit(f"{name}: SHA-256 {digest} is not the pinned one")
    with zipfile.ZipFile(io.BytesIO(data)) as archive:
        return json.loads(archive.read(archive.namelist()[0]))


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--cache", type=Path, default=ROOT / "build" / "radical-data")
    args = parser.parse_args()

    radk = fetch("radkfile", args.cache)["radicals"]
    check_display(radk)
    kanjidic = fetch("kanjidic2-en", args.cache)["characters"]

    info = {}
    for entry in kanjidic:
        if not any(c["type"] == "jis208" for c in entry["codepoints"]):
            continue
        misc = entry["misc"]
        info[entry["literal"]] = (misc["strokeCounts"][0], misc.get("frequency"))

    in_radk = {k for r in radk.values() for k in r["kanji"]}
    # Stroke count, then newspaper frequency (unranked last), then code point:
    # the picker lists matches in this order without sorting.
    kanji = sorted(
        in_radk & info.keys(),
        key=lambda k: (info[k][0], info[k][1] or 10_000, ord(k)),
    )
    if len(kanji) != 6355:
        raise SystemExit(f"expected the 6,355 JIS X 0208 kanji, got {len(kanji)}")
    # The app indexes the kanji string by UTF-16 unit.
    assert all(ord(k) <= 0xFFFF for k in kanji)
    index = {k: i for i, k in enumerate(kanji)}

    radicals = []
    for element, data in radk.items():
        members = sorted(index[k] for k in data["kanji"] if k in index)
        radicals.append(
            {
                "display": DISPLAY.get(element, element),
                "strokes": data["strokeCount"],
                "kanji": members,
            }
        )
    radicals.sort(key=lambda r: r["strokes"])  # stable: RADKFILE order within a count

    OUT.parent.mkdir(parents=True, exist_ok=True)
    data = {
        "source": f"RADKFILE and KANJIDIC2 (EDRDG, CC BY-SA 4.0) via jmdict-simplified {RELEASE}",
        "kanji": "".join(kanji),
        "radicals": radicals,
    }
    # Bytes, so Windows writes LF like every other platform.
    OUT.write_bytes(
        (json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n").encode()
    )
    print(f"{OUT.relative_to(ROOT)}: {len(radicals)} components, {len(kanji)} kanji")


if __name__ == "__main__":
    main()
