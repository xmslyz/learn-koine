#!/usr/bin/env python3
"""dane/zrodla/macula-jan.tsv -> App/Dane/jan.json. Wyniku nie poprawiać ręcznie."""
import csv, json, unicodedata
from pathlib import Path

KAT = Path(__file__).resolve().parent.parent
ZRODLO, CEL = KAT / "dane/zrodla/macula-jan.tsv", KAT / "App/Dane/jan.json"
OPIS = ["class", "case", "number", "gender", "person", "tense", "voice", "mood", "degree"]

def nfc(s): return unicodedata.normalize("NFC", s)

def zbuduj():
    wersety, biezacy = [], None
    with open(ZRODLO, encoding="utf-8") as f:
        for w in csv.DictReader(f, delimiter="\t", quoting=csv.QUOTE_NONE):
            r, v = map(int, w["ref"].split()[1].split("!")[0].split(":"))
            if (r, v) != biezacy:
                biezacy = (r, v)
                wersety.append({"r": r, "w": v, "slowa": []})
            slowo = {"t": nfc(w["text"]), "po": w["after"].strip(), "lemat": nfc(w["lemma"]), "morf": w["morph"]}
            slowo.update({k: w[k] for k in OPIS if w[k]})
            wersety[-1]["slowa"].append(slowo)
    return wersety

if __name__ == "__main__":
    dane = zbuduj()
    CEL.write_text(json.dumps({"wersety": dane}, ensure_ascii=False, separators=(",", ":")), encoding="utf-8")
    print(len(dane), "wersetów,", sum(len(x["slowa"]) for x in dane), "słów ->", CEL.relative_to(KAT))
