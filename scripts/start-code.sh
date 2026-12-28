#!/usr/bin/env bash
set -euo pipefail
# Terminal 2: Code/Build (Cloud-Modell empfohlen), arbeitet im Code-Worktree
DOCS_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CODE_DIR="${CODE_DIR:-$HOME/LivingWorldMMO-code}"
FALLBACK_DIR="$HOME/LivingWorldMMO"
MODEL="${MODEL:-groq/llama-3.3-70b-versatile}"

if [ -d "$CODE_DIR" ]; then
  DIR="$CODE_DIR"
elif [ -d "$FALLBACK_DIR" ]; then
  echo "Hinweis: Worktree $CODE_DIR nicht gefunden, nutze $FALLBACK_DIR"
  echo "         Fuer konfliktfreies Parallel-Arbeiten: ./scripts/init-livingworld-git.sh && (cd ~/LivingWorldMMO && git worktree add ../LivingWorldMMO-code -b feat/code)"
  DIR="$FALLBACK_DIR"
else
  echo "Fehler: weder $CODE_DIR noch $FALLBACK_DIR existiert."
  exit 1
fi

cd "$DIR"
echo "== Code/Build Session =="
echo "Dir:   $DIR"
echo "Model: $MODEL"
echo "Hinweis: fuer VRAM-Parallelbetrieb llama klein starten oder stoppen (siehe TEAM.md)"
echo
exec opencode --model "$MODEL"
