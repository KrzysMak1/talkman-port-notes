# Aktualizacja grafów graphify – 14.12.2026
- Neon (13.12) przerwany po 4 min; Sonnet w Antigravity: limit (reset za ~115 h). Aktualizację AST wykonał Opus bezpośrednio.
- Graf 1 graphify-out: `graphify update .` 14.12 16:21 – zawiera nowe pliki rund (np. camera/windows_arc/talkman_arc_hal_lsc.h z E1).
- Graf 2 graphify-out-src: build_src_graph.py 16:24 – 145 016 węzłów, 435 229 krawędzi.
- Graf 3 graphify-out-full: `GRAPHIFY_OUT=graphify-out-full graphify update .` z ignore graphifyignore.full (tymczasowo podmienionym i przywróconym) 16:25 – 76 282 węzły, 160 163 krawędzie.
- Kopie poprzednich graph.json: backup/.
- NIE zrobiono: przebiegu semantycznego nowych .md (wymaga modelu; Neon/Sonnet bez limitu). Dokumenty .md z rund 12–14.12 są w grafach tylko jako pliki, bez ekstrakcji treści.
