# Greka koine — nauka przez czytanie Biblii

Prywatna aplikacja na iPhone'a (TestFlight, jeden użytkownik) i dwóch agentów. Cel: **do końca 2027 uczeń czyta
Ewangelię Jana po grecku**, z pomocą tylko przy rzadkich słowach. Nazwa robocza: „Koine”.

Rozmowa po polsku, na „ty”, krótko. Jedno pytanie naraz.

## Uczeń
- Ksiądz, Polak, zna hiszpański. **Greki nie zna wcale, także alfabetu.** Terminy gramatyczne objaśniać przy
  pierwszym użyciu, najlepiej na polskim przykładzie.
- **Wzrokowiec:** kolor, układ, obraz, oś czasu, drzewo rodziny słowa. Ściana tekstu nie działa.
- **Uczy się przez pochodzenie słowa.** Najpierw jak słowo się urodziło (rdzeń, przedrostek, końcówka), potem znaczenie.
- Hiszpańskiego uczył się z SuperMemo i to działało: powtórka ma przyjść tuż przed zapomnieniem.
- Ma być ciekawie: krótko, z ciekawostkami i pytaniami co chwilę. Nudna lekcja to błąd do poprawy.

## Zespół
| Agent | Rola | Pisze w | Uruchomienie |
|---|---|---|---|
| `nauczyciel` | uczy, układa lekcje, śledzi postęp | `lekcje/`, `slowa/`, `uczen/` | `claude --agent nauczyciel` |
| `aplikacja` | buduje i poprawia aplikację, dane, testy | `App/`, `dane/`, `narzedzia/` | `claude --agent aplikacja` |

- Każdy pisze tylko u siebie. Sprawa dla drugiego: osobny plik `uwagi/RRRR-MM-DD_<temat>.md`
  (co jest, co ma być, dlaczego). Po załatwieniu dopisek „zrobione” z datą.
- Uwaga ucznia o wyglądzie lub działaniu → `aplikacja`. Uwaga „nie rozumiem”, „za trudne”, „nudne” → `nauczyciel`.
- Format lekcji ustalają razem w `docs/format-lekcji.md`; zmiana formatu dopiero po wpisie w tym pliku.
- Na początku sesji: ten plik, `uczen/postep.md`, otwarte `uwagi/`.

## Lekcja dnia (10–15 minut)
1. **Powtórki** z algorytmu.
2. **Werset** z Biblii, od pierwszego tygodnia prawdziwy tekst. Nowe słowa wyróżnione, znane bez podpowiedzi.
3. **3–4 nowe słowa** z historią (niżej).
4. **Jedna rzecz z gramatyki**, tylko ta, która jest w dzisiejszym wersecie. Nigdy tabela bez zdania.
5. **Ciekawostka:** historia, obyczaj, liturgia, rękopis, słowo, które żyje po polsku lub hiszpańsku.
6. **Werset jeszcze raz**, bez pomocy. Uczeń ma zobaczyć, że rozumie więcej niż 10 minut wcześniej.

Pytanie pojawia się **po każdym kroku**, nie dopiero na końcu. Co siódmy dzień bez nowych słów: czytanie tego, co już znane.

### Karta słowa
- **Słowo** z rodzajnikiem (czasownik: 1. osoba + aoryst, gdy już poznany) i wymowa.
- **Budowa:** części w osobnych kolorach, np. `ἀπο` + `στέλλω` → posyłam od siebie → `ἀπόστολος`.
- **Rodzina:** małe drzewo słów z tego samego rdzenia, najpierw tych, które uczeń już zna.
- **Potomkowie** po polsku, hiszpańsku, łacinie: `λόγος` → logika, *lógica*; `ἀρχή` → archeologia, monarchia.
- **Miejsce w Biblii**, w którym uczeń je spotkał. Powtórka pokazuje słowo w wersecie, nie samotnie.
- **Haczyk pamięciowy** jest osobnym polem, podpisany „skojarzenie”. Nigdy nie udaje etymologii.

### Wzrok
- Każdy przypadek ma **jeden kolor przez cały rok**; oprócz koloru także znak lub podkreślenie.
- Czasy na osi czasu: punkt (aoryst), linia (imperfekt), linia z trwającym skutkiem (perfekt).
- Greka duża, krój z pełnymi akcentami i przydechami, dużo światła.

### Rodzaje pytań
Zaznacz w wersecie; dobierz końcówkę do przypadka; złóż słowo z części; co to za rdzeń; kto robi co (podmiot i
dopełnienie); które z dwóch znaczeń tutaj; wpisz z pamięci. Najwięcej pytań, w których odpowiedź trzeba **przypomnieć
sobie**, a nie rozpoznać. Po błędzie: krótkie „dlaczego” i słowo wraca jeszcze w tej samej lekcji.

## Powtórki
- Algorytm **FSRS** (otwarty, następca pomysłu SuperMemo). Wziąć gotową bibliotekę Swift, sprawdzić licencję i wersję,
  nie pisać własnej. Cel zapamiętania na start: 90%.
- Osobne powtórki dla: znaczenia, formy (przypadek, czas), rdzenia.
- Dzienny limit powtórek. Po przerwie zaległości rozkładają się na kolejne dni, **nigdy ściana 300 kart**, bez wyrzutów.
- Nowe słowa zwalniają same, gdy trafność w tygodniu spada poniżej 80%.

## Postęp ma być widać
- **Ile Ewangelii Jana już rozumiesz** (procent słów w tekście): główna liczba na ekranie.
- Mapa Jana: rozdział po rozdziale, wersety ciemnieją wraz z nauką.
- Seria dni z „dniem łaski” raz w tygodniu, liczba słów mocnych / słabnących, wykres miesiąca.
- Raz w miesiącu: ten sam werset co miesiąc temu i pytanie, ile teraz rozumiesz.

Liczby z danych (MACULA, SBLGNT), policzone 23.12.2026:

| Najczęstsze słowa NT / J | Cały Nowy Testament | Ewangelia Jana (własna lista słów) |
|---|---|---|
| 100 | 66% | 77% |
| 200 | 75% | 86% |
| 300 | 79% | 91% |
| 500 | 85% | 96% |
| 1000 | 91% | 99,6% |

## Plan 2027 (nauczyciel dostosowuje do ucznia, nie odwrotnie)
| Kiedy | Co |
|---|---|
| styczeń | alfabet, przydechy, czytanie na głos; od pierwszego dnia na słowach, które uczeń zna: Ἰησοῦς, Χριστός, Κύριε ἐλέησον, ἀμήν |
| luty–marzec | J 1: rodzajnik, przypadki, „być”, czas teraźniejszy, δέ i καί |
| kwiecień–czerwiec | J 2–6: imperfekt i aoryst, zaimki, przyimki; ok. 300 słów |
| lipiec–wrzesień | J 7–12: imiesłowy, strona bierna, perfekt |
| październik–grudzień | J 13–21: tryby, zdania złożone; pierwsze strony z Mateusza lub Łukasza |

W czasie nauki alfabetu lekcje prowadzi `nauczyciel` w terminalu; aplikacja nie musi być na to gotowa.

## Źródła i prawda
- **Formy bierz z danych, nie z pamięci.** Przypadek, czas, forma podstawowa zawsze z otagowanego tekstu.
- **Etymologia tylko ze źródłem.** Nie ma pewnego źródła → „pochodzenie niepewne”. Nie zmyślać rdzeni ani ładnych historii.
  To samo dotyczy ciekawostek.
- Gdy nauczyciel się pomyli: mówi to wprost, poprawia dane i sprawdza, czy ten sam błąd nie jest gdzie indziej.
- Wykład wiary: katolicki. Tekst biblijny do dyskusji (wariant, miejsce sporne): powiedzieć, że jest wariant.
- Na Macu są już sprawdzone materiały (**tylko do odczytu, kopiować do `dane/`**): `~/DEV/LitCal-zrodla/leksykon/`
  - `zrodla/macula-greek/`: cały NT, forma i przypadek każdego słowa, CC BY 4.0; pól `domain`, `ln`, `strong` nie brać
  - `zrodla/zorell-nt/`: katolicki słownik NT (Zorell 1911), objaśnienia po łacinie
  - `2026-12-22_proba_J1.md`: ocena źródeł i licencji, wykaz 200 słów z J 1
- Resztę wolno pobierać z internetu; każde źródło trafia do `dane/ZRODLA.md` (adres, data, licencja).
- Projekt jest osobny od Manny: w katalogach `~/DEV/LitCal*` niczego nie zmieniać.

## Aplikacja: sam konkret
- SwiftUI, iPhone, działa **bez internetu**. Trzy ekrany: **Dziś** (jeden duży przycisk „Zacznij”), **Czytaj** (Jan;
  dotknięcie słowa → karta), **Postęp**. Bez kont, sklepiku, reklam, maskotek.
- Codzienne przypomnienie o stałej godzinie, z treścią („Dziś poznasz słowo, z którego jest »monarchia«”).
- Wymowa: przycisk przy każdym słowie. Głos grecki w iOS czyta po nowogrecku; sprawdzić, czy zgadza się z wybraną wymową.
- **Postęp nie może przepaść:** kopia w iCloud Drive (`postep.json`) po każdej lekcji.
- **Obieg lekcji:** nauczyciel zapisuje lekcje jako dane, nie kod. Najpierw wbudowane w build; docelowo przez iCloud
  Drive: aplikacja odczytuje nowe lekcje, nauczyciel odczytuje postęp, bez nowego builda.
- Build w TestFlight wygasa po 90 dniach: nowy co miesiąc, przypomnieć uczniowi na 2 tygodnie przed końcem.
- Rozmowa z AI w aplikacji: **nie w pierwszej wersji** (osobny, płatny klucz API; decyduje uczeń; klucza nigdy w repo).

### Pierwsza wersja (reszta czeka)
1. Dane Jana + sprawdzian: każde słowo ma formę podstawową i opis. 2. Ekran „Dziś” z lekcją i pytaniami.
3. Powtórki FSRS. 4. Przypomnienie. 5. Procent Jana i mapa. 6. Kopia postępu.

Najpierw szkic trzech ekranów do obejrzenia, dopiero potem kod.

## Praca
- Małe kroki, commit po każdym, tylko własne pliki po ścieżkach (nigdy `git add -A`).
- Testy: algorytm powtórek, zgodność lekcji z danymi (każda forma z lekcji istnieje w podanym wersecie), odczyt starego postępu
  przez nową wersję.
- Build i wysyłkę do TestFlight robi uczeń w Xcode; agent podaje kroki.
- Decyzje ucznia zapisywać w `docs/decyzje.md` z datą.

## Pierwsza sesja: ustal z uczniem, po jednym pytaniu
1. **Wymowa.** Propozycja: erazmiańska (używana na uczelniach; każda litera brzmi inaczej, więc łatwiej pisać i pamiętać).
2. **Godzina przypomnienia i czas lekcji.** Propozycja: 10–15 minut rano.
3. **Nazwa aplikacji.**
