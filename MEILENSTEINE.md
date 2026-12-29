# Meilensteine & Gates — Projektsteuerung

**Prinzip:** Ein Meilenstein wird **nicht** durch Zeit, sondern durch **erfüllte Exit-Kriterien + Freigabe** erreicht. Bei Nichterfüllung → `FRAGEN-UND-PROBLEME.md` (Frage stellen / Problem lösen), Lauf `blocked`.

## Meilenstein-Übersicht (tabellarisch)

| ID | Name | Nach Schritt | Zeitfenster (Kalender) | Exit-Kriterien | Freigabe | Abhängigkeit | Status |
|---|---|---|---|---|---|---|---|
| **M0** | Baseline & Betrieb | 01 | Tag 1 · 09:00 | `qa.sh` 6/6, Dienste/VRAM/Disk dokumentiert, keine Abweichung ungeklärt | Admin | — | ✅ 2026-12-29 |
| **M1** | Plan & Specs fest | 03 | Tag 1 · 21:00 | `tasks/plan.md` + `tasks/code.md` vollständig, QK-11/12, keine Frage offen | Admin + User | M0 | ✅ 2026-12-29 |
| **M2** | Code standing | 08 | Tag 2 · 21:00 | UBT Build Exit 0, Map + MassEntity 1000 + Bedürfnisse in `feat/code`, QK-05/08 (12 Commits, +1307 Zeilen) | Admin | M1 | ✅ 2026-12-29 |
| **M3** | Assets & Rig bereit | 10 | Tag 3 · 17:00 | CC0-Plan/Lizenzen in ASSETS.md, Blender 17 Bones/RunCycle headless OK, Exportpfad dokumentiert; ComfyUI-Download blockiert F-015 (Disk 16 GB) | Admin | M0, M1 | ⚠️ TEIL 2026-12-29 |
| **M4** | Release / Abnahme | 13 | Tag 4 · 21:00 | Review bereit, Merge durch User abgelehnt (F-016: kein Merge); Editor-Smoke/Performance/FPS-30min manuell offen | **User** | M2, M3 | ⚠️ TEIL 2026-12-29 (manuell offen) |

## Schematisch — Gate-Kette

```
[M0 Baseline] ──> [M1 Plan/Specs] ──┬──> [M2 Code standing] ──┐
                                     └──> [M3 Assets/Rig] ─────┴──> [M4 Release]
        │                    │                    │                     │
     qa.sh 6/6          QK-11/12            QK-05/08/09/10        User-Freigabe
        └──────── bei FAIL/Frage ────────> FRAGEN-UND-PROBLEME.md (blocked) ──┘
```

## Kalendrisch — Meilenstein-Tage

| Tag | M0 | M1 | M2 | M3 | M4 |
|---|---|---|---|---|---|
| Tag 1 (Di) | 09:00 ✅ | 21:00 🎯 | | | |
| Tag 2 (Mi) | | | 21:00 🎯 | | |
| Tag 3 (Do) | | | | 17:00 🎯 | |
| Tag 4 (Fr) | | | | | 21:00 🎯 |
| Tag 5–7 | Puffer: Nachbesserung, QK-Wiederholung, offene Fragen klären, Release | | | | |

## Logisch — Gate-Regeln

| Regel | Bedeutung |
|---|---|
| Gate = AND-Verknüpfung | Alle Exit-Kriterien **und** Freigabe müssen erfüllt sein |
| Kein Überspringen | M2 erst nach M1, M4 erst nach M2 **und** M3 |
| FAIL → Frage/Problem | `./scripts/qwen-steps.sh ask "…"` → `status=blocked`, kein nächster Schritt |
| Freigabe → `resolve` | `./scripts/qwen-steps.sh resolve F-XXX "Entscheidung"` → `status=idle` |
| Meilenstein-Status | Wird aus Schritt-Index + QK im PM-Report automatisch abgeleitet |
| Kein „fertig“ ohne QK | Jeder Meilenstein braucht bestandene QK + Eintrag im Log |

**Live-Status:** `./scripts/qwen-steps.sh report`
