# Checklisten (abarbeitbar)

## A. Tagesstart (System/Admin)
- [ ] `./scripts/tools-inventory.sh` — alle Dienste/Modelle/VRAM prüfen
- [ ] `systemctl --user status llama-server` → `active (running)`
- [ ] `curl -H "Authorization: Bearer $(tr -d '\r\n' < ~/.config/opencode/llama-api-key)" http://127.0.0.1:8080/v1/models`
- [ ] `git -C ~/LivingWorldMMO worktree list` → `main` + `feat/code`
- [ ] Disk-Space >= 30 GB frei (`df -h /home/admin`)
- [ ] Gewünschten Modus wählen: `./scripts/ai-rotate.sh {llama|comfy|ollama3b|ue5}`

## B. Vor jeder KI-Session
- [ ] Modus passt zur Rolle (Plan → `llama`, Code → `feat/code`, Bilder → `comfy`, UE5 → `ue5`)
- [ ] Terminal 1: `./scripts/start-plan.sh` (lokal, Doku/Plan)
- [ ] Terminal 2: `./scripts/start-code.sh` (Worktree, Code/Build)
- [ ] Rollen nicht überlappen (keine Datei von beiden Agenten gleichzeitig editieren)
- [ ] `/model` im TUI kontrollieren (kein falsches Modell aktiv)

## C. Vor jedem UE5-Editor-Start
- [ ] `./scripts/ai-rotate.sh ue5` (llama + Comfy + Ollama gestoppt)
- [ ] `nvidia-smi` zeigt < 1 GB belegt
- [ ] `DISPLAY=:0 ~/UnrealEngine/Engine/Binaries/Linux/UnrealEditor ~/LivingWorldMMO/LivingWorld.uproject`
- [ ] Nach Editor-Ende: `./scripts/ai-rotate.sh llama`

## D. Code-Commit (Terminal 2)
- [ ] `cd ~/LivingWorldMMO-code && git status` — nur erwartete Dateien
- [ ] `bash -n` / `python3 -m py_compile` für Scripts, UBT-Build für C++
- [ ] Keine generierten Artefakte (`Binaries/`, `Intermediate/`, `Saved/`, `DerivedDataCache/`)
- [ ] Commit-Nachricht benennt Plan-Kapitel (z. B. `feat: MassEntity 1000 NPCs (Plan §26)`)
- [ ] `git push` oder lokaler Review vor Merge nach `main`

## E. Asset-Import (ComfyUI / Poly Haven / Blender)
- [ ] Lizenz geprüft: nur CC0 / MIT / Apache / selbst erstellt
- [ ] Poly Haven: `https://api.polyhaven.com/files/<asset_id>` (gltf/blend/1k/2k)
- [ ] ComfyUI: `./scripts/ai-rotate.sh comfy` vor Generierung
- [ ] Blender: `blender --background --python build_figur.py --python animiere_lauf.py` (Syntax/Rig-Test)
- [ ] Dateinamen eindeutig, Quelle+Lizenz in `ASSETS.md` dokumentiert
- [ ] Nach Import: VRAM-Rotation zurück auf `llama`

## F. Tagesabschluss
- [x] `tasks/plan.md` / `tasks/code.md` Checkboxen aktualisiert (T-01..T-03 umgesetzt, T-04..T-06 offen)
- [x] `git -C ~/LivingWorldMMO-code status` sauber (`feat/code`, clean; main unverändert, kein Merge per User-Entscheid F-016)
- [x] GPU-Prozesse: llama-server (Hauptprogramm, User-CFG) läuft autonom auf :8080; keine AI-Rotation für Hauptprogramm. Ollama-QS nur CPU/DRAM, bei Bedarf manuell.
- [x] Änderungen an `ARBEITSPLAN.md`, `QUALITAETSKONTROLLEN.md`, `steps/12-*`, `scripts/qwen-steps.sh` vermerkt/dokumentiert
- [x] Schritt 13: `./scripts/qa.sh` erneut ausgeführt → **6/6 PASS** (QK-01…QK-06, 2026-12-29)
- [x] Schritt 13: `PROJECTE.md`-Status aktualisiert, Abschlussbericht `ABSCHLUSSBERICHT.md` + `logs/sandbox/step-13/ERGEBNIS.md` geschrieben
- [x] Schritt 13: GitHub-Anleitung `unicbda-droid/ue5-mmorpg-ki-manager` synchronisiert (Stand 13/13)
