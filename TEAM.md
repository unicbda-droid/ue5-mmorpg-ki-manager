# Parallel-Setup: 2 Modelle an diesem Projekt

Ziel: **1 lokales Modell (llama.cpp) + 1 Cloud-Modell** arbeiten parallel, ohne Dateikonflikte.

## Rollen-Aufteilung

| Rolle | Modell (Vorschlag) | Fokus | Arbeitet in |
|---|---|---|---|
| **Plan/Doku** (Terminal 1) | lokal: `llama/qwen4-35b` | `MMORPG-Plan.md`, `tasks/plan.md`, Recherche, Design-Entscheidungen | `~/Dokumente/vscodium/ue5-mmorpg-session` (Docs/Plan) |
| **Code/Build** (Terminal 2) | `qwen2.5:3b` via Ollama (oder Cloud wie `groq/llama-3.3-70b-versatile`) | C++/UE5-Code, Build, Debug | `~/LivingWorldMMO-code` (separater Git-Worktree/Branch `feat/code`) |

> VRAM-Grenze (16 GB): UE5-Editor braucht ~10-12 GB. Deshalb nur **ein** großes lokales Modell gleichzeitig. Für echtes Parallel-Coding lieber lokal + Cloud.

## Start (2 Terminals)

### Terminal 1 — Plan/Doku (lokal)
```bash
cd ~/Dokumente/vscodium/ue5-mmorpg-session
./scripts/start-plan.sh
# oder manuell:
# opencode --model llama/qwen4-35b
```

### Terminal 2 — Code/Build (Cloud)
```bash
cd ~/Dokumente/vscodium/ue5-mmorpg-session
MODEL=groq/llama-3.3-70b-versatile ./scripts/start-code.sh
# oder manuell im Code-Worktree:
# cd ~/LivingWorldMMO-code
# opencode --model groq/llama-3.3-70b-versatile
```

Modell im laufenden Chat wechseln: `/model`.

## VRAM vor UE5-Editor (wichtig)
Der systemd-llama-service nutzt aktuell großen Kontext (viel VRAM). Für Parallelbetrieb mit Editor:

```bash
# Option A: llama stoppen (max VRAM für Editor)
systemctl --user stop llama-server

# Option B: llama VRAM-schonend neu starten (passt parallel zum Editor, ~9 GB)
./scripts/llama-parallel.sh
```

Danach Editor:
```bash
DISPLAY=:0 ~/UnrealEngine/Engine/Binaries/Linux/UnrealEditor ~/LivingWorldMMO/LivingWorld.uproject
```

## Konfliktfrei parallel arbeiten (Git-Worktrees)

Docs/Plan (dieser Ordner) liegt im Repo `~/Dokumente/vscodium` (Branch `main`) — hier nur Doku-Änderungen machen.
Code liegt in `~/LivingWorldMMO` — als eigenes Git-Repo + Worktrees verwenden:

```bash
# einmalig: LivingWorldMMO als Git-Repo initialisieren
./scripts/init-livingworld-git.sh

# Worktree für Code-Agent anlegen
cd ~/LivingWorldMMO
git worktree add ../LivingWorldMMO-code -b feat/code
```

Dann:
- Terminal 1 (Plan): arbeitet in `~/Dokumente/vscodium/ue5-mmorpg-session` (nur `.md`/Plan)
- Terminal 2 (Code): arbeitet in `~/LivingWorldMMO-code` (nur Code), Branch `feat/code`

So gibt es keine Dateikonflikte. Merges bewusst/manuell.
