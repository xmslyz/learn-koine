# Format lekcji (wersja 1)

Propozycja `aplikacja` z 2026-12-23. `nauczyciel` zgłasza poprawki przez `uwagi/`.

- Lekcja: `lekcje/<id>.json`. Aplikacja podaje je w kolejności nazw, więc `001-…`, `002-…`. Raz wydanego `id` nie zmieniać: na nim wisi postęp.
- Karta słowa: `slowa/<id>.json`.
- Wzór: `App/Przyklad/`. Dopóki `lekcje/` jest puste, aplikacja pokazuje ten przykład.
- Po zapisaniu: `python3 narzedzia/zloz_lekcje.py`. Skrypt sprawdza lekcje i wypisuje błędy; lekcja z błędem nie wejdzie do aplikacji.

## Lekcja
| Pole | Co |
|---|---|
| `id` | jak nazwa pliku |
| `zapowiedz` | jedno zdanie na ekran „Dziś” i do przypomnienia |
| `werset` | `{"r": 1, "w": 1, "od": 1, "do": 5}`: rozdział, werset, słowa od–do (od 1). Tekst aplikacja bierze z danych, nie z lekcji |
| `kroki` | lista kroków, po kolei |

## Kroki (`typ`)
| `typ` | Pola |
|---|---|
| `werset` | `tekst` (zdanie nad wersetem), `nowe` (numery słów do wyróżnienia) |
| `slowo` | `slowo` (id karty) |
| `litera` | `mala`, `duza`, `nazwa`, `dzwiek`, `przyklad` (słowo greckie), `przykladWymowa` |
| `tekst` | `tytul`, `tekst`, opcjonalnie `greka`; `zrodlo` wymagane przy `"rodzaj": "ciekawostka"`. `rodzaj`: `gramatyka` albo `ciekawostka` |
| `pytanie` | niżej |

## Pytania
Każde ma `id` (niepowtarzalne w lekcji), `rodzaj`, `pytanie`, `dlaczego` (pokazywane po błędzie, a przy `przypomnij` razem z odpowiedzią), opcjonalnie `greka` i `slowo` (id karty, do powtórek).
Po błędzie pytanie wraca na końcu tej samej lekcji.

| `rodzaj` | Pola |
|---|---|
| `przypomnij` | `odpowiedz`: uczeń odsłania i sam ocenia |
| `wybor` | `opcje` (2–4), `dobra` (numer od 1) |
| `zaznacz` | `dobre` (numery słów wersetu od 1); uczeń dotyka słowa |

## Karta słowa
`id`, `lemat` (jak w danych), `naglowek` (z rodzajnikiem), `wymowa`, `znaczenie`, `budowa` (`[{"czesc", "opis"}]`), `pochodzenie`,
`zrodlo` (wymagane; brak pewnego źródła: `pochodzenie` = „pochodzenie niepewne”), `rodzina` (`[{"slowo", "znaczenie"}]`),
`potomkowie` (`[{"jezyk", "slowo"}]`), `miejsce` (`{"r", "w"}`), opcjonalnie `skojarzenie`.

## Co sprawdza skrypt
Każde słowo w polu `greka` występuje w Ewangelii Jana w tej formie lub jako forma podstawowa. Słowo spoza Jana (np. ἄρχω) wpisz do
listy `spozaJana` w lekcji lub karcie, ze źródłem: `[{"slowo": "ἄρχω", "zrodlo": "Zorell 1911, s. 76"}]`.
Lemat karty jest w podanym `miejsce`; numery słów mieszczą się w wersecie; pytania i karty istnieją.
