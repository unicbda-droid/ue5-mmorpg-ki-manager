# 07 · Phase 2: NPC-Bedürfnis-System Grundgerüst
Rolle: Code | Tools: C++ Komponente/Subsystem, UBT, `~/LivingWorldMMO-code`

**Kontextschutz:** Nur `sed -n '201,257p' tasks/code.md` (T-03 Spec, Zeilen nach T-02-Ergänzung verschoben) und `cat tasks/plan.md` (> 3 KB, OK) lesen. Keine großen Dateien, keine Verzeichnis-Listings; kleine Edits (< 1200 Tokens/Call).

**Output-/Timeout-Schutz (F-013/F-014):** Kein einzelner `Write`/`Edit` > ~3000 Tokens; große `.cpp` in 2–3 kleine Blöcke aufteilen. Nach **jeder** Dateigruppe sofort `git add` + Zwischenstand-Commit auf `feat/code`, damit ein 45-min-Timeout nie Arbeit verliert. Bei Zeitmangel: lieber sauberen Zwischenstand committen + `ask`, als unfertig abbrechen.

Auftrag: Datenmodell + Prioritäten + Tick-Rate + Trigger-Zonen/Handlungs-Keys gemäß T-03 umsetzen; Debug-Log-Ausgabe für Werteänderung (`[LMNeedTrigger] NPC_<id> …`). Messpunkte (Bedürfnis-Verlauf, Entscheidungsquote, Notzustand < 10 %) dokumentieren. Mit UBT bauen (`RunUBT.sh LivingWorldEditor Linux Development -project=.../LivingWorld.uproject`), `Result: Succeeded` + `EXIT=0` prüfen. Bei unklarer Balance/Priorität: `ask` statt raten.
QK: QK-08, QK-11, `qa.sh` 6/6.
