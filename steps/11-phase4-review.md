# 11 · Phase 4: Review & Merge feat/code → main
Rolle: Admin + Code | Tools: `git diff`, `git log`, `qa.sh`
Auftrag: Branch `feat/code` gegen Akzeptanzkriterien reviewen (`git diff --stat`, `git log --oneline -10`), QK prüfen. **RACI-Gate:** Merge nach `main` ist eine User-Entscheidung (A=User) — vor dem Merge zwingend `./scripts/qwen-steps.sh ask "Freigabe Merge feat/code → main? …"` ausführen und erst nach `resolve F-XXX "Freigabe"` mergen. Worktree `~/LivingWorldMMO-code` danach aktualisieren. Keine Artefakte committen.
Kontextschutz: nur `tasks/plan.md`, `tasks/code.md` und `git`-Kurzausgaben lesen; keine großen Doku-Dateien.
QK: QK-05, QK-08, QK-12.
