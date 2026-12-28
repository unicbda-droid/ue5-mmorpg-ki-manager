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
