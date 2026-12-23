# Panika jądra po D13: przyczyna, poprawka, testy (23.12.2026)

**Stan 23.12.2026: na telefonie, razem z poprawką startu (D13).** 5 z 5 startów z D13 bez paniki i bez SIGABRT; na starym jądrze 2 z 2 kończyły się paniką. Reszta raportu opisuje stan sprzed wgrania.

## W skrócie

Błąd jest w jądrze, w `fs/pnode.c`, nie w D13. D13 go tylko wyzwalał prawie przy każdym starcie.
Awarię odtworzyłem w QEMU na naszym jądrze 3.10.108. Po poprawce ten sam test przechodzi.
Na telefonie niczego nie uruchamiałem, nie wgrywałem i nie wypychałem.

Poprawka jest na gałęzi `k19-mntfix` (katalog `k19-port/mnt-fix`, 3 commity).
Obraz jądra dla telefonu jest zbudowany, ale nie spakowany do `boot.img`.

## Przyczyna

Jądro kopiuje każdy nowy montaż spod `/mnt` do wszystkich przestrzeni nazw, które na niego „słuchają”
(montaże typu slave). Na Androidzie słuchają obie zygoty i każda aplikacja.

Funkcja `propagate_one()` sprawdza, czy dwa montaże są z jednej grupy, porównując numer `mnt_group_id`.
Montaż bez grupy ma numer 0. Dwa niezależne montaże slave mają więc „ten sam” numer i jądro uznaje je za parę.
Skutek: druga i każda następna kopia karty dostaje błędnie flagę `shared` i trafia do jednej listy z kopią,
która nie jest `shared`. Widać to w `/proc/<pid>/mountinfo`: jest `shared:11 master:10`, a powinno być `master:10`.

Samo to jeszcze nie wywala. Wywala dopiero następny montaż położony na takiej zepsutej kopii.
Zygota w każdej aplikacji montuje `tmpfs` na `/mnt/expand/<UUID>/user` i `user_de`.
Jądro chodzi wtedy po zepsutej liście i czyta pusty wskaźnik:

```
Unable to handle kernel NULL pointer dereference at virtual address 00000010
Internal error: Oops: 96000006 [#1] PREEMPT SMP
CPU: 0 PID: 556 Comm: init Tainted: G        W    3.10.108 #1
PC is at propagate_one.part.6+0xa0/0x188
LR is at propagate_mnt+0xa4/0x198
  propagate_one -> propagate_mnt -> attach_recursive_mnt -> do_add_mount -> do_mount -> SyS_mount
```

Adres `0x10` to pole `mnt_parent` odczytane z pustego wskaźnika. Panika idzie z wątku aplikacji w syscallu `mount`.

## Dlaczego bez D13 telefon startował, a z D13 nie

Zepsute kopie powstają zawsze, także bez D13. Liczy się to, kto potem na nich montuje.

- Aplikacja utworzona po zamontowaniu karty dziedziczy kopię od swojej zygoty. Zygota 64-bit odłącza swoją
  przestrzeń jako ostatnia (najpierw ładuje klasy), więc jej kopia jest czysta. Aplikacje 64-bit utworzone
  po zamontowaniu karty są bezpieczne.
- Aplikacja utworzona tuż przed zamontowaniem ma własną, zepsutą kopię. Bez D13 widziała katalog karty,
  w którym nie było jeszcze `user`, i zwykle kończyła się błędem SIGABRT, zanim cokolwiek zamontowała.
  Panika bez D13 wymaga wąskiego trafienia: aplikacja powstaje przed montowaniem, a katalog karty czyta
  już po nim (kilka milisekund). W teście to się zdarza, więc obecny system też może czasem paść przy starcie.
- Z D13 taka aplikacja czeka na `user`, doczekuje się i montuje `tmpfs` na zepsutej kopii. Jądro pada.

Ostatnie montowanie karty trwa na telefonie około 40 ms (z logu). W tym czasie katalog już jest,
a system startuje programy jeden za drugim. Dlatego z D13 padały 2 starty z 2.

## Która połowa D13 to wywołuje i czy da się D13 bez zmiany jądra

Wyzwalaczem jest połowa zygotowa (czekanie na `user` i `user_de`).
Żaden wariant D13 nie jest bezpieczny na starym jądrze.

| Wariant | Stare jądro: starty z paniką (4 serie po maks. 150 startów) | Poprawione jądro |
|---|---|---|
| bez D13 | 3 serie z 4 (po 4, 15 i 32 dobrych startach; 1 seria 150 bez paniki) | 0 paniki w 600 startach |
| całe D13 | 4 z 4 (po 0, 0, 1, 2) | 0 w 600 |
| tylko połowa vold | 4 z 4 (po 13, 20, 28, 28) | 0 w 600 |
| tylko połowa zygoty | 4 z 4 (zawsze pierwszy start) | 0 w 600 |

Sama połowa vold nie dodaje nowego wyzwalacza, bo vold niczego nie montuje na kopiach.
Nie usuwa jednak dziury w jądrze i nie usuwa w pełni SIGABRT (w teście nadal 2 do 8 przerwanych aplikacji na serię
starego jądra, 35 do 52 na 150 startów nowego). Bez D13 było ich około 580 na 150 startów.
Częstości z testu nie są częstościami z telefonu. Zależą od przyjętych czasów (aplikacja co 0 do 300 ms,
montowanie 40 ms, `e2fsck` 500 ms).

**Zalecenie:** najpierw samo jądro z poprawką, po kontroli na telefonie całe D13 bez zmian. Nie wgrywać D13
ani jego części na obecne jądro.

## Poprawka

Trzy commity na `k19-mntfix`, baza `8c8dd64698c`. Wszystkie to przeniesienia z jądra upstream:

| Commit | Upstream | Co robi |
|---|---|---|
| `da9a8d9ac2d` | `7ae8fd0351f9` „fs/pnode.c: treat zero mnt_group_id-s as unequal” | **naprawia naszą panikę** |
| `7b40a02c455` | `5ec0811d3037` „propogate_mnt: Handle the first propogated copy being a slave” | ta sama funkcja, inny układ montaży |
| `ba5fe4367d9` | `11933cf1d91d` „pnode: terminate at peers of source” | dopełnienie poprzedniego |

Sam pierwszy commit wystarcza do naszego odtworzenia: jądro tylko z nim przechodzi przypadki pojedyncze
i test losowy. Dwóch pozostałych żaden mój test nie potrzebował. Usuwają pusty wskaźnik w tej samej funkcji
przy innych układach montaży i są w dzisiejszym upstreamie. Można je odrzucić osobno.
Zmienia się tylko `fs/pnode.c`.

## Testy

Test to statyczny program `D15-mnt/mnttest.c` uruchamiany jako `init` w QEMU (płyta `virt`, 4 rdzenie).
Odtwarza: współdzielony `/mnt`, dwie zygoty slave, aplikacje z własnymi przestrzeniami nazw, kolejność volda
z D13 (katalog sprawdzający, montaż, odmontowanie, właściwy katalog, montaż, `user` i `user_de`),
lustro `installd` w `/data_mirror`, `tmpfs` na `user` i `user_de` oraz podmontowanie danych pakietu na tym `tmpfs`.
Karta to obraz ext4 na ramdysku.

Stare jądro to `8c8dd64698c`, poprawione to `ba5fe4367d9`. Katalog `D15-mnt` zajmuje ok. 8 GB (budowy
i logi) i po przyjęciu poprawki można go usunąć.

1. **Pojedynczy przypadek (D13, jedna aplikacja):** stare pada za każdym razem, poprawione przechodzi.
2. **Zygota 32-bit bez D13:** aplikacja utworzona po zamontowaniu karty wywala stare jądro.
3. **Tryb z czasami jak przy starcie:** tabela wyżej. Poprawione: 2400 startów, 0 paniki. Z D13 żadnej przerwanej aplikacji.
4. **Obciążenie, poprawione jądro:** 4 warianty po 3000 sesji, razem ponad 350 tys. aplikacji, 0 paniki
   (starsza wersja testu, jeszcze bez lustra `installd`). Na starym jądrze panika w pierwszej sesji.
5. **Jądro debugujące** (lockdep, PROVE_RCU, DEBUG_LIST, DEBUG_SPINLOCK, DEBUG_MUTEXES, DEBUG_ATOMIC_SLEEP,
   DEBUG_OBJECTS, SLUB_DEBUG_ON, DEBUG_VM): 7 przypadków pojedynczych, 4 razy 600 sesji obciążenia,
   100 startów D13, 2 razy 1500 sesji losowych. Zero ostrzeżeń lockdep, list, slab i obiektów.
   Jedyne `WARNING` to dwa znane przy starcie (`scm-boot.h`, brak SCM w QEMU).
6. **Test losowy** (losowe montaże shared, slave i private w kilku przestrzeniach nazw):
   12 000 sesji na poprawionym jądrze (6 ziaren po 2000) i 12 000 na jądrze tylko z pierwszym commitem: 0 paniki.
   Stare jądro: 4 z 6 ziaren kończą się tą samą paniką w `propagate_one+0xa0`. Dwa pozostałe nie skończyły
   w limicie 15 minut i utknęły bez oopsa. Przyczyny utknięcia nie badałem.

## Porównanie z paniką na telefonie

**Nie da się porównać funkcji, przesunięcia ani adresu, bo z telefonu nie ma tekstu paniki.**
`pstore` był pusty (pliki `console-ramoops*` zawierają tylko komunikat „No such file”),
a `boot2.log` i `boot2-dmesg.log` urywają się przed jakimkolwiek oopsem.

Zgadza się to, co da się sprawdzić pośrednio:
- panika przychodzi kilka milisekund po ostatnim montowaniu karty (aplikacja czeka z odstępem do 1 ms),
- restart po 5 s pasuje do `CONFIG_PANIC_TIMEOUT=5`,
- z D13 pada za każdym razem (2 z 2), bez D13 startuje (w teście bez D13 panika jest dużo rzadsza),
- `fs/pnode.c` w jądrze z chwili awarii (budowa z 22.12, 18:47) i w `8c8dd` jest taki sam.

To mocne poszlaki, ale nie jest to dowód z telefonu.

## Inne poprawki upstream, których tu nie ma

Sprawdziłem listę commitów `fs/pnode.c` do wersji 5.4 oraz commit `11933cf`. Dla naszej ścieżki:

| Upstream | Opis | Decyzja |
|---|---|---|
| `88b368f27a09` | odmontowanie może zwrócić EBUSY przez montaże slave | nie pada, nie przeniesione |
| `1064f874abc0`, `570487d3faf2`, `99b19d16471e`, `296990deb389` | inny sposób układania montaży jeden pod drugim | zmiana zachowania, nie przeniesione |
| `d29216842a85` | limit liczby montaży | ochrona przed wyczerpaniem pamięci, nie ta awaria |
| poprawki dla `user namespaces` i `MNT_LOCKED` | | `CONFIG_USER_NS` jest wyłączone |

Nowszych commitów po 5.4 (poza `11933cf`) nie przejrzałem, bo GitHub odrzucił zapytanie (limit).
`fs/namespace.c` nie audytowałem w całości. Widzę, że `do_change_type()` nie sprawdza, czy montaż należy
do przestrzeni nazw wywołującego. Upstream to później dołożył. Nasza ścieżka tego nie dotyka.

## Jądro dla telefonu

- Źródło: `k19-d10` (`f51f9826403`, to co jest teraz wgrane wg `STAN.md`) plus zmiana `fs/pnode.c`,
  rozpakowane do `D15-mnt/src-d10fix`. Skrypt: `D15-mnt/build-phone.sh`.
- Obraz: `D15-mnt/build/kernel-d10/arch/arm64/boot/Image.gz-dtb`, 9 033 986 B,
  SHA-256 `543bc2c7114b0dd606eadebbc90559e94141a5f430dbc0263eb12d6f6a2e7260`.
- `.config`, `Module.symvers` (8042 symbole), `kernel.release` i DTB są identyczne jak w budowie D10,
  więc moduły na telefonie powinny się ładować jak dotąd.
- `boot.img` nie jest spakowany. Można wzorować się na `D10-calosc/scripts/pack.sh`.

## Ryzyka i sprawy otwarte

- **Obecne jądro na telefonie ma ten błąd także bez D13.** Przy starcie z kartą może to być rzadka panika
  (wąskie okno opisane wyżej). Z testu wynika też, że program 32-bitowy uruchomiony
  po zamontowaniu karty powinien wywalić telefon. Na telefonie tego nie sprawdzałem i nie należy tego robić
  dla próby. Bezpiecznie można to potwierdzić odczytem `mountinfo` procesu `zygote` 32-bit:
  w linii `/mnt/expand/...` będzie `shared:N master:M`.
- QEMU to nie telefon: inne sterowniki, 4 równe rdzenie, SELinux bez polityki, ramdysk zamiast szyfrowanej karty.
- Poprawionego jądra nikt jeszcze nie uruchomił na telefonie.
- Gałąź 24 (`work/kernel-24/src/fs/pnode.c`) ma to samo porównanie (linia 215). Nie zmieniałem jej.
  Warto przekazać tamtej sesji. Publiczna gałąź `lineage-19.1` też ma błąd.
- Źródła `android-19` (vold i Zygote) nadal zawierają łatki D13. Przed inną paczką z tych plików trzeba je zdjąć
  albo wgrać najpierw poprawione jądro.

## Jak powtórzyć (z `k19-port/D15-mnt`)

```
./mkinitrd.sh initrd2.gz
export INITRD=$PWD/initrd2.gz
./run.sh out-before/arch/arm64/boot/Image log.txt 4 "mode=min order=d13"     # panika
./run.sh out-after/arch/arm64/boot/Image  log.txt 4 "mode=min order=d13"     # "survived"
./matrix.sh out-after/arch/arm64/boot/Image logs2/x phone 4 150 600 "zygotes=2 fork=2" stock d13 volonly zygonly
```

Jądra QEMU buduje `build-qemu.sh` (przez `build-host/run-ubuntu`), jądro debugujące z trzecim argumentem `debug`.
Logi z tych przebiegów są w `D15-mnt/logs2` i `D15-mnt/logs`.
