# Scena do testów jakości obrazu (Lumia 950, RE16)

Cel: zdjęcia A/B (prop wyłączony / włączony), które da się porównać liczbowo i na oko.
Ta sama scena, to samo światło, telefon nieruchomo przez całą serię.

## Zasady ogólne
- **Telefon podłączony do ładowarki** przez cały test (12.12 seria przerwała się przez rozładowanie, a restart o 15:20 mógł być skutkiem słabej baterii).
- Telefon na statywie albo oparty stabilnie, **ekranem do Ciebie, tylnym aparatem do sceny**, w pionie (jak 12.12: pudełko na dole kadru).
- Odległość od sceny 40–60 cm (w zasięgu ostrości, poza makro).
- Bez słońca padającego zmiennie i bez migającego LED/monitora w kadrze (monitor zmienia jasność i barwę).
- Nie ruszać niczego w kadrze między zdjęciami serii. Między scenami można.

## Scena A – światło dzienne / mocna lampa (kolor, ostrość, szum przy niskim ISO)
Na ścianie lub kartonie, płasko, równolegle do telefonu:
1. **Biała kartka A4** (cała, płaska) – balans bieli i winietowanie (rogi vs środek).
2. **Szara powierzchnia** (szary karton/okładka) – neutralność koloru.
3. **Kolorowe przedmioty**: czerwony, zielony, niebieski, żółty (np. opakowania, kubki, kredki) – nasycenie i macierz koloru.
4. **Drobny druk**: strona gazety/wydruk z małą czcionką – ostrość i wyostrzanie (ASF).
5. **Drewno lub tkanina z fakturą** (np. dzisiejsze pudełko) – odszumianie (czy nie „rozmywa” faktury).
6. Coś **czarnego matowego** – poziom czerni.
Światło: dzień przy oknie (bez bezpośredniego słońca) albo jasna lampa. Oczekiwane ISO ok. 100–200.

## Scena B – słabe światło (szum, odszumianie, AE, zielony odcień przodu)
Ta sama scena A, ale tylko jedna mała lampka lub światło z innego pokoju.
Oczekiwane ISO 800–1600. Tu najlepiej widać działanie `re16.cpp` (WNR) i błędy koloru.
Dla przedniego aparatu: obróć telefon ekranem do sceny – powtórzenie G2 (zielony odcień).
Włączamy wtedy `arcdump=1` i `wincolourdiag=1`, żeby zebrać surowe dane.

## Scena C – wysoki kontrast (LTM, gamma, HDR)
W kadrze jednocześnie: **jasne okno lub lampa** i **ciemny kąt pokoju / cień pod biurkiem**,
plus coś w półcieniu (np. książka). Test LTM (`re16.ltm`, łatka LTM44), gammy i EV:
czy cienie są czytelne, czy niebo/lampa nie jest całkiem przepalona.

## Scena D – trudna dla AF (ciągły AF, PDAF)
- **Gładka, jednolita ściana** bez wzoru, z jednym małym przedmiotem bliżej (np. kubek 30 cm),
- oraz scena z przedmiotem blisko (15–20 cm) i tłem daleko.
Tu `cafsweep` i `pdafconf` mają się wykazać (12.12 na pudełku nie było różnicy).

## Do porównania (jeśli możliwe)
Zdjęcie tej samej sceny innym telefonem (lub Lumią na Windows, jeśli jest dostępna) –
jako punkt odniesienia kolorów i ostrości.

## Kolejność w jednej sesji
A (≈15 min) → C (≈10 min) → B (≈15 min) → D (≈10 min). Zawsze najpierw zdjęcie bazowe bez propów.
