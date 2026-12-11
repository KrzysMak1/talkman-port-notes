# Do zlecenia Codexowi 30.11 (limit do 01:03)

Decyzja właściciela 29.11: tych zadań nie robi Claude, tylko Codex jutro.

1. `prompts/tests.md` — nieaktualne testy narzędzi, szybka seria aparatu po wgraniu (`--series smoke`), testy aparatu w `regress/talkman_regress.py`.
3. `prompts/ims.md` — PILNE: pętla awarii `com.android.phone` (IMS bridge, „multiendpoint interface is already open”) na v16.
2. `prompts/ui2.md` — ekran ustawień, zoom, samowyzwalacz, stany wskaźnika ostrości; lista zrzutów do zrobienia na telefonie.

Uruchomienie z katalogu `work` (piaskownica Codexa zapisuje tylko pod katalogiem startu):

    node ~/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs task --background --write --fresh --effort medium "$(cat small2-20261129/prompts/tests.md)"
    node ~/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs task --background --write --fresh --effort medium "$(cat small2-20261129/prompts/ui2.md)"
    node ~/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs task --background --write --fresh --effort high "$(cat small2-20261129/prompts/ims.md)"
