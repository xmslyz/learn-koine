#!/usr/bin/env python3
"""Wycina Ewangelię Jana z pełnej MACULA Greek (tylko pola, które wolno brać).

Użycie: python3 narzedzia/wytnij_jana.py <macula-greek-SBLGNT.tsv>
Potrzebne tylko przy zmianie wersji źródła. Wynik: dane/zrodla/macula-jan.tsv
"""
import csv, sys
from pathlib import Path

POLA = ["ref", "class", "text", "after", "lemma", "morph", "person", "number",
        "gender", "case", "tense", "voice", "mood", "degree"]  # bez domain, ln, strong
CEL = Path(__file__).resolve().parent.parent / "dane/zrodla/macula-jan.tsv"

with open(sys.argv[1], encoding="utf-8") as we, open(CEL, "w", encoding="utf-8", newline="") as wy:
    pisz = csv.DictWriter(wy, POLA, delimiter="\t", extrasaction="ignore",
                          quoting=csv.QUOTE_NONE, quotechar=None, lineterminator="\n")
    pisz.writeheader()
    for w in csv.DictReader(we, delimiter="\t", quoting=csv.QUOTE_NONE):
        if w["ref"].startswith("JHN "):
            pisz.writerow(w)
print("zapisano", CEL)
