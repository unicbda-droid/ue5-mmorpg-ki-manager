# 04 · Phase 2: Worktree & Build-Baseline prüfen
Rolle: Code (Terminal 2) | Modell: Qwen4-35B / `qwen2.5:3b` | Tools: `git`, UBT, `qa.sh`

**Kontextschutz:** `tasks/code.md` ist 16 KB — **nicht ganz lesen**, nur `sed -n '1,77p' tasks/code.md` (Übersicht). Keine Verzeichnis-Listings, keine großen Doku-Dateien. Kleine Edit-/Write-Calls (< 1200 Tokens).

Auftrag: `~/LivingWorldMMO-code` (Branch `feat/code`) prüfen (`git status --short`, `git branch --show-current`, `git log --oneline -3`), sauberen Stand herstellen, Build-Baseline (Development Editor Target, z. B. `RunUAT.sh BuildCookRun` oder UBT `UnrealBuildTool LivingWorldEditor Development Linux`) starten und Ergebnis in `logs/step-4.log` dokumentieren. **Nicht auf `main` arbeiten**, keine Artefakte committen. Bei Build-Fehler: `./scripts/qwen-steps.sh ask "PROBLEM …"` statt raten.
QK: QK-05 (Worktree), QK-08 (Build), `qa.sh` 6/6.
