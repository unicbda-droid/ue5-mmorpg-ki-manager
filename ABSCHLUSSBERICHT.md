# Abschlussbericht — Qwen4 Schritt-Lauf (13/13)

Stand: 2026-12-29 · Doku-Repo: https://github.com/unicbda-droid/ue5-mmorpg-ki-manager

## Fertig
- **Schritte 01–11** abgeschlossen; **F-001…F-016** gelöst (0 offene Fragen).
- **M0 + M1 + M2** erreicht; **M3** teilweise (ASSETS/Blender-Rig sogeprüft, Asset-Downloads/Open-Source-Import offen); **M4** offen (UE5-Laufzeit-Smoke/30-min-Metriken).
- **Code-Stand `~/LivingWorldMMO-code` Branch `feat/code`**: 12 Commits `dd7880a..bac72cf` (+1307 Zeilen, 26 Dateien), UBT `Result: Succeeded` EXIT=0, Worktree sauber. T-01 World-Partition-Grundgerüst, T-02 MassEntity 1000 NPCs (Plan B), T-03 Bedürfnis-/UtilityAI-System.
- **Merge `feat/code -> main`: bewusst NICHT** (F-016 User-Entscheidung „kein Merge, genug Speicher“); `main` unverändert.
- **Blender 5.2.2 LTS headless verifiziert**: `HumanRig` 17 Knochen/Teile, Action `RunCycle` 24f zyklisch (39 F-Curves); Pfad/Export in `ASSETS.md`.
- **Ollama-QS/2.-Meinung** eingerichtet: Default `granite3.3:8b` (CPU-only, immer nur 1 Modell; `ollama-qs.sh`, `ollama-moe.sh`, `ollama-review.sh`). Kein huihui/qwen als Default, Modelle nicht gelöscht.
- **Hauptprogramm**: llama-server `:8080` läuft mit User-CFG autonom auf GPU; **keine AI-Rotation im Hauptprogramm** (`qwen-steps.sh` Fallback entfernt). Rotation gilt nur für Nebenprogramm (Ollama/CPU+DRAM) manuell.
- **Schritt 12 (3. Versuch)** dokumentiert: `logs/sandbox/step-12/ERGEBNIS.md` (kein Self-Kill, `qa.sh` 6/6).
- **Schritt 13 (Abschluss, 2026-12-29)**: `qa.sh` erneut ausgeführt → 6/6 PASS; `CHECKLISTEN.md` F ergänzt/abgehakt; `PROJECTE.md`-Status aktualisiert (Zeile 1 🟢, Zeile 9 Sync-Vermerk); Bericht `logs/sandbox/step-13/ERGEBNIS.md`; GitHub-Anleitung `unicbda-droid/ue5-mmorpg-ki-manager` (master) synchronisiert.

## Offen / Blockiert (manuell)
- **UE5-Editor Smoke-Test & 30-min-Metriken (T-01/T-02)**: `Content/WorldPartition/Main_WP.umap` fehlt, kein `Saved/Logs/` (Editor nie gestartet). Manuelle Checkliste: `logs/sandbox/step-12/ERGEBNIS.md`. QK-03/QK-06 automatisiert OK, Editor-Verifikation ausstehend.
- **Assets (M3/F-015)**: CC0-Plan + Lizenz-Template in `ASSETS.md`; keine großen Downloads (Disk/VRAM-Regeln).
- **Merge `feat/code -> main`**: später jederzeit nach User-Freigabe möglich.
- **Steam-Bereinigung**: nichts gelöscht/verschoben; Keep/Delete-Plan nur vorbereitet (CS2, New World, AION 2, Runtimes; Battle.net separat; Roblox nicht gefunden; „nie gespielt“: Age of Wonders 4, Tidal Nexus Online, Deus Ex: Invisible War, EVE Online).

## QK / Betrieb
- `./scripts/qa.sh`: **6/6 PASS** (Shell/Python-Syntax, llama `/v1/models`, Ollama `qwen2.5:3b`, Git-Trennung, VRAM < 16000 MiB).
- llama-server User-CFG (manuell gestartet): `./models/qwen4-gguf/...` `-c 524288 -n 524288 --parallel 1 -b 1024 -ub 512 --cache-type-k f16 --cache-type-v f16 --image-min-tokens 4096 --no-reasoning-preserve --host 127.0.0.1 --port 8080 --api-key-file ~/.config/opencode/llama-api-key --load-mode none` (Auto-Fit, kein `--n-gpu-layers`).
- Nebenprogramm (CPU/DRAM): `./scripts/ollama-qs.sh {status|diff|step N|docs}` (Default `granite3.3:8b`, `OLLAMA_NUM_GPU=0`).
