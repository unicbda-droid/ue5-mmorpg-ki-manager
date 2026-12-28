# Arbeitsplan — UE5 MMORPG + Toolchain

Stand: 28.12.2026 · Verantwortlich: `admin` (System/DevOps) + 2 KI-Agenten (Plan lokal, Code Cloud/klein)

## Phase 0 — Infrastruktur (✅ abgeschlossen)

| Nr. | Aufgabe | Ergebnis | Nachweis |
|---|---|---|---|
| 0.1 | UE5 5.9 Source Build | 7547 Module, Exit 0 | `~/ue5-build.log`, `build-ue5.sh` |
| 0.2 | llama-server Service auf VRAM-Parallel-Config | aktiv auf `:8080` | `systemctl --user status llama-server`, `/v1/models` |
| 0.3 | Git-Repo `~/LivingWorldMMO` + Worktree `feat/code` | konfliktfreie Trennung | `git worktree list` |
| 0.4 | Zweites lokales KI-Modell geladen | `qwen2.5:3b` (1,9 GB, Apache-2.0) | `ollama list` |
| 0.5 | ComfyUI + DDNSS + Ollama gestartet | Ports 8188 / 8443 / 11434 UP | `./scripts/tools-inventory.sh` |
| 0.6 | Open-Source-Tutorials & Assets | NeHe OpenGL (MIT), Poly Haven (CC0), HF-Cache | `tutorials/nehe-opengl/`, `TOOLS-UND-RESSOURCEN.md` |
| 0.7 | Scripte kompiliert (Syntax) | alle `.sh` + `.py` fehlerfrei | `bash -n`, `python3 -m py_compile` |
| 0.8 | Blender-Rig + Laufanimation verifiziert | 17 Bones, `RunCycle` 24f zyklisch | `~/Dokumente/vscodium/blender-laufender-mensch/` |

## Phase 1 — Planung (Terminal 1, lokal `llama/qwen4-35b`)

Arbeitsverzeichnis: `~/Dokumente/vscodium/ue5-mmorpg-session` (nur Doku/Plan, kein Code)

- [ ] **1.1** Phase 2 des `MMORPG-Plan.md` (§26, §51) in umsetzbare Tickets zerlegen
- [ ] **1.2** World-Partition-Map: Zellgröße, Streaming-Distanzen, Spawn-Regeln definieren
- [ ] **1.3** MassEntity-Test (1000 NPCs): Akzeptanzkriterien + Messpunkte (FPS, Draw-Calls, Speicher)
- [ ] **1.4** NPC-Bedürfnis-System: Datenmodell + Prioritäten + Tick-Rate festlegen
- [ ] **1.5** Asset-Bedarfsliste aus Poly Haven (CC0) + ComfyUI-Texturen erstellen

**Output:** `tasks/plan.md` aktualisiert, Specs für Terminal 2.

## Phase 2 — Implementierung (Terminal 2, `feat/code` Worktree)

Arbeitsverzeichnis: `~/LivingWorldMMO-code` (Branch `feat/code`)

- [ ] **2.1** Worktree-Basis prüfen: `git status`, `git log -1`
- [ ] **2.2** World Partition Map anlegen + Konfiguration (`Config/DefaultEngine.ini`)
- [ ] **2.3** MassEntity-Prototyp: 1000 NPCs spawnen, Frame-Time messen
- [ ] **2.4** NPC-Bedürfnis-Komponente / Subsystem (C++ Grundgerüst)
- [ ] **2.5** Regelmäßig `build-ue5.sh` / UBT Development Editor Target laufen lassen
- [ ] **2.6** Änderungen committen (kleine, nachvollziehbare Commits), NICHT auf `main`

**Output:** Branch `feat/code`, Build-Log, Messwerte.

## Phase 3 — Assets & Visuelles (ComfyUI + Blender + Poly Haven)

- [ ] **3.1** VRAM-Rotation: `./scripts/ai-rotate.sh comfy` (llama stoppen, ComfyUI frei)
- [ ] **3.2** CC0-Modelle/Texturen von Poly Haven für Test-Szene laden
- [ ] **3.3** Blender-Figur (`laufender-mensch.blend`) prüfen, ggf. nach UE5 exportieren (FBX/glTF)
- [ ] **3.4** ComfyUI-Konzepte/Texturen für NPC/Umgebung generieren
- [ ] **3.5** Nach Asset-Arbeit: `./scripts/ai-rotate.sh llama` zurückschalten

## Phase 4 — Integration & Abnahme

- [ ] **4.1** Code von `feat/code` reviewen + in `main` mergen (nach QK)
- [ ] **4.2** UE5-Editor starten (`./scripts/ai-rotate.sh ue5` → VRAM frei)
- [ ] **4.3** Smoke-Test: Map öffnet, 1000 NPCs laufen, keine Crashs
- [ ] **4.4** Performance-Abnahme gegen die Kriterien aus 1.3
- [ ] **4.5** Doku/Plan mit Ergebnissen abgleichen, GitHub-Repo aktualisieren

## Rollen & Konfliktregeln

| Agent | Modell | Ordner | Darf schreiben | Darf NICHT |
|---|---|---|---|---|
| Plan | `llama/qwen4-35b` (`:8080`) | `ue5-mmorpg-session` | `*.md`, `tasks/*`, `CHECK*`, `QUALI*` | C++/UE5-Dateien |
| Code | `qwen2.5:3b` (Ollama) oder Cloud | `LivingWorldMMO-code` | `Source/*`, `Config/*`, `Content/*` | `MMORPG-Plan.md`, `main`-Branch |
| Admin | `admin` (sudo) | systemweit | Services, Skripte, Git, VRAM-Rotation | ungetestete Deadlocks |

> **VRAM-Regel:** Nie llama-server (12,5 GB) + UE5-Editor (10–12 GB) + ComfyUI-Bildgen (>=6 GB) gleichzeitig. Immer `./scripts/ai-rotate.sh <modus>` nutzen.
