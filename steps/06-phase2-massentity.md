# 06 · Phase 2: MassEntity-Test 1000 NPCs
Rolle: Code | Tools: C++ / MassEntity, UBT, `~/LivingWorldMMO-code`

**Kontextschutz:** Nur `sed -n '137,192p' tasks/code.md` (T-02 Spec, inkl. F-010 Plan B) und die selbst geschriebenen C++-Dateien lesen. Engine-Header/Quellcode **nie vollständig lesen**, nur `grep -n -m 10 "<Suchbegriff>" <Datei>` (Ursache F-011). Keine Verzeichnis-Listings; kleine Edits (< 1200 Tokens/Call).

**Entscheidung F-010 (bereits gestellt & gelöst — nicht erneut fragen):**
- `UMassRepresentationBase` existiert in UE 5.9 **nicht** → Spec-Klasse verwerfen.
- **Plan B:** LOD 0/1/2 über `FMassRepresentationFragment` / `FMassRepresentationLODFragment` (`EMassLOD::Type`) + eigener `ULMNPCRepresentationProcessor` / `LMNPCProcessor` für Simple-Skin/LOD-Logik; Distanzen aus `DefaultGame.ini` (5000/20000/50000 cm).
- `LivingWorld.Build.cs`: `MassCore` explizit, `MassEntity`, `MassRepresentation`, `MassLOD`.
- Spawn 1000 über `AMassSpawner`-Klassen-Array (Engine-Standard, Editor-Platzhalter).

**Verifizierte Engine-Fakten (bereits geprüft, nicht nachlesen):**
- `~/UnrealEngine/Engine/Plugins/Runtime/MassGameplay/Source/MassRepresentation/Public/MassRepresentationFragments.h`: `FMassRepresentationFragment`, `FMassRepresentationLODFragment` (`TEnumAsByte<EMassLOD::Type> LOD`), `FMassStaticRepresentationTag : FMassTag`, `FMassRepresentationParameters` (`EMassRepresentationType LODRepresentation[EMassLOD::Max]`).
- `EMassLOD::Type` hat 4 Werte (`High`, `Medium`, `Low`, `Max`); Spec nutzt 3 eigene Stufen (0/1/2) im `FLMNPCFragment`.
- MassEntity-Core: `MassEntity/Public/MassProcessingTypes.h`, `MassEntity/Public/MassEntitySubsystem.h` (nur `grep -n -m 10`).
- Build: `RunUBT.sh LivingWorldEditor Linux Development -project=.../LivingWorld.uproject`.

**VRAM-Regel:** Kein UE5-Editor/UnrealEditor-Cmd starten (llama-server Auto-Fit ~15 GB). Performance-Messpunkte (Frame-Time/Draw-Calls/Speicher) + Log-Format dokumentieren; Laufzeit-Smoke-Test in Schritt 12.

**F-012 Fortsetzung (wichtig):** Ein vorheriger Lauf hat bereits 4 untracked Dateien in `~/LivingWorldMMO-code` erzeugt: `Source/LivingWorld/Public/LMNPCFragment.h`, `LMNPCTag.h`, `LMNPCProcessor.h`, `Private/LMNPCProcessor.cpp`. **Diese nicht neu schreiben** — erst `git status --short` + gezielt diese 4 Dateien lesen, Tag-Name vereinheitlichen (`ULMNPC` vs `ULMNCTag` in `LMNPCTag.h` / `LMNPCProcessor.cpp`), dann fehlende Dateien ergänzen.

Auftrag: MassEntity-Prototyp gemäß T-02 + Plan B fertigstellen (`LMNPCSpawner.h/.cpp`, `LMNPCRepresentation.h/.cpp`, `Config/DefaultGame.ini`, `Build.cs`), mit UBT bauen (`RunUBT.sh LivingWorldEditor Linux Development -project=.../LivingWorld.uproject`), Fehler bereinigen, Messpunkte in `logs/step-6.log` + kleiner Ergänzungsblock bei T-02 in `tasks/code.md` dokumentieren, klein committen (`feat: MassEntity 1000 NPCs (Plan §26 T-02, F-010 Plan B)`). Keine Artefakte committen. Bei erneutem Zeitmangel: lieber sauberen Zwischenstand committen + `ask`, als unfertig abbrechen.

QK: QK-08 (Build Exit 0) + Akzeptanz T-02 (1000 NPCs, keine Crashs), `git status` ohne Artefakte, `qa.sh` 6/6.
