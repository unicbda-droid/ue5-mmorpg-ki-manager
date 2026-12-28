# 03 · Phase 1: Specs & Schnittstelle an Code-Agent
Rolle: Plan | Modell: lokal Qwen4-35B | Tools: `sed`, `tasks/plan.md`, `tasks/code.md`

**Kontext-/Output-Schutz:**
- Nur kleine Dateien lesen: `cat tasks/plan.md` (~3 KB) und `cat tasks/code.md` (~1 KB). **Kein** Lesen von `MMORPG-Plan.md` oder anderer Datei > 5 KB.
- **Mehrere kleine `Edit`-Calls** (je max. ~1200 Tokens newString), nie einen großen Block! Zuerst T-01/T-02, dann T-03, dann T-04, dann T-05/T-06 ergänzen.

Auftrag: Aus den Tickets T-01..T-06 in `tasks/plan.md` eine technische Spec für Terminal 2 in `tasks/code.md` ableiten: betroffene Dateien im Worktree `~/LivingWorldMMO-code`, Klassen/Module, Config-Keys, erwartete Log-Ausgaben, Akzeptanz/Messpunkte. `tasks/code.md` ggf. vervollständigen (bereits teilweise gefüllt — nicht verwerfen). Keine C++-Dateien schreiben.

QK: QK-11 (Plan-Konsistenz), QK-12 (Rollen-Trennung), `qa.sh` 6/6.
