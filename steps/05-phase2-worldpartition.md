# 05 · Phase 2: World Partition Map anlegen
Rolle: Code | Tools: `tasks/code.md`, UBT, `Config/DefaultEngine.ini`, `~/LivingWorldMMO-code`

**Kontextschutz:** Nur `sed -n '78,124p' tasks/code.md` (T-01 Spec) und die betroffene Config-Datei lesen. Keine großen Dateien, keine Verzeichnis-Listings; kleine Edits (< 1200 Tokens/Call).

Auftrag: World-Partition-Map gemäß T-01-Spec anlegen/konfigurieren (Zellgröße 1 km², Streaming/HLOD, Spawn-Regeln, 4 Test-Ladezonen). Änderung klein und mit Plan-Referenz in `feat/code` committen (`git status` ohne Artefakte). Unbekannte UE5-Config-Keys: erst `grep` in `~/UnrealEngine/Engine/Config/` oder Doku, nicht raten; bei Zielkonflikt `ask`.
QK: QK-08, QK-12; `qa.sh` 6/6.
