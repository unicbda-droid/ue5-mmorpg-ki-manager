# Code / Build Aufgaben (Terminal 2 — Cloud)

Zuständig: Umsetzung in `~/LivingWorldMMO` / Worktree `~/LivingWorldMMO-code`.

> **Technische Spec für Phase 2 (Terminal 2 — Code-Agent).**
> Abgeleitet aus `tasks/plan.md` (Tickets T-01…T-06), MMORPG-Plan.md §26 (Phase 2, Schritte 17–20) und §51 (autonomer Betrieb).
> Zielprojekt: `LivingWorld` (UE5). Modul: `Source/LivingWorld/`. Worktree-Branch: `feat/code` (nie `main`).
> **Diese Datei ist Spezifikation — keine C++-Dateien in diesem Schritt.**

## Konventionen

- **Klassen-Prefix:** `LM` (LivingWorldMMO). Basis-Klassen aus UE5 (`AWorldSettings`, `AActor`, `UObject` …).
- **Modul-Pfad:** `Source/LivingWorld/` + `Source/LivingWorld.Target.cs` / `LivingWorldEditor.Target.cs`.
- **Module:** `LivingWorld` (Runtime), `LivingWorldEditor` (Editor-Only). Abhängigkeiten in `LivingWorld.Build.cs` ergänzen.
- **Naming:** Klassen `LM*`, Enums/Structs `LM*`, Subsysteme `ULM*Subsystem`, Config-Keys `LW.*`.
- **Kein Hardcoding:** Pfade/Parameter über `Config/`-Keys oder `UPROPERTY(EditAnywhere)`.
- **Lizenzen:** Nur Open Source/Free (CC0/MIT/Apache/GPL). Quixel nur mit Lizenz-Notiz (kostenlos nur für UE5-Nutzung).

## Globale Konfiguration

### `Config/DefaultEngine.ini` (World Partition + Streaming)

```ini
[/Script/Engine.WorldPartitionSettings]
bEnableWorldPartition=True
RuntimeGridLevel=1
CellSize=12800            ; 128 m
bEnableStreaming=True
StreamingGenerationTrigger=1
bBuildHLOD=True
HLODLayerPath=(LayerName="MainLayer", CellSize=25600)  ; 256 m HLOD-Zelle

[/Script/Engine.Engine]
+GameDefaultMap=/Game/Maps/LW_WorldPartition
+EditorStartupMap=/Game/Maps/LW_WorldPartition
```

### `Config/DefaultGame.ini` (Spieldaten / Log-Stufen)

```ini
[/Script/LivingWorld.LMWorldSettings]
MapWidthMeters=1000
MapHeightMeters=1000
DefaultNPCCapacity=1000
bEnableNeedSystem=True
NeedEvalIntervalSeconds=5.0
UtilityReevalSeconds=5.0

[/Script/Engine.LogFiles]
GlobalVerboseLogLevel=Log
NetVerbosity=All
```

### `Config/DefaultGameUserSettings.ini` (Test-/Mess-Konfig)

```ini
[/Script/Engine.GameUserSettings]
FrameRateCap=0            ; 0 = ungedrosselt (Für FPS-Messungen)
bUseDynamicRes=False
sg.ResolutionQuality=100
```

### `Source/LivingWorld/LivingWorld.Build.cs` (Modul-Abhängigkeiten)

```csharp
PublicDependencyModuleNames.AddRange(new string[] {
  "Core", "CoreUObject", "Engine", "InputCore",
  "MassEntity", "MassSpawner", "MassNavigation", "MassRepresentation",
  "WorldPartition", "Landscape", "NavigationSystem",
  "AIModule", "GameplayTasks", "EnhancedInput"
});
```

> Hinweis: `MassEntity`-Module je nach UE5-Version (`Mass`, `MassEntity`, `MassRepresentation`, `MassSpawner`, `MassNavigation`). Genaue Version in Schritt 4 verifizieren.

---

## T-01 · World-Partition-Test-Map 1 km² (Schritt 17)

**Ziel:** 1000 m × 1000 m World-Partition-Map mit Streaming + HLOD, prozeduralem Terrain, 4 Test-Ladezonen, Spawn-Point + Referenz-Cluster.

### Dateien (neu in `~/LivingWorldMMO-code`)
| Pfad | Zweck |
|---|---|
| `Source/LivingWorld/Public/LMWorldSettings.h` | `ALMWorldSettings : AWorldSettings` — Map-Parameter (Größe, NPC-Kapazität, Need-Flags) |
| `Source/LivingWorld/Private/LMWorldSettings.cpp` | Implementierung |
| `Source/LivingWorld/Public/LMStreamingDebugActor.h` | `ALMStreamingDebugActor : AActor` — Laufzeit-Messung Streaming-Hitches |
| `Source/LivingWorld/Private/LMStreamingDebugActor.cpp` | Tick-Messung, Hitch-Erkennung > 100 ms |
| `Source/LivingWorld/Public/LMTestZoneActor.h` | `ALMTestZoneActor : AActor` — markiert 4 Sub-Divisions/Ladezonen |
| `Source/LivingWorld/Private/LMTestZoneActor.cpp` | Zonen-Visualisierung + Sichtweiten-Check |
| `Content/Maps/LW_WorldPartition.umap` | Test-Map (Editor-Asset) |
| `Content/Landscape/LW_Landscape_Terrain.*` | Prozedurales Terrain (Landscape-Material, Editor-Asset) |

### Klassen & Keys
- `ALMWorldSettings : AWorldSettings`
  - `MapWidthMeters` / `MapHeightMeters` (Default 1000)
  - `DefaultNPCCapacity` (Default 1000)
  - `bEnableNeedSystem`, `NeedEvalIntervalSeconds`, `UtilityReevalSeconds`
  - `UPROPERTY(Config, EditAnywhere, Category="LivingWorld")` → liest `[/Script/LivingWorld.LMWorldSettings]`
- `ALMStreamingDebugActor : AActor` — `Tick()` misst Delta-time; meldet Hitch wenn Frame > 100 ms.
- `ALMTestZoneActor : AActor` — `ZoneIndex` (0–3), `bDrawDebug` (Sichtweiten-Radius).

### Konfig-Keys (siehe Global Config oben)
`WorldPartitionSettings.CellSize=12800`, `bEnableStreaming=True`, `HLODLayerPath`.

### Erwartete Log-Ausgabe
```
[LMStreamingDebug] Map geladen: 1000x1000 m, CellSize=128m
[LMStreamingDebug] Zone 0..3 aktiv, Sichtweite gecheckt
[LMStreamingDebug] Hitch > 100ms bei t=<X>s Zone=<Y>   (sollte NICHT auftreten)
[LMWorldSettings] NPC-Kapazität=1000, Need-System=bTrue
LogWorldPartition: Display: Streaming-Stats ohne Fehler
```

### Akzeptanz (aus plan.md T-01)
- Map lädt komplett; Durchlaufen über volle 1 km² ohne Hitches > 100 ms.
- World-Partition-Stats ohne Fehlermeldungen.
- 4 Sub-Divisions mit Test-Ladezonen markiert; Spawn-Point + 1 Referenz-Cluster (Gebäude) als Maßstabs-Set.

### Messpunkte
FPS (1080p/Medium), RAM/VRAM-Spitze, Streaming-Hitch-Zeit, Cold-Start-Ladezeit.

### Editor-Anleitung (Assets werden in Schritt 12 angelegt — hier nur die Reihenfolge)
1. Map mit Window-Mode **World Partition** anlegen: `Content/Maps/LW_WorldPartition` (Editor:
   File → New Level → Template *Empty Open World*). Die `LMWorldSettings`-Defaults kommen aus
   `DefaultEngine.ini` (`[/Script/LivingWorld.LMWorldSettings]`) — kein WorldSettings-Asset nötig.
2. **HLOD-Layer:** `DefaultWorldPartitionHLODLayer` ist bereits in `DefaultEngine.ini` gesetzt
   (`/Engine/Maps/Templates/HLODs/HLODLayer_Instanced`); im Editor unter WorldSettings → *HLOD
   Layer* nur die Instanz bestätigen.
3. **Streaming-Debug:** `ALMStreamingDebugActor`-Instanz in die Map platzieren (Platzhalter-Icon).
4. **Testzonen:** 4× `ALMTestZoneActor` (ZoneIndex 0–3) in die Map platzieren — in Schritt 12
   automatisch/namentlich ausgeführt.
5. Map speichern; HLOD-Build-Test (`Build HLODs`) erst in Schritt 12/13.

---

## T-02 · MassEntity-Test 1000 NPCs (Schritt 18, Skalierung 10×)

**Ziel:** 1000 NPC-Entitäten via MassEntity auf T-01-Map, Instanced/Simple-Skin-Rendering, 3-stufiges LOD-Konzept, Wander-Processor anbindbar an Utility-AI (T-03).

### Dateien (neu)
| Pfad | Zweck |
|---|---|
| `Source/LivingWorld/Public/LMNPCFragment.h` | `FLMNPCFragment` — NPC-Daten (Bedürfnis-Referenz, Ziel, LOD-Stufe) |
| `Source/LivingWorld/Public/LMNPCTag.h` | `FLMNPCTag` — MassEntity-Typen-Tag für NPC-Entitäten (UHT: F-Prefix für USTRUCT ohne UObject-Basis) |
| `Source/LivingWorld/Public/LMNPCProcessor.h` | `ULMNPCProcessor : UMassProcessor` — Wander-Bewegung |
| `Source/LivingWorld/Private/LMNPCProcessor.cpp` | Processor-Logik |
| `Source/LivingWorld/Public/LMNPCSpawner.h` | `ALMNPCSpawner : AActor` — spawnt 1000 Entitäten |
| `Source/LivingWorld/Private/LMNPCSpawner.cpp` | Spawner + Observer |
| `Source/LivingWorld/Public/LMNPCRepresentation.h` | *(F-010 Plan B)* `FLMNPCLODFragment : FMassFragment` + `ULMNPCRepresentationProcessor : UMassProcessor` — LOD/Instanced-Skin ueber MassRepresentation-Plugin |
| `Source/LivingWorld/Private/LMNPCRepresentation.cpp` | LOD-Rendering / Simple-Skin-Wechsel |

### Klassen & Keys
- `FLMNPCFragment` (MassFragment): `NeedValues[5]` (0–100), `TargetLocation`, `LODLevel` (0=voll/1=vereinfacht/2=gebacken), `bActive`.
- `FLMNPCTag` (USTRUCT, MassType): Identifiziert NPC-Entitäten.
- `ULMNPCProcessor : UMassProcessor` — liest `FLMNPCFragment`, schreibt Zielposition; anbindbar an Utility-AI-Score (T-03).
- `ALMNPCSpawner : AActor` — `SpawnCount` (Default 1000), `SpawnRadius`.
- **F-010 Plan B (freigegeben):** `UMassRepresentationBase` existiert in UE 5.9 nicht. LOD-Stufen 0/1/2 ueber `FMassRepresentationFragment` / `FMassRepresentationLODFragment` (`EMassLOD::Type`) + eigenen `ULMNPCRepresentationProcessor` + `DefaultGame.ini`-Distanzen (5000/20000/50000 cm). `Build.cs`: `MassCore` explizit, `MassEntity`, `MassRepresentation`, `MassLOD`. Spawn via `AMassSpawner`-Klassen-Array (Editor-Platzhalter).

### LOD-Konzept (Spec, 3 Stufen)
| Stufe | LOD | Cull-Distanz | Rendering |
|---|---|---|---|
| 0 | Voll | 0–50 m | Simple-Skin-Mesh |
| 1 | Vereinfacht | 50–200 m | Reduzierte Meshes |
| 2 | Gebacken | 200–500 m | Impostor/Billboard |

### Konfig-Keys (`DefaultGame.ini`)
```ini
[/Script/LivingWorld.LMNPCSpawner]
SpawnCount=1000
LODCullDistances=(5000,20000,50000)   ; cm
bUseInstancedSkinning=True
```

### Erwartete Log-Ausgabe
```
[LMNPCSpawner] Spawned 1000 NPC-Entitäten in <X>s
[LMNPCProcessor] Tick: 1000 Entitäten, Updates/s=<Y>
[LMNPCRepresentation] LOD0=<n0> LOD1=<n1> LOD2=<n2> (gecullt=<nc>)
LogMass: Display: 30-min-Lauf ohne Entity-Korruption/Crash
```

### Akzeptanz (aus plan.md T-02)
- 1000 NPCs gleichzeitig auf T-01-Map aktiv.
- ≥ 30 FPS im dichtesten Cluster.
- 30-Minuten-Lauf ohne Entity-Korruption/Crash.

### Messpunkte
CPU-Game-Thread-Frametime, GPU-Frametime, Updates/s, Speicher pro 1000 Entitäten.

### Umsetzungsstand (Schritt 06, 2026-12-29, F-010 Plan B / F-013 / F-014)
- **UBT-Build:** `RunUBT.sh LivingWorldEditor Linux Development -project=.../LivingWorld.uproject` → `Result: Succeeded`, `EXIT=0` (Verifikation 02:25 Uhr nach agentischem Build).
- **Commits auf `feat/code`** (inkrementell, 454 Zeilen / 10 Dateien, Worktree sauber):
  `354001f` LODFragment+Representation-Header · `4681b1f` Representation-Impl · `b3eba60` Fragmente/Tag/Wander-Processor/Batch-Spawn · `fb3ea57` DefaultGame.ini · `901e3cd` UHT-Tag-Prefix `FLMNPCTag`, struct-Forwarddecls, `TConstArrayView`.
- **Konfiguration `Config/DefaultGame.ini`:** `SpawnCount=1000`, `SpawnRadius=20000`, `LODCullDistances=5000.0,20000.0,50000.0`, `bUseInstancedSkinning=True`.
- **Laufzeit-Messpunkte (Log-Kategorien im Code):** `[LMNPCSpawner] Spawned %d NPC-Entitäten in %.3fs` · `[LMNPCProcessor] Tick: %d Entitäten, Updates/s=%.1f` · `[LMNPCRepresentation] LOD0=%d LOD1=%d LOD2=%d (gecullt=%d)`.
- **Noch offen (Laufzeit-/Editor-Verifikation, nicht im Build):** 30-min-Lauf, ≥ 30 FPS im dichtesten Cluster und GPU/CPU-Frametime werden mit Editor-Start (Schritt 12, nach `ai-rotate.sh ue5`) gemessen; `DefaultGame.ini` ohne abschließenden Zeilenumbruch (kosmetisch, von UBT akzeptiert).
- **QA:** `scripts/qa.sh` → 6/6 bestanden (QK-01…QK-06, 2026-12-29); Messpunkte-Spezifizierung (4 Spec-Punkte → Log-Kategorien/Schritt 12) in `logs/step-6.log` dokumentiert.

---

## T-03 · NPC-Bedürfnis-System: Datenmodell + Utility-AI (Schritt 18)

**Ziel:** Bedürfnisse `Hunger`, `Durst`, `Energie`, `Sozial`, `Unterkunft` (Skala 0–100, Decay pro Typ). Utility-Scoring `Score = Gewicht × (100 − Wert)`, Neubewertung alle 5 s. Erste 3 Bedürfnisse trigger-fähig (Speise-/Wasser-/Schlafplatz). Debug-Ausgabe Log + On-Screen.

### Dateien (neu)
| Pfad | Zweck |
|---|---|
| `Source/LivingWorld/Public/LMNeedType.h` | `ELMNeedType` Enum + `FLMNeedDef` (Decay/Gewicht) |
| `Source/LivingWorld/Public/LMNeedComponent.h` | `ULMNeedComponent : UActorComponent` — Werte + Decay |
| `Source/LivingWorld/Private/LMNeedComponent.cpp` | Implementierung |
| `Source/LivingWorld/Public/LMUtilityAI.h` | `ULMUtilityAI : UObject` — Scoring + Entscheidungs-Log |
| `Source/LivingWorld/Private/LMUtilityAI.cpp` | Scoring-Formel, Neubewertung 5 s |
| `Source/LivingWorld/Public/LMNeedTriggerZone.h` | `ALMNeedTriggerZone : AActor` — Speise-/Wasser-/Schlafplatz |
| `Source/LivingWorld/Private/LMNeedTriggerZone.cpp` | Zonen-Trigger + Handlungs-Keys |
| `Source/LivingWorld/Public/LMNeedDebugActor.h` | `ALMNeedDebugActor : AActor` — On-Screen + Log |
| `Source/LivingWorld/Private/LMNeedDebugActor.cpp` | Debug-Ausgabe |

### Klassen & Keys
- `ELMNeedType { Hunger, Durst, Energie, Sozial, Unterkunft }`
- `FLMNeedDef { DecayRatePerSec, Weight, ThresholdCritical=10, ThresholdLow=20 }`
- `ULMNeedComponent : UActorComponent`
  - `Values[ELMNeedType]` (0–100), `DecayRates[ELMNeedType]`
  - `Tick()` → Decay; `Satisfy(ELMNeedType, float)` → Wert erhöhen
- `ULMUtilityAI : UObject`
  - `ComputeScore(FLMNeedDef, float Value) -> float` = `Weight × (100 − Value)`
  - `EvaluateAll()` → bestes Handlungs-Key; Neubewertung alle 5 s (Timer)
- `ALMNeedTriggerZone : AActor` — `NeedType`, `SatisfyAmount`, `HandlungsKey` (z. B. `Eat`, `Drink`, `Sleep`).

### Konfig-Keys (`DefaultGame.ini`)
```ini
[/Script/LivingWorld.LMNeedComponent]
NeedEvalIntervalSeconds=5.0
DecayRates=(Hunger=0.8,Durst=1.0,Energie=0.5,Sozial=0.3,Unterkunft=0.2)  ; pro Sek.
Weights=(Hunger=1.0,Durst=1.0,Energie=0.9,Sozial=0.6,Unterkunft=0.5)
CriticalThreshold=10
LowThreshold=20
bDebugOnScreen=True
```

### Erwartete Log-Ausgabe
```
[LMUtilityAI] NPC_<id> Score Hunger=<x> Durst=<y> Energie=<z> → HandlungsKey=<Eat|Drink|Sleep>
[LMUtilityAI] Neubewertung alle 5s, NPC_<id> Zustand=<Ok|Notstand>
[LMNeedDebug] On-Screen: NPC_<id> Werte H=<..> D=<..> E=<..> S=<..> U=<..>
[LMNeedTrigger] NPC_<id> erreicht Zone=<Speise|Wasser|Schlaf> → HandlungsKey=<..>
```

### Akzeptanz (aus plan.md T-03)
- 100 NPCs versorgen sich an einem Sim-Tag selbstständig (alle Bedürfnisse bleiben > 20 %).
- Entscheidungs-Log pro NPC nachvollziehbar.
- Erste 3 Bedürfnisse (Hunger/Durst/Energie) implementierfähig: Trigger-Zonen + Handlungs-Keys.

### Messpunkte
Bedürfnis-Verlauf pro NPC (stündlich), Entscheidungsquote, Anteil NPCs im Notzustand (< 10 %).

---

## T-04 · 10-Spieler-LAN-Multiplayer-Test (Schritt 19)

**Ziel:** Dedicated-Server-LAN (offline) für 10 Clients + 100 replizierte NPCs (aus T-02); Verbindung, Spawn, Bewegung, Chat-Sync; 30 min stabil, keine Sim-Divergenz.

### Dateien (neu)
| Pfad | Zweck |
|---|---|
| `Source/LivingWorld/Public/LMNetworkDebugActor.h` | `ALMNetworkDebugActor : AActor` — Ping/Bandbreite/Divergenz messen |
| `Source/LivingWorld/Private/LMNetworkDebugActor.cpp` | Statistik-Sammlung + Log |
| `Source/LivingWorld/Private/LMChatComponent.cpp` | Chat-Sync-Test (Client→Server→Broadcast) |
| `Scripts/lw_lan_test.sh` | Start: 1 Dedicated-Server + 10 Clients (lokal, offline) |
| `Docs/T04_LanTest.md` | Kurzdoku: Start-Reihenfolge, Client-Args |

### Klassen & Keys
- Dedicated-Server: `LivingWorldEditor Target` + `-server -lanplay -port=7777` (Doku, kein Code).
- `ALMNetworkDebugActor` — `PingP50/PingP95`, `BandwidthPerClient`, `DivergenzCounter` (NPC-Replikation).
- Chat: `UMassGameplayChatExtension` o.ä. (je nach Plugin-Verfügbarkeit; notfalls `APlayerController::Say`).
- NPCs: Replikation nur der relevanten Entitäten über Mass-Replication oder simplen Actor-Proxy (Spec in Schritt 4 verifizieren).

### Konfig-Keys (`DefaultEngine.ini` / `DefaultGame.ini`)
```ini
[/Script/Engine.NetDriver]
MaxTickRate=60
NetMaxBandwidthVelocity=10000000
[/Script/LivingWorld.LMNetworkDebug]
bRecordPingStats=True
bCheckDivergence=True
```

### Erwartete Log-Ausgabe
```
[LWNet] Server gestartet: Port=7777, Map=LW_WorldPartition
[LWNet] Client <n> verbunden, Spawn ok (<X>s)
[LWNet] Ping p50=<a>ms p95=<b>ms (Ziel: p95<100)
[LWNet] Divergenz-Zähler NPCs=<0> (sollte 0 bleiben)
```

### Akzeptanz (aus plan.md T-04)
- 30 min stabil mit 10 Spielern; LAN-Latenz p95 < 100 ms; keine Sim-Divergenz bei NPCs.

### Messpunkte
Ping p50/p95, Bandbreite pro Client, Server-Frametime, Divergenz-Zähler.

---

## T-05 · Erster Haus-Bau-Test (Schritt 20)

**Ziel:** Bau-Stufen-Spec (Fundament → Wände → Dach → Türen/Fenster, je 1 Schritt), Platzierung mit Snap-Preview + Abbau (50 % Ressourcen zurück); 1 Test-Haus von 1 Spieler bauen lassen; Doku mit Screenshots ins Repo.

### Dateien (neu)
| Pfad | Zweck |
|---|---|
| `Source/LivingWorld/Public/LMBuildingComponent.h` | `ULMBuildingComponent : UActorComponent` — Bau-Stufen, Snap, Abbau |
| `Source/LivingWorld/Private/LMBuildingComponent.cpp` | Stufenlogik + Ressourcen-Rückerstattung |
| `Source/LivingWorld/Public/LMBuildingPiece.h` | `ALMBuildingPiece : AStaticMeshActor` — Platzierungs-Preview + Kollision |
| `Source/LivingWorld/Private/LMBuildingPiece.cpp` | Snap-Preview-Mesh, Ghost-Material, Kollisions-Check |
| `Docs/T05_BuildTest.md` | Kurzdoku + Screenshots des Test-Hauses |
| `Content/LivingWorld/Buildings/` | Platzhalter-Bausteine (CC0/MIT-Assets, z. B. Quaternius) |

### Klassen & Keys
- `ULMBuildingComponent` — `CurrentStage` (Enum `ELMBuildStage`: Foundation→Walls→Roof→DoorsWindows), `PlacePiece()`, `RemovePiece()` (50 % zurück), `ValidateStage()`.
- `ALMBuildingPiece` — Ghost-Preview (`bPreview`), `SnapTarget` (Grid/Socket), `OnStageComplete` Delegate.
- Ressourcen: Kosten pro Piece (Tabelle in `DefaultGame.ini`), Rückerstattung 50 % beim Abbau.
- Kollisions-Check: `ValidateStage()` prüft Überlappung + Statik vor `StageComplete`.

### Konfig-Keys (`DefaultGame.ini`)
```ini
[/Script/LivingWorld.LMBuilding]
RefundRate=0.5
bSnapToGrid=True
GridSize=100.0
[/Script/LivingWorld.LMBuildCosts]
Cost_Foundation=10
Cost_Wall=5
Cost_Roof=8
Cost_DoorWindow=3
```

### Erwartete Log-Ausgabe
```
[LWBuild] Stage=Foundation, Pieces=4, Ressourcen=-40
[LWBuild] Snap ok, Preview gültig
[LWBuild] Stage=Walls complete
[LWBuild] Abbau: +20 Ressourcen (50%)
[LWBuild] Test-Haus fertig in <X>min (Ziel: <10)
```

### Akzeptanz (aus plan.md T-05)
- Haus steht stabil (Kollisions-Check ok); Abbau funktioniert; Build-Dauer < 10 min.

### Messpunkte
Zeit pro Bauschritt, Piece-Count, Frame-Drops im Bau-Modus.

---

## T-06 · Autonomer Betriebs-Loop (aus §51, begleitend)

**Ziel:** Test-Ergebnisse, Logs, Screenshots → GitHub `unreal-engine-build-log`; Fehler-Loop definieren (Loganalyse → Fix-Versuch → Retry max 3× → sonst Doku im Repo); nach Erfolg je Ticket nächstes Phase-2-Ticket abarbeiten.

### Dateien (neu)
| Pfad | Zweck |
|---|---|
| `Scripts/lw_ci_loop.sh` | Orchestriert: Build → Test → Log/Screenshot-Upload → Retry-Loop |
| `Scripts/lw_log_analyze.py` | Loganalyse (Fehlermuster → Klassifikation → Fix-Kandidat) |
| `Docs/T06_LoopRunbook.md` | Ablauf-Doku: Loop-Schritte, Retry-Regeln, Doku-Vorlage |
| `Docs/templates/ticket-report.md` | Vorlage: Log + Screenshot + QA-Notiz pro Ticket |

### Klassen & Keys
- Kein C++; rein scripts-/prozessbasiert (Schritt 4/5).
- GitHub-Repo `unreal-engine-build-log` (extern, via `gh` CLI / Git-Remote); Ablage je Run: `runs/<ticket>/<timestamp>/`.
- Retry-Logik: `RetryCount` pro Ticket, Abbruch nach 3 Versuchen → Blocker-Doku.
- Ticket-Übergabe: nach grünem QA (`scripts/qa.sh`) nächstes Phase-2-Ticket aus `plan.md`.

### Konfig-Keys (Env / `lw_ci_loop.sh`)
```ini
[LWCI]
MaxRetries=3
RepoUnrealBuildLog=unreal-engine-build-log
ArtifactDir=runs/
QACommand=./scripts/qa.sh
```

### Erwartete Log-Ausgabe
```
[Loop] Ticket T-0x: Build ok, Tests 6/6 → GREEN
[Loop] Artefakte hochgeladen → unreal-engine-build-log/runs/T-0x/<ts>/
[Loop] Retry 1/3: Fehler=<Klasse>, Fix-Kandidat=<...>
[Loop] Blocker nach 3 Retries → Doku im Repo angelegt
```

### Akzeptanz (aus plan.md T-06)
- Jedes abgeschlossene Ticket hat Log + Screenshot + QA-Notiz im Repo.

### Messpunkte
Retry-Count pro Ticket, Time-to-Green, Blocker-Dauer.

---