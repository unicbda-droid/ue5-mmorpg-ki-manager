# 12 · Phase 4: UE5-Editor Smoke-Test & Performance (manuell/admin, kein Self-Kill)
Rolle: Admin/Doku | Tools: `nvidia-smi`, Logs, `git` (nur lesen)
Auftrag (3. Versuch): Dieser Controller läuft über `llama-server :8080` — **NICHT** `ai-rotate.sh ue5` und **NICHT** `llama-server` stoppen (würde den laufenden Agenten killen, siehe Versuch 2/step-12.log).
1) Dokumentiere den Ist-Stand für den Smoke-Test: prüfe gezielt, ob `~/LivingWorldMMO-code/Content/WorldPartition/Main_WP.umap`/Map-Assets vorhanden sind (`find ... -maxdepth 4 -type f | head`), ob `Saved/` Logs existieren, und welche T-02/T-03 Commits vorhanden sind (`git -C ~/LivingWorldMMO-code log --oneline -5`).
2) Erstelle/aktualisiere `logs/sandbox/step-12/ERGEBNIS.md` (klein): Status "SMOKE-TEST BLOCKIERT (manuell nötig)" mit Grund (VRAM-Rotation kollidiert mit llama-Agent), genaue manuelle Checkliste für den User/Admin: llama stoppen/starten mit User-CFG, `ai-rotate.sh ue5`/oder manuell VRAM frei, Editor `LivingWorld.uproject` laden, 1000 NPCs prüfen, 30-min/FPS/Frametimes/RAM-VRAM messen gegen T-01/T-02 Kriterien (`tasks/plan.md` nur per sed), Editor beenden, dann llama mit User-CFG neu starten; QK-03/QK-06 danach prüfen.
3) Keine großen Dateien lesen. Kein Editor starten. Keine Dienste stoppen/starten.
QK: nur Doku/Status konsistent; QK-03/QK-06 als "manuell ausstehend" markieren.
