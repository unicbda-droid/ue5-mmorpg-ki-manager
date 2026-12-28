# Qualitätskontrollen (QK)

## QK-Matrix

| ID | Prüfobjekt | Prüfung | Kriterium | Automatisierung |
|---|---|---|---|---|
| QK-01 | Shell-Scripte | `bash -n scripts/*.sh build-ue5.sh` | Exit 0, keine Syntaxfehler | `./scripts/qa.sh` |
| QK-02 | Blender-/Python-Scripte | `python3 -m py_compile *.py` | Exit 0 | `./scripts/qa.sh` |
| QK-03 | llama-server | `/v1/models` mit API-Key | HTTP 200, Qwen4-Modell gelistet | `./scripts/qa.sh` |
| QK-04 | Ollama | `ollama list` | `qwen2.5:3b` vorhanden | `./scripts/qa.sh` |
| QK-05 | Git-Trennung | `git worktree list` + `git status` | `feat/code` existiert, `main` sauber | `./scripts/qa.sh` |
| QK-06 | VRAM-Budget | `nvidia-smi` | belegt < 16000 MiB (Auto-Fit ≈ 15,2 GB; kein OOM) | `./scripts/qa.sh` |
| QK-07 | Ports | 8080/8188/11434/8443 | erwartete Dienste UP | `./scripts/tools-inventory.sh` |
| QK-08 | UE5-Build | `build-ue5.sh` / UBT | Exit 0, keine neuen Errors | manuell + Log |
| QK-09 | Blender-Rig | 17 Bones, Action `RunCycle`, 24f, CYCLES | Skript-Output + `.blend` | man/headless |
| QK-10 | Lizenzen | Quelle je Asset/Modell | nur CC0 / MIT / Apache / GPL / selbst | `ASSETS.md`, `TOOLS-UND-RESSOURCEN.md` |
| QK-11 | Plan-Konsistenz | `MMORPG-Plan.md` §26/§51 ↔ Tickets | jede Aufgabe hat Ticket + Owner | Review Terminal 1 |
| QK-12 | Konfliktfreiheit | keine gleichzeitigen Edits an derselben Datei | Plan vs. Code getrennt | Rollenmatrix `ARBEITSPLAN.md` |

## Automatisierter QK-Lauf

```bash
./scripts/qa.sh
```

Prüft QK-01 bis QK-06 in einem Durchgang und gibt PASS/FAIL pro Punkt aus.
Vor jedem Merge, jedem Build und jedem Tagesabschluss ausführen.

## Akzeptanzkriterien (Phase 2)

| Kriterium | Zielwert | Messung |
|---|---|---|
| 1000 NPCs (MassEntity) | keine Crashs, stabile Frame-Time | Editor-Stats / Log |
| World Partition Map | lädt ohne Fehler, Streaming aktiv | Editor-Log |
| NPC-Bedürfnis-System | Tick läuft, Werte aktualisieren sich | Debug-Log / Unit-Test |
| Build | 0 Errors, 0 neue Warnings | UBT-Output |

## Bekannte Risiken & Gegenmaßnahmen

| Risiko | Auswirkung | Gegenmaßnahme |
|---|---|---|
| VRAM-Überbuchung (16 GB) | OOM / ComfyUI/Editor-Crash | `ai-rotate.sh`, nie 2 schwere Dienste parallel |
| Slotted Actions (Blender 4.4+) | `action.fcurves` fehlt | `animiere_lauf.py` behandelt beide APIs |
| `llama-server` Unit mit falschem Pfad | `203/EXEC` | Unit auf `/usr/bin/llama-server` korrigiert, aktiv |
| Disk 95 % voll | Download/Commit schlägt fehl | keine großen Repos klonen, `.gitignore` in `LivingWorldMMO`, `df -h` in Checkliste |
| Zwei Agenten bearbeiten gleiche Datei | Merge-Konflikt / Datenverlust | Worktree + Rollenmatrix, Plan vs. Code getrennt |
| API-Key im Klartext | Sicherheitsrisiko | `{file:~/.config/opencode/llama-api-key}`, nie im Chat/Log ausgeben |
