# 06 · Phase 2: MassEntity-Test 1000 NPCs
Rolle: Code | Tools: C++ / MassEntity, UBT, `~/LivingWorldMMO-code`

**Kontextschutz:** Nur `sed -n '125,180p' tasks/code.md` (T-02 Spec) und betroffene C++/Config-Dateien gezielt lesen. Keine großen Dateien, keine Verzeichnis-Listings; kleine Edits (< 1200 Tokens/Call).

Auftrag: MassEntity-Prototyp für 1000 NPCs gemäß T-02 umsetzen (LOD 3 Stufen, Instanced/Simple-Skin-Rendering); Frame-Time / Draw-Calls / Speicher messen und in `logs/step-6.log` + `tasks/code.md` (kleiner Ergänzungsblock bei T-02) dokumentieren. Kein Blind-Raten bei unbekannten MassEntity-APIs: `grep` in `~/UnrealEngine/Engine/Plugins/Runtime/MassEntity/`, sonst `ask`.
QK: QK-08 + Akzeptanzkriterien T-02 (1000 NPCs, keine Crashs), `qa.sh` 6/6.
