# 02 · Phase 1: MMORPG-Plan §26/§51 in Tickets zerlegen
Rolle: Plan (Terminal 1) | Modell: lokal Qwen4-35B | Tools: `sed`, `tasks/plan.md`

**WICHTIG (Kontextschutz):** `MMORPG-Plan.md` ist 75 KB / 1872 Zeilen — **niemals ganz lesen**! Nur diese gezielten Auszüge:
- `sed -n '928,990p' MMORPG-Plan.md` → §26 (100 Schritte)
- `sed -n '1865,1872p' MMORPG-Plan.md` → §51 (Autonomer Betrieb)
- `cat tasks/plan.md` (555 Bytes, Ziel-Datei)

Auftrag: Aus §26 Phase 2 (Zeilen 940–955: 1 km² Test-Map, 100 NPCs mit Basis-Bedürfnissen/Utility-AI, 10 Spieler LAN, Haus-Bau) und §51 konkrete, abhackbare Tickets in `tasks/plan.md` schreiben: World Partition Map, MassEntity 1000 NPCs, NPC-Bedürfnis-System, Akzeptanzkriterien + Messpunkte. Nur `.md` in diesem Ordner, kein Code, keine anderen großen Dateien lesen.

QK: QK-11 (Plan-Konsistenz), QK-12 (Rollen-Trennung), `qa.sh` 6/6.
