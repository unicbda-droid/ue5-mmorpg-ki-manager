# 12 · Phase 4: UE5-Editor Smoke-Test & Performance
Rolle: Admin | Tools: `ai-rotate.sh ue5`, `UnrealEditor`, `nvidia-smi`
Auftrag: VRAM komplett freigeben (`./scripts/ai-rotate.sh ue5`), Editor mit `LivingWorld.uproject` starten, Map laden, 1000 NPCs prüfen, Performance gegen Kriterien aus `tasks/plan.md` T-01/T-02 messen, Log sichern; **zwingend danach `./scripts/ai-rotate.sh llama`**, sonst FAILen QK-03 und QK-06. Editor im Headless-/Unattended-Modus beenden, kein hängender Prozess.
Kontextschutz: nur `tasks/plan.md` und eigene Log-Auszüge; keine großen Doku-Dateien.
QK: QK-06 + Akzeptanzkriterien `QUALITAETSKONTROLLEN.md` (gezielt `sed`, ganz lesen nur < 5 KB).
