# Projektmanager-Übersicht — UE5 MMORPG & KI-Toolchain

**Projektleitung:** `admin` · **Laufzeitmodell:** gestaffelt über mehrere Tage, pausierbar, 1 Schritt pro Slot
**Steuerung:** `./scripts/qwen-steps.sh {status|next|auto|pause|resume|skip|goto N|reset|report}`
**Fortschritt:** `logs/steps-state.json` · **Log:** `logs/steps.log` · **Einzelschritt-Logs:** `logs/step-NN.log`

---

## 1. Tabellarisch — Meilensteine & Schritt-Matrix

| # | Phase | Arbeitsschritt | Rolle / Verantwortlich | Modell / Tool | Dauer-Soll | Abhängigkeit | QK / Freigabe | Status |
|---|---|---|---|---|---|---|---|---|
| 01 | P0 | Bestandsaufnahme & QK-Baseline | Admin | `qa.sh`, `inventory` | 10 min | — | QK-01..06 | ⬜ offen |
| 02 | P1 | Plan §26/§51 → Tickets | Plan-Agent | Qwen4-35B lokal | 30 min | 01 | QK-11 | ⬜ offen |
| 03 | P1 | Specs & Schnittstelle an Code | Plan-Agent | Qwen4-35B lokal | 30 min | 02 | QK-11/12 | ⬜ offen |
| 04 | P2 | Worktree & Build-Baseline | Code-Agent | `qwen2.5:3b` / UBT | 30 min | 03 | QK-05/08 | ⬜ offen |
| 05 | P2 | World Partition Map | Code-Agent | UBT, `feat/code` | 60 min | 04 | QK-08, PM-Freigabe | ⬜ offen |
| 06 | P2 | MassEntity 1000 NPCs | Code-Agent | UBT, C++ | 90 min | 05 | QK-08 + Akzeptanz | ⬜ offen |
| 07 | P2 | NPC-Bedürfnis-System | Code-Agent | UBT, C++ | 90 min | 03, 06 | QK-08/11 | ⬜ offen |
| 08 | P2 | Build-Bereinigung & Commit | Code-Agent | `build-ue5.sh`, `git` | 30 min | 05–07 | QK-01/05/08 | ⬜ offen |
| 09 | P3 | CC0-Assets & ComfyUI | Asset-Agent | `ai-rotate.sh comfy` | 60 min | 02 | QK-06/10 | ⬜ offen |
| 10 | P3 | Blender-Rig / Export | Asset-Agent | Blender 5.2 CLI | 45 min | 01 | QK-02/09 | ⬜ offen |
| 11 | P4 | Review & Merge `feat/code` | Admin + Code | `git`, `qa.sh` | 30 min | 08 | QK-05/08/12, **PM-Freigabe** | ⬜ offen |
| 12 | P4 | UE5-Editor Smoke-Test | Admin | `ai-rotate.sh ue5` | 60 min | 11 | QK-06 + Akzeptanz | ⬜ offen |
| 13 | P4 | Abschluss, Doku, GitHub | Admin | `qa.sh`, `gh` | 30 min | 12 | QK-01..12, 6/6 | ⬜ offen |

**Meilensteine (Gate):**
| Gate | Nach Schritt | Freigabe durch | Kriterium |
|---|---|---|---|
| G1 · Plan fest | 03 | Admin | Tickets + Specs existieren, QK-11/12 ok |
| G2 · Code standing | 08 | Admin | Build Exit 0, Branch `feat/code` commitiert |
| G3 · Assets bereit | 10 | Admin | Lizenzen dokumentiert, Rig verifiziert |
| G4 · Release | 12→13 | Admin + User | Smoke-Test bestanden, `qa.sh` 6/6 |

## 2. RACI — Rollen & Entscheidungsbefugnis

| Aufgabe | Admin (PM) | Plan-Agent | Code-Agent | Asset-Agent | User |
|---|---|---|---|---|---|
| VRAM-Rotation / Services | **R/A** | I | C | C | I |
| Plan / Specs | **A** | **R** | C | I | C |
| Code in `feat/code` | **A** | I | **R** | I | I |
| Merge nach `main` | **R/A** | I | C | I | **C** |
| Assets / Lizenzen | **A** | C | I | **R** | I |
| Pause / Resume / Reset | **R/A** | I | I | I | **A** |
| GitHub-Veröffentlichung | **R** | I | I | I | **A** |

R = ausführend · A = rechenschaftspflichtig/freigebend · C = konsultiert · I = informiert

## 3. Schematisch — Ablauf & Steuerung

```mermaid
flowchart TD
  A[Start / Status] --> B{State = paused?}
  B -- ja --> P[PAUSE: kein Schritt, Automation überspringt]
  B -- nein --> C[Schritt N aus steps/NN-*.md]
  C --> D[VRAM-Check → ai-rotate.sh llama]
  D --> E[opencode run --model llama/qwen4-35b --auto<br/>Zeitlimit STEP_TIMEOUT]
  E --> F[qa.sh + QK des Schritts]
  F -- PASS --> G[Index++ · Log · Status=idle]
  F -- FAIL/Timeout --> H[Status=error · Log · Admin-Eskalation]
  G --> I{Schritt < 13?}
  I -- ja --> A
  I -- nein --> Z[Status=done · Abschlussbericht]
  P -- resume --> A
  H -- goto N / fix --> A
```

**Zustandsmodell (`logs/steps-state.json`):**
`idle → running → idle` · `idle/paused → paused` · `paused → idle (resume)` · `running → error` · `idle → done`

## 4. Kalendrisch — Mehr-Tage-Takt (cron: 09:00 / 13:00 / 17:00 / 21:00)

| Tag | 09:00 | 13:00 | 17:00 | 21:00 | Tages-Gate |
|---|---|---|---|---|---|
| **Tag 1** (Di) | 01 Bestandsaufnahme | 02 Plan §26/§51 | 03 Specs | 04 Worktree/Baseline | **G1 Plan fest** |
| **Tag 2** (Mi) | 05 World Partition | 06 MassEntity 1000 | 07 Bedürfnisse | 08 Build & Commit | **G2 Code standing** |
| **Tag 3** (Do) | 09 CC0/ComfyUI | 10 Blender-Rig/Export | Review + Puffer | Review + Puffer | **G3 Assets bereit** |
| **Tag 4** (Fr) | 11 Review & Merge | 12 Editor-Smoke-Test | 13 Abschluss/Doku | GitHub-Anleitung push | **G4 Release** |
| **Tag 5–7** | Puffer / Nachbesserung / Offene Tickets / QK-Wiederholung | | | | Abschluss |

- **Automation:** `cron 0 9,13,17,21 * * *`, Ablauf in 7 Tagen, ruft `qwen-steps.sh auto` (prüft `paused` selbst).
- **Manuell jederzeit:** `pause` (z. B. für UE5-Editor / ComfyUI-Sitzung), `resume`, `skip`, `goto N`, `next` (sofort ein Schritt).
- **Nachtfenster:** kein Lauf, VRAM frei, Logs werden nicht überschrieben.

## 5. Logisch — Abhängigkeiten, Regeln & Eskalation

**Abhängigkeitsgraph (topologisch):**
```
01 → 02 → 03 → 04 → 05 → 06 → 07 → 08 → 11 → 12 → 13
                 ↘ 09 → 10 ───────────────────↗
```
09/10 (Assets) laufen logisch parallel zu 04–08, werden aber **nicht gleichzeitig** ausgeführt (VRAM + Dateikonflikte vermeiden).

**Entscheidungsregeln:**
| Wenn … | Dann … |
|---|---|
| `status = paused` | Automation tut nichts; `resume` erforderlich |
| llama-server nicht erreichbar | `ai-rotate.sh llama` vor Schritt |
| UE5-Editor / ComfyUI-Bildgen geplant | zuerst `pause`, dann `ai-rotate.sh ue5|comfy` |
| `qa.sh` FAIL / Schritt-Timeout | `status=error`, Schritt nicht fortgeschaltet, `logs/step-NN.log` prüfen, `goto N` nach Fix |
| Datei gehört zu `main` oder fremdem Repo | nicht schreiben; Admin/User entscheidet |
| Lizenz nicht CC0/MIT/Apache/GPL/eigen | Asset verwerfen, QK-10 FAIL |
| Disk < 30 GB frei | keine neuen Downloads/Clones, aufräumen |
| Schritt braucht未知 API/Tool | erst lokale Doku, dann GitHub/Google, nicht raten |

**Definition of Done (pro Schritt):** QK des Schritts bestanden · Log geschrieben · State fortgeschaltet · keine Secrets in Logs/Doku · Änderung dokumentiert.

**Bericht:** `./scripts/qwen-steps.sh report` → aktuelle tabellarische PM-Übersicht mit Status aus `steps-state.json`.
