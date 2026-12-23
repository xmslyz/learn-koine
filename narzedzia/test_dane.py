import copy, json, sys, unittest
from pathlib import Path
sys.path.insert(0, str(Path(__file__).parent))
import zbuduj_jana, zloz_lekcje as z

class Dane(unittest.TestCase):
    def test_kazde_slowo_opisane(self):
        w = zbuduj_jana.zbuduj()
        self.assertEqual((len(w), sum(len(x["slowa"]) for x in w)), (878, 15625))
        for x in w:
            for s in x["slowa"]:
                self.assertTrue(s["t"] and s["lemat"] and s["morf"] and s["class"], (x["r"], x["w"], s))
    def test_plik_aplikacji_aktualny(self):
        self.assertEqual(json.loads((z.KAT / "App/Dane/jan.json").read_text())["wersety"], zbuduj_jana.zbuduj())

class Lekcje(unittest.TestCase):
    def setUp(self):
        self.jan = z.Jan()
        self.d, self.b = z.zloz(z.KAT / "App/Przyklad", self.jan)
        self.karty = {s["id"]: s for s in self.d["slowa"]}
    def test_przyklad_poprawny(self):
        self.assertEqual(self.b, []); self.assertEqual(len(self.d["lekcje"]), 1)
    def test_prawdziwe_lekcje_poprawne(self):
        self.assertEqual(z.zloz(z.KAT, self.jan)[1], [])
    def psuj(self, zmiana):
        l = copy.deepcopy(self.d["lekcje"][0]); zmiana(l)
        return z.bledy_lekcji(l, self.karty, self.jan)
    def test_wykrywa_zla_forme(self):
        self.assertTrue(self.psuj(lambda l: l["kroki"][2].update(greka="Ἐν ἀρχαῖς")))
    def test_wykrywa_slowo_poza_wersetem(self):
        self.assertTrue(self.psuj(lambda l: l["kroki"][3].update(dobre=[9])))
    def test_wykrywa_brak_karty(self):
        self.assertTrue(self.psuj(lambda l: l["kroki"][1].update(slowo="nie-ma")))
    def test_wykrywa_karte_ze_zlym_miejscem(self):
        s = copy.deepcopy(self.karty["arche"]); s["miejsce"] = {"r": 1, "w": 3}
        self.assertTrue(z.bledy_slowa(s, self.jan))

if __name__ == "__main__": unittest.main()
