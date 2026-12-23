# Źródła danych

| Źródło | Do czego | Adres | Pobrane | Licencja |
|---|---|---|---|---|
| MACULA Greek SBLGNT (© 2022-2024 Biblica, Inc.) | tekst Jana, formy, formy podstawowe | github.com/Clear-Bible/macula-greek | kopia z `~/DEV/LitCal-zrodla/leksykon`, skopiowane 2026-12-23 | CC BY 4.0 |
| F. Zorell SJ, *Novi Testamenti Lexicon Graecum*, Paris 1911 | pochodzenie słów, znaczenia | archive.org/details/zorell-novi-testamenti-lexicon-graecum | nieskopiowane, tylko cytowane | autor zm. 1947, domena publiczna w UE |
| ClaudeForFoundationModels 0.2.4 (Anthropic) | biblioteka do „Zapytaj” | github.com/anthropics/ClaudeForFoundationModels | 2026-12-23 | Apache 2.0 |

- Z MACULA wycięte zostały pola `domain`, `ln`, `strong` oraz tłumaczenia (`narzedzia/wytnij_jana.py`).
- Odtworzenie danych aplikacji: `python3 narzedzia/zbuduj_jana.py`, potem `python3 narzedzia/zloz_lekcje.py`.
- Sprawdzian: `python3 -m unittest discover narzedzia`.
