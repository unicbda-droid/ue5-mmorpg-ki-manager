# 05 · Phase 2: World Partition Map — C++ + Config (Editor-Asset später)
Rolle: Code | Tools: `tasks/code.md`, UBT, `Config/DefaultEngine.ini`, `~/LivingWorldMMO-code`

**Kontextschutz:** Nur `sed -n '78,124p' tasks/code.md` (T-01 Spec), `cat ~/LivingWorldMMO-code/Config/DefaultEngine.ini` und die selbst geschriebenen C++-Dateien lesen. **NIEMALS** UE5-Engine-Header/Quellcode (> 5 KB) vollständig lesen (Ursache F-009) — nur `grep -n -m 10`. Keine Verzeichnis-Listings; kleine Edits (< 1200 Tokens/Call).

**Verifizierte Fakten (bereits geprüft, nicht nachlesen):**
- UE 5.9 Default `FSpatialHashRuntimeGrid`: `CellSize=12800` (=128 m), `LoadingRange=25600` — passt zu Spec `CellSize=12800` (kein Grid-Override nötig).
- `BaseEngine.ini:363`: `DefaultWorldPartitionHLODLayer=/Engine/Maps/Templates/HLODs/HLODLayer_Instanced.HLODLayer_Instanced`.
- Gültige Config-Sections: `[/Script/Engine.WorldPartitionSettings]` und `[/Script/Engine.WorldPartitionRuntimeSpatialHash]` (`bEnableZCulling=True`).
- **VRAM-Regel:** Kein UE5-Editor/UnrealEditor-Cmd in diesem Schritt starten (llama-server Auto-Fit belegt ~15 GB). `.umap`/Landscape sind Editor-Assets und werden in Schritt 12 (nach `ai-rotate.sh ue5`) angelegt; hier nur C++-Klassen + Config + kurze Editor-Anleitung in `tasks/code.md` bei T-01 ergänzen.

Auftrag: In `~/LivingWorldMMO-code` (Branch `feat/code`) gemäß T-01 umsetzen:
1. `Source/LivingWorld/Public|Private/LMWorldSettings.h|.cpp` — `ALMWorldSettings : AWorldSettings` mit `MapWidthMeters=1000`, `MapHeightMeters=1000`, `DefaultNPCCapacity=1000`, `bEnableNeedSystem`, `NeedEvalIntervalSeconds`, `UtilityReevalSeconds`, `UPROPERTY(Config, EditAnywhere, Category="LivingWorld")`.
2. `LMStreamingDebugActor.h|.cpp` — `Tick()` misst Frame-Delta, loggt `[LMStreamingDebug] Hitch > 100ms bei t=<X>s` bei >100 ms.
3. `LMTestZoneActor.h|.cpp` — `ZoneIndex` (0–3), `bDrawDebug`, Sichtweiten-Radius.
4. `Config/DefaultEngine.ini` — WP-Settings + HLOD-Layer ergänzen (bestehende AndroidFileServer-Section nicht löschen, keine Secrets hinzufügen).
5. Mit UBT bauen (`RunUBT.sh LivingWorldEditor Linux Development -project=.../LivingWorld.uproject`), Fehler bereinigen, klein committen (`feat: World Partition Grundgerüst (Plan §26 T-01)`). Keine Binaries/Intermediate/Saved committen.

QK: QK-08 (Build Exit 0), QK-12 (Rollen-Trennung), `git status` ohne Artefakte, `qa.sh` 6/6.
