# Fragen & Probleme — Eskalations- und Lösungsprotokoll

**Regel:** Bei jeder Unklarheit, jedem Konflikt, jeder fehlenden Information oder jedem QK-Fehler wird **eine Frage/Problem eingetragen und gestellt** — nicht geraten, nicht übergangen, nicht stillschweigend „fertig“ gemeldet. Der Schritt-Lauf wechselt auf `blocked` bis zur Klärung.

## Prozess

| Schritt | Aktion | Befehl / Datei | Ergebnis |
|---|---|---|---|
| 1 | Frage/Problem erkennen (Schritt N, QK-FAIL, fehlende Spec, VRAM-/Lizenz-/Zielkonflikt) | Agent / Admin | Eindeutige Formulierung |
| 2 | Eintragen + **stellen** (an User oder Admin, je nach Entscheidungsbefugnis laut RACI) | `./scripts/qwen-steps.sh ask "Frage …"` | `status=blocked`, Eintrag in dieser Datei + `logs/fragen.log`, Frage wird aktiv gestellt |
| 3 | Antwort / Entscheidung einholen (User im Chat, Admin mit sudo/Systemwissen, GitHub/Google bei Fakten) | Chat / Doku / Web | Entscheidung mit Datum |
| 4 | Lösung dokumentieren + freigeben | `./scripts/qwen-steps.sh resolve F-001 "Entscheidung …"` | `status=idle`, gelöst, Schritt kann erneut laufen (`goto N` / `next`) |
| 5 | Verifikation | `./scripts/qa.sh`, QK des Schritts | Nachweis im Schritt-Log |

**Wichtig:** `status=blocked` stoppt die Automation genauso wie `paused` — es wird **kein** weiterer Schritt ausgeführt, solange eine offene Frage existiert.

## Protokoll-Tabelle

| ID | Schritt | Art | Frage / Problem | Gestellt an | Antwort / Entscheidung | Lösung | Status | Datum |
|---|---|---|---|---|---|---|---|---|

Art: `FRAGE` (Information/Entscheidung fehlt) · `PROBLEM` (Fehler/Blockade/QK-FAIL) · `ESKALATION` (RACI/Grenze überschritten)

## Typische Fälle & Zuständigkeit

| Fall | Gestellt an | Warum nicht selbst entscheiden |
|---|---|---|
| Ziel / Umfang eines MMORPG-Features unklar | **User** | Produktentscheidung |
| Merge nach `main`, Löschung, Root-/Netzwerk-Änderung | **User** | RACI: A = User |
| VRAM-Konflikt, Dienst/Service, Paket, sudo | **Admin** | Systemverantwortung |
| API/Flag unbekannt | Admin → GitHub/Google | Anleitung statt Raten |
| QK-FAIL / Build-Error / Timeout | **Admin** + ggf. User | Fehlerursache klären, nicht ignorieren |
| Lizenz unklar | **User** | CC0/MIT/Apache/GPLOnly-Regel |
| Datei existiert bereits mit unbekanntem Inhalt | **User** | Keine fremde Arbeit überschreiben |

## Format der aktiven Frage (wenn gestellt)

```
[F-001 | Schritt 05 | PROBLEM]
Frage/Problem: …
Betroffene Datei/en: …
Optionen: A) …  B) …
Empfehlung: …
Erwartete Entscheidung von: User / Admin
Status: OFFEN → blockiert Lauf
```
| F-001 | 1 | FRAGE | PROBLEM Schritt 01: Prompt 17566 Tokens > Kontextlimit 16384 (llama-server) → Timeout | User/Admin | Schritt-Prompt verschlankt (nur Schrittdatei + Kurzregeln, gezielte Einzeldatei-Lektüre); Kontextbedarf < 2k Tokens | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-28 |
| F-002 | 1 | FRAGE | PROBLEM F-002: agentischer Kontext 18656 Tokens > 16384 (opencode liest selbst mehrere Doku-Dateien) → Timeout | User/Admin | llama-server Kontext auf 32768 erhöht, --n-gpu-layers 14 (VRAM 9,4 GB, 6,6 GB frei); ComfyUI idle pausiert | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-28 |
| F-003 | 1 | FRAGE | PROBLEM F-003: Qwen4-35B CPU-Hybrid (14 Layer/32k) zu langsam → 15-min-Slot Timeout trotz korrekter Arbeit | User/Admin | llama-server auf 16384 Kontext / 18 GPU-Layer (11,3 GB VRAM) + isoliertes Schritt-Sandbox-Verzeichnis logs/sandbox/step-N (nur AUFGABE.md, kein automatisches Laden aller Doku-Dateien); Default-Slot 45 min | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-28 |
| F-004 | 1 | FRAGE | PROBLEM F-004: MODEL-Variable in qwen-steps.sh nicht gesetzt → Start sofort abgebrochen | User/Admin | MODEL=llama/qwen4-35b als Default ergänzt | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-28 |
| F-005 | 2 | FRAGE | PROBLEM F-005: Schritt 02 Kontext 18907 > 16384 Tokens (Agent las 75-KB MMORPG-Plan.md mehrfach vollständig) | User/Admin | Schrittdatei 02 auf explizite sed-Zeilenbereiche (928-990, 1865-1872) umgestellt + globale Kontextschutz-Regel in qwen-steps.sh (keine Datei >5 KB ohne Offset) | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-28 |
| F-006 | 2 | FRAGE | PROBLEM F-006: QK-06 Schwelle <15000 MiB passt nicht zu Auto-Fit (15,2 GB belegt) | User/Admin | QK-06 Schwelle auf <16000 MiB (kein OOM) angepasst; ai-rotate.sh bleibt Pflicht vor Comfy/UE5 | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-28 |
| F-007 | 3 | FRAGE | PROBLEM F-007: Output-Token-Limit -n 4096 → großer Edit für tasks/code.md abgebrochen (stop reason: length) | User/Admin | llama-server -n 8192 (bei 16k Kontext, VRAM 14,9 GB) + Schritt 03 auf kleine inkrementelle Edits (<1200 Tokens/Call) umgestellt | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-28 |
| F-008 | 4 | FRAGE | PROBLEM F-008: qwen-steps.sh wurde während laufendem Schritt 03 editiert → bash las Datei inkrementell, Zeilen-Offset verschoben → Fehlmeldungen nach Fertigstellung (State korrekt) | User/Admin | Regel + Header-Kommentar: Skript nie während eines laufenden Schritts editieren; Änderungen nur im Status idle/paused/blocked. State war korrekt (index=3, M1 erreicht) | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-28 |
| F-009 | 5 | FRAGE | PROBLEM F-009: Schritt 05 Kontext 19353 > 16384 (Agent las UE5-Engine-Header WorldPartitionRuntimeSpatialHash.h vollständig) | User/Admin | Verifizierte Config-Fakten direkt in Schritt 05 (CellSize=12800 Default, HLOD-Layer, gültige Sections) + globale Regel: Engine-Header/Quellcode nie vollständig lesen, nur grep -n -m 10; .umap/Landscape in Schritt 12 nach VRAM-Rotation | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-29 |
| F-010 | 6 | FRAGE | UE5.8 MassEntity: UMassRepresentationBase existiert nicht. T-02-Plan nennt es als Basis fuer LMNPCRepresentation (Custom LOD simple-skin 0-50m, simplified 50-200m, impostor 200-500m). Engine-Ansatz: MassRepresentation-Plugin Fragmente/Prozessoren (FMassRepresentationFragment, LOD-Distanzen via MassRepresentationSubsystem, LODType-Wechsel via UMassRepresentationLODProcessor) plus eigener UMassProcessor fuer Simple-Skin-Wechsel. Frag: (a) Plan B akzeptiert - Spec-Klasse verwerfen, LOD ueber Plugin-Fragments + eigener Processor + Config-Distanzen (5000/20000/50000 cm)? (b) Muss MassCore zusaetzlich zu MassEntity in LivingWorld.Build.cs? (c) Spawn 1000 via AMassSpawner-Klassen-Array im Editor-Platzhalter - OK? | User/Admin | Plan B: UMassRepresentationBase verwerfen (existiert nicht in UE5.8). LOD via MassRepresentation/MassLOD-Plugin (FMassRepresentationFragment/FMassRepresentationLODFragment, EMassLOD::Type) + eigener UMassProcessor LMNPCProcessor fuer Simple-Skin/LOD-Logik. Build.cs: MassCore (explizit, schon transitiv ueber MassEntity), MassRepresentation, MassLOD ergaenzen. Spawn via AMassSpawner-Klassen-Array (Engine-Standard). Distanzen aus DefaultGame.ini (5000/20000/50000 cm). | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-29 |
| F-011 | 6 | FRAGE | PROBLEM F-010: Schritt 06 Kontext 16875 > 16384 (MassEntity-Grep zu umfangreich) | User/Admin | llama-server Kontext auf 24576 erhoeht (Auto-Fit, VRAM 14,9 GB, qa.sh 6/6) + verifizierte MassEntity-Fakten direkt in Schritt 06, Engine-Dateien nur grep -n -m 10 | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-29 |
| F-012 | 6 | FRAGE | PROBLEM F-012: Schritt 06 Timeout nach 30 min (STEP_TIMEOUT=1800); 4 C++-Dateien untracked im Worktree, kein Build/Commit | User/Admin | Slot auf 45 min (STEP_TIMEOUT=2700, passt zur 55-min-Automation); Schrittdatei auf Fortsetzung der 4 untracked Dateien + Tag-Name-Vereinheitlichung + Zwischenstand-Commit bei Zeitmangel umgestellt | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-29 |
| F-013 | 6 | FRAGE | PROBLEM F-013: Schritt 06 erneuter Timeout (34 min): Kontext 24709 > 24576 + Output-Limit bei großem Write LMNPCSpawner.cpp; 6 Dateien im Worktree uncommittet | User/Admin | llama-server -c 32768 -n 16384 (Auto-Fit, VRAM 14,95 GB, qa.sh 6/6) + Schritt 06: keine Writes >3000 Tokens, inkrementelle Commits nach jeder Dateigruppe, Fortsetzung der 6 vorhandenen Dateien | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-29 |
| F-014 | 6 | FRAGE | PROBLEM F-014: Schritt 06 Timeout nach 45 min (02:21) beim finalen Doku-Block; Code, UBT-Build (Succeeded, EXIT=0) und 5 inkrementelle Commits jedoch vollstaendig | User/Admin | Schritt 06 als erledigt verbuchen: Messpunkte/Ergebnis in tasks/code.md T-02 + logs/step-6.log von Admin nachgetragen, UBT Succeeded, Worktree sauber; Laufzeit-Akzeptanz (30-min/FPS) in Schritt 12 mit Editor. Weiter mit Schritt 07 | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-29 |
| F-015 | 9 | FRAGE | PROBLEM F-015: Schritt 09 (CC0-Assets/ComfyUI) blockiert durch Disk 99% (16 GB frei, Schwelle 30 GB) und laufende VRAM-Konflikte (llama 15.3 GB + ComfyUI/Ollama aktiv). Keine großen Downloads erlaubt; ComfyUI-Texturgen würde ai-rotate erfordern und Modell-/Workflow-Abhängigkeiten | User/Admin | Kein Download/keine GPU-Umschaltung bei 16 GB frei: ASSETS.md als CC0-Plan/Lizenznachweis-Template angelegt (PolyHaven/AmbientCG/Kenney/selbstgeneriert). Echte Downloads+ComfyUI-Generierung in späterem Asset-Slot nach Disk-Aufräumen und ai-rotate.sh comfy->llama durchführen. Schritt 09 formal abgeschlossen (Plan+Doku). | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-29 |
| F-016 | 11 | FRAGE | FREIGABE (RACI-Gate, Schritt 11): Merge feat/code -> main in ~/LivingWorldMMO-code? Review: 12 Commits (dd7880a..bac72cf), 26 Dateien, +1307 Zeilen; UBT LivingWorldEditor Linux Development Succeeded EXIT=0; T-01 WorldPartition-Grundgeruest + T-02 MassEntity 1000 NPCs (Plan B) + T-03 Bedarfssystem/UtilityAI umgesetzt. Offene Punkte: F-015 Assets nur Plan (Disk 16GB frei), Laufzeit-Akzeptanz 30-min/FPS erst Schritt 12. Bitte antworten mit: resolve F-016 "Freigabe Merge" ODER "kein Merge, erst ..." | User/Admin | Kein Merge (User-Entscheidung). feat/code bleibt geprüfter Stand (12 Commits, +1307, UBT Succeeded); main unverändert. Merge ggf. später. | Lauf freigegeben, Schritt erneut prüfen | GELÖST | 2026-12-29 |
