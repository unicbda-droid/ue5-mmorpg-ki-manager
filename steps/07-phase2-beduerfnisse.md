# 07 · Phase 2: NPC-Bedürfnis-System Grundgerüst
Rolle: Code | Tools: C++ Komponente/Subsystem, UBT, `~/LivingWorldMMO-code`

**Kontextschutz:** Nur `sed -n '181,237p' tasks/code.md` (T-03 Spec) und `cat tasks/plan.md` (> 3 KB, OK) lesen. Keine großen Dateien, keine Verzeichnis-Listings; kleine Edits (< 1200 Tokens/Call).

Auftrag: Datenmodell + Prioritäten + Tick-Rate + Trigger-Zonen/Handlungs-Keys gemäß T-03 umsetzen; Debug-Log-Ausgabe für Werteänderung (`[LMNeedTrigger] NPC_<id> …`). Messpunkte (Bedürfnis-Verlauf, Entscheidungsquote, Notzustand < 10 %) dokumentieren. Bei unklarer Balance/Priorität: `ask` statt raten.
QK: QK-08, QK-11, `qa.sh` 6/6.
