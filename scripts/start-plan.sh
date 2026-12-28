#!/usr/bin/env bash
set -euo pipefail
# Terminal 1: Plan/Doku (lokales Modell)
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODEL="${MODEL:-llama/qwen4-35b}"
cd "$DIR"
echo "== Plan/Doku Session =="
echo "Dir:   $DIR"
echo "Model: $MODEL"
echo "Hinweis: llama-server muss laufen (systemctl --user start llama-server)"
echo
exec opencode --model "$MODEL"
