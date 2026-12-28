# 08 · Phase 2: Build, Fehlerbereinigung & Commit
Rolle: Code | Tools: `build-ue5.sh`, UBT, `git`

**Kontextschutz:** Nur `git diff --stat`, `git status --short`, `git log --oneline -8` und gezielte Fehlerzeilen aus dem Build-Log (`grep -n 'error C' … | head -20`) lesen. Keine großen Dateien vollständig, keine Verzeichnis-Listings.

Auftrag: Alle Änderungen aus Schritt 05–07 im Worktree `~/LivingWorldMMO-code` (Branch `feat/code`) bauen, Warnings/Errors bereinigen, mit Plan-Referenz committen (z. B. `feat: MassEntity 1000 NPCs (Plan §26)`). Keine Binaries/Intermediate/Saved-Artefakte committen. Bei nicht behebbarem Build-Error: `./scripts/qwen-steps.sh ask "PROBLEM …"` mit Fehlerzeile und Optionen.
QK: QK-01, QK-05, QK-08, `qa.sh` 6/6.
