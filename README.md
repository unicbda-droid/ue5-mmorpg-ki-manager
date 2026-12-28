# UE5 MMORPG Session — Export

## Status (2026-12-28)
- ✅ UE5 Source Build: ERFOLGREICH (7547 Module, Exit-Code 0)
- ✅ MMORPG-Plan: 51 Kapitel komplett (siehe MMORPG-Plan.md)
- ✅ GitHub-Repo: https://github.com/unicbda-droid/unreal-engine-build-log
- ✅ Projekt-Ordner: ~/LivingWorldMMO (uproject + Source-Struktur angelegt)
- ✅ llama-server Autostart: systemd user service aktiviert

## Wichtige Pfade
- Engine: `~/UnrealEngine/` (kompiliert, UE 5.9)
- Projekt: `~/LivingWorldMMO/`
- Build-Log: `~/ue5-build.log`
- Plan: `~/Dokumente/vscodium/unreal-engine-build-log/MMORPG-Plan.md`

## llama-server (VRAM-schonend, parallel zu UE5-Editor)
UE5-Editor braucht ~10-12 GB VRAM. llama-server mit vollem Kontext frisst 14-15 GB.
**Parallel-Config (passt zusammen, ~9 GB llama + Rest für Editor):**
```bash
llama-server \
  -m /home/admin/models/qwen4-gguf/Qwen4-35B-A3B-Q4_K_M-00001-of-00003.gguf \
  --mmproj /home/admin/models/qwen4-gguf/mmproj-Qwen4-35B-A3B-F16.gguf \
  -c 16384 -n 4096 --parallel 1 -b 512 -ub 256 \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  --n-gpu-layers 16 --image-min-tokens 256 \
  --no-reasoning-preserve --host 127.0.0.1 --port 8080 \
  --api-key-file /home/admin/.config/opencode/llama-api-key
```
Nur-Editor (max VRAM): llama stoppen mit `systemctl --user stop llama-server` oder `pkill llama-server`.

## Nächste Schritte (siehe Plan §26, §51)
1. Editor starten (nach VRAM-Freigabe): `DISPLAY=:0 ~/UnrealEngine/Engine/Binaries/Linux/UnrealEditor ~/LivingWorldMMO/LivingWorld.uproject`
2. ShaderCompileWorker ist gebaut (Shipping)
3. Projekt-Modul LivingWorld kompiliert (Development Editor Target)
4. Dann: World Partition Map, MassEntity-Test (1000 NPCs), NPC-Bedürfnis-System

## Alternativen bei VRAM-Engpass
- Godot 4 (~2 GB VRAM) — parallel zu llama möglich
- Eigenes OpenGL/C++-Framework (minimal VRAM)

## Arbeits- & Kontroll-Dokumente (neu)
- `ARBEITSPLAN.md` — Phasen 0–4, Rollen, Aufgaben
- `CHECKLISTEN.md` — Tagesstart, Session, UE5, Commit, Assets, Abschluss
- `QUALITAETSKONTROLLEN.md` — QK-01..QK-12, Akzeptanzkriterien, Risiken
- `TEAM.md` — 2-Modell-Parallel-Setup
- `TOOLS-UND-RESSOURCEN.md` — llama, Ollama, ComfyUI, SD, Bionic/AnythingLLM, DDNSS, Thunderbird, NeHe, Poly Haven, GitHub
- `tasks/plan.md` / `tasks/code.md` — aktive Tickets je Agent

## Schnellbefehle
```bash
./scripts/qa.sh                    # Qualitätskontrolle (6/6)
./scripts/tools-inventory.sh       # Live-Inventar aller Dienste/Modelle
./scripts/ai-rotate.sh status      # VRAM-Modus anzeigen / wechseln
./scripts/start-plan.sh            # Terminal 1: Plan (lokal)
./scripts/start-code.sh            # Terminal 2: Code (Worktree)
```
