#!/usr/bin/env python3
"""Rebuilds Sources/Turkuaz/Province+Districts.swift from the official regulation.

Needs Python 3.9 or later and nothing else. It never uses the network, so download the page first:

    curl -L -A "Mozilla/5.0" -o /tmp/districts.htm https://www.mevzuat.gov.tr/MevzuatMetin/21.5.8610782.htm
    python3 Scripts/update_districts.py /tmp/districts.htm          # shows what would change
    python3 Scripts/update_districts.py /tmp/districts.htm --write  # changes the file

It stops if a province is unknown, a name repeats, or a correction below no longer applies.
Docs/DATA_SOURCES.md explains the source and has a link for each correction.
"""

import argparse
import difflib
import hashlib
import re
import sys
from html.parser import HTMLParser
from pathlib import Path

SOURCES = Path(__file__).resolve().parent.parent / "Sources" / "Turkuaz"
TARGET = SOURCES / "Province+Districts.swift"

# Typos, old names and spellings in the annex, and the name in use. An empty list removes a second name for the same district.
CORRECTIONS = {
    ("Afyonkarahisar", "Sultanbağı"): ["Sultandağı"],
    ("Ağrı", "Doğubeyazıt"): ["Doğubayazıt"],
    ("Ankara", "Kazan"): ["Kahramankazan"],
    ("Bilecik", "Bozhüyük"): ["Bozüyük"],
    ("Gaziantep", "Islahiye"): ["İslahiye"],
    ("Gaziantep", "Şehitkâmil"): ["Şehitkamil"],
    ("İstanbul", "Eyüp"): ["Eyüpsultan"],
    ("İstanbul", "Kâğıthane"): ["Kağıthane"],
    ("İstanbul", "Sultangazi Şile"): ["Sultangazi", "Şile"],  # The comma between them is missing.
    ("Karaman", "Kâzımkarabekir"): ["Kazımkarabekir"],
    ("Kırıkkale", "Bahşili"): ["Bahşılı"],
    ("Siirt", "Aydınlar"): [],
    ("Tunceli", "Nazimiye"): ["Nazımiye"],
}

# Plate codes of the provinces with a metropolitan municipality. The others have a central district,
# which the annex leaves out because the governor runs it.
METROPOLITAN = {
    1, 6, 7, 9, 10, 16, 20, 21, 25, 26, 27, 31, 33, 34, 35, 38, 41, 42, 44, 45, 46, 47, 48, 52, 54, 55, 59, 61, 63, 65,
}

ALPHABET = "0123456789 abcçdefgğhıijklmnoöprsştuüvyz"


class Tables(HTMLParser):
    """Collects table rows, and the text between the tables."""

    def __init__(self):
        super().__init__()
        self.items, self.row, self.cell = [], None, None

    def handle_starttag(self, tag, attrs):
        if tag == "tr":
            self.row = []
        elif tag in ("td", "th"):
            self.cell = ""

    def handle_endtag(self, tag):
        if tag in ("td", "th") and self.cell is not None and self.row is not None:
            self.row.append(" ".join(self.cell.split()))
            self.cell = None
        elif tag == "tr" and self.row is not None:
            self.items.append(self.row)
            self.row = None

    def handle_data(self, data):
        if self.cell is not None:
            self.cell += data
        elif data.strip():
            self.items.append(" ".join(data.split()))


def upper(text):
    return text.replace("i", "İ").replace("ı", "I").upper().replace("Â", "A")


def order(name):
    return [ALPHABET.index(c) for c in name.replace("I", "ı").replace("İ", "i").lower()]


def names(cell):
    # Footnotes look like "[33]" or "(2)", and some have lost their brackets. They can stand where a comma is missing.
    # Digits count as a footnote only right after a letter, so "19 Mayıs" stays.
    parts = re.sub(r"\[\d+\]|\(\d+\)|(?<=[^\W\d_])\d+", ",", cell).split(",")
    return [part.strip() for part in parts if part.strip() and not part.strip().isdigit()]


def read(page, provinces):
    """The districts in annex II for each province, as they are written there."""
    parser = Tables()
    parser.feed(page.decode("cp1254", "replace"))
    known = {upper(name): name for name in provinces}
    found = {name: [] for name in provinces}
    inside = False
    for item in parser.items:
        if isinstance(item, str):
            if "SINIF İLÇELER" in item:
                inside = True
            elif inside and re.match(r"Ek ?: ?III", item):
                return found
        elif inside and len(item) >= 2 and item[0] != "İLİ" and any(item):
            province = known.get(upper(re.sub(r"\[\d+\]|\(\d+\)|\d+$", "", item[0]).strip()))
            if province is None:
                sys.exit(f"Unknown province in the source: {item}")
            found[province] += names(item[1])
    sys.exit("Annex II wasn't found. Is this the right page?")


def correct(found, provinces):
    for (province, old), new in CORRECTIONS.items():
        if old not in found[province]:
            sys.exit(f"{old} ({province}) is no longer in the source. Check it, then remove its correction.")
        found[province].remove(old)
        found[province] += new
    for code, province in enumerate(provinces, 1):
        if code not in METROPOLITAN:
            found[province].append("Merkez")
        if not found[province] or len(set(found[province])) != len(found[province]):
            sys.exit(f"{province} has no districts, or one of them twice: {found[province]}")
        found[province].sort(key=order)


def swift(found, provinces):
    lines = [
        "extension Province {",
        "    /// District names in plate order, starting with Adana. Each list follows the Turkish alphabet.",
        "    ///",
        "    /// Written by Scripts/update_districts.py from annex II of the regulation on provincial administrators, with the",
        "    /// central districts added. Docs/DATA_SOURCES.md lists the source and every name that differs from it.",
        "    static let districtNames: [[String]] = [",
    ]
    for code, province in enumerate(provinces, 1):
        lines += [f"        // {code:02} {province}", "        ["]
        line = ""
        for name in found[province]:
            if len(f'{line}"{name}", ') > 112:
                lines.append("            " + line.rstrip())
                line = ""
            line += f'"{name}", '
        lines += ["            " + line.rstrip(), "        ],"]
    return "\n".join(lines + ["    ]", "}", ""])


def main():
    parser = argparse.ArgumentParser(description="Rebuilds the district list from the official regulation.")
    parser.add_argument("page", type=Path, help="the downloaded page")
    parser.add_argument("--write", action="store_true", help="change the Swift file instead of showing the difference")
    options = parser.parse_args()

    source = (SOURCES / "Province.swift").read_text(encoding="utf-8")
    provinces = re.findall(r'"([^"]+)"', re.search(r"static let names = \[(.*?)\]", source, re.S).group(1))
    page = options.page.read_bytes()
    found = read(page, provinces)
    print(f"SHA-256 of the page: {hashlib.sha256(page).hexdigest()}")
    correct(found, provinces)
    print(f"Districts: {sum(map(len, found.values()))}")

    old, new = TARGET.read_text(encoding="utf-8"), swift(found, provinces)
    if old == new:
        print("Nothing changes.")
        return
    sys.stdout.writelines(difflib.unified_diff(old.splitlines(True), new.splitlines(True), "now", "new"))
    if options.write:
        TARGET.write_text(new, encoding="utf-8")
        print(f"Updated {TARGET.name}. Now run swift test, and update Docs/DATA_SOURCES.md and CHANGELOG.md.")


if __name__ == "__main__":
    main()
