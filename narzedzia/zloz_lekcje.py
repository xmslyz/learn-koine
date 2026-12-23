#!/usr/bin/env python3
"""lekcje/ + slowa/ -> App/Dane/lekcje.json, ze sprawdzeniem względem tekstu Jana.

Lekcja lub karta z błędem nie wchodzi do aplikacji. Puste lekcje/ -> App/Przyklad/.
"""
import json, re, sys, unicodedata
from pathlib import Path

KAT = Path(__file__).resolve().parent.parent
CEL = KAT / "App/Dane/lekcje.json"
GREKA = re.compile(r"[\u0370-\u03ff\u1f00-\u1fff\u0300-\u036f]+")

def nfc(s): return unicodedata.normalize("NFC", s)
def bez_grawisu(s):  # καὶ -> καί: na końcu zdania akcent zmienia się sam
    return unicodedata.normalize("NFC", unicodedata.normalize("NFD", s).replace("\u0300", "\u0301")).lower()

class Jan:
    def __init__(self):
        w = json.loads((KAT / "App/Dane/jan.json").read_text(encoding="utf-8"))["wersety"]
        self.wersety = {(x["r"], x["w"]): x["slowa"] for x in w}
        self.formy = {bez_grawisu(f) for x in w for s in x["slowa"] for f in (s["t"], s["lemat"])}

def sprawdz_greke(d, pola, jan, bledy):
    spoza = {bez_grawisu(x["slowo"]) for x in d.get("spozaJana", []) if x.get("zrodlo")}
    for napis in pola:
        for g in GREKA.findall(nfc(napis or "")):
            if bez_grawisu(g) not in jan.formy | spoza:
                bledy.append(f"„{g}” nie ma u Jana; popraw albo dopisz do spozaJana ze źródłem")

def bledy_slowa(s, jan):
    b = [f"brak pola {p}" for p in ("id", "lemat", "naglowek", "wymowa", "znaczenie", "budowa", "pochodzenie", "zrodlo", "miejsce") if not s.get(p)]
    if b: return b
    m = s["miejsce"]
    if nfc(s["lemat"]) not in {x["lemat"] for x in jan.wersety.get((m["r"], m["w"]), [])}:
        b.append(f"{s['lemat']} nie występuje w J {m['r']},{m['w']}")
    sprawdz_greke(s, [s["naglowek"], s["pochodzenie"]] + [r["slowo"] for r in s.get("rodzina", [])], jan, b)
    return b

def bledy_lekcji(l, slowa, jan):
    b = [f"brak pola {p}" for p in ("id", "zapowiedz", "werset", "kroki") if not l.get(p)]
    if b: return b
    w = l["werset"]
    tekst = jan.wersety.get((w["r"], w["w"]), [])
    if not 1 <= w["od"] <= w["do"] <= len(tekst):
        return [f"zły zakres wersetu {w}"]
    ids = [k.get("id") for k in l["kroki"] if k.get("typ") == "pytanie"]
    if None in ids or len(set(ids)) != len(ids): b.append("pytania muszą mieć niepowtarzalne id")
    for i, k in enumerate(l["kroki"], 1):
        kb, typ = [], k.get("typ")
        wymagane = {"werset": ["tekst"], "slowo": ["slowo"], "litera": ["mala", "duza", "nazwa", "dzwiek", "przyklad", "przykladWymowa"],
                    "tekst": ["rodzaj", "tytul", "tekst"], "pytanie": ["rodzaj", "pytanie", "dlaczego"]}.get(typ)
        if wymagane is None:
            b.append(f"krok {i}: nieznany typ {typ}"); continue
        kb += [f"brak pola {p}" for p in wymagane if not k.get(p)]
        if k.get("slowo") and k["slowo"] not in slowa: kb.append(f"nie ma (poprawnej) karty słowa {k['slowo']}")
        if typ == "tekst" and k.get("rodzaj") == "ciekawostka" and not k.get("zrodlo"): kb.append("ciekawostka bez źródła")
        if typ == "pytanie":
            r = k.get("rodzaj")
            if r == "przypomnij":
                if not k.get("odpowiedz"): kb.append("brak odpowiedzi")
            elif r == "wybor":
                if not 2 <= len(k.get("opcje", [])) <= 4 or not 1 <= k.get("dobra", 0) <= len(k.get("opcje", [])): kb.append("złe opcje lub dobra")
            elif r == "zaznacz":
                if not k.get("dobre"): kb.append("brak dobre")
            else: kb.append(f"nieznany rodzaj pytania {r}")
        for n in k.get("nowe", []) + k.get("dobre", []):
            if not w["od"] <= n <= w["do"]: kb.append(f"słowo nr {n} poza wersetem lekcji")
        sprawdz_greke(l, [k.get("greka"), k.get("przyklad")], jan, kb)
        b += [f"krok {i}: {x}" for x in kb]
    return b

def wczytaj(kat, bledy):
    wynik = []
    for p in sorted(kat.glob("*.json")):
        try: d = json.loads(nfc(p.read_text(encoding="utf-8")))
        except json.JSONDecodeError as e: bledy.append(f"{p.name}: to nie jest poprawny JSON ({e})"); continue
        if d.get("id") != p.stem: bledy.append(f"{p.name}: id różne od nazwy pliku"); continue
        wynik.append(d)
    return wynik

def zloz(kat, jan):
    bledy, slowa, lekcje = [], {}, []
    for s in wczytaj(kat / "slowa", bledy):
        b = bledy_slowa(s, jan)
        bledy += [f"slowa/{s['id']}: {x}" for x in b]
        if not b: slowa[s["id"]] = s
    for l in wczytaj(kat / "lekcje", bledy):
        b = bledy_lekcji(l, slowa, jan)
        bledy += [f"lekcje/{l['id']}: {x}" for x in b]
        if not b: lekcje.append(l)
    return {"wersja": 1, "lekcje": lekcje, "slowa": list(slowa.values())}, bledy

if __name__ == "__main__":
    zrodlo = KAT if any((KAT / "lekcje").glob("*.json")) else KAT / "App/Przyklad"
    wynik, bledy = zloz(zrodlo, Jan())
    CEL.write_text(json.dumps(wynik, ensure_ascii=False, indent=1), encoding="utf-8")
    print(f"{len(wynik['lekcje'])} lekcji, {len(wynik['slowa'])} słów z {zrodlo.name}/ -> {CEL.relative_to(KAT)}")
    for b in bledy: print("BŁĄD", b)
    sys.exit(bool(bledy))
