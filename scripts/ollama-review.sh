#!/usr/bin/env bash
# Alternierender Ollama-Review-Modus (CPU-only, kein VRAM-Konflikt mit llama-server:8080).
# Nutzung: ./scripts/ollama-review.sh {status|stop|qwen3b|deepseek8b|granite8b|granite20b|run <model>}
set -euo pipefail

ensure_serve() {
  if curl -sf -o /dev/null http://127.0.0.1:11434/api/tags; then return; fi
  mkdir -p ~/AI/logs
  OLLAMA_NUM_GPU=0 setsid nohup ollama serve > ~/AI/logs/ollama.log 2>&1 < /dev/null & disown
  for i in $(seq 1 20); do curl -sf -o /dev/null http://127.0.0.1:11434/api/tags && { echo "ollama serve bereit (CPU-only)"; return; }; sleep 1; done
  echo "ollama serve Start fehlgeschlagen (~/AI/logs/ollama.log)"; return 1
}

stop_loaded() {
  if ! curl -sf -o /dev/null http://127.0.0.1:11434/api/tags; then echo "ollama nicht aktiv"; return; fi
  ollama ps --noheading 2>/dev/null | awk '{print $1}' | while read -r m; do
    [ -n "$m" ] && echo "stoppe $m" && ollama stop "$m" >/dev/null 2>&1 || true
  done
}

run_model() {
  local model="$1"
  ensure_serve
  stop_loaded
  echo "Lade Modell (CPU-only, nur 1 aktiv): $model"
  echo "Hinweis: llama-server :8080 (GPU) bleibt unberuehrt. Beenden mit /bye oder Ctrl+D."
  OLLAMA_NUM_GPU=0 ollama run "$model"
}

case "${1:-status}" in
  status)
    echo "=== Ollama ==="
    curl -sf -o /dev/null http://127.0.0.1:11434/api/tags && echo "serve: active" || echo "serve: inactive"
    ollama ps 2>/dev/null || true
    echo "=== RAM (frei) ==="
    free -h | awk 'NR==2{print "frei: "$7" / gesamt: "$2" (benutzt: "$3")"}'
    echo "=== Modelle (lokal) ==="
    ollama list 2>/dev/null || true
    ;;
  stop)
    stop_loaded
    echo "Alle Ollama-Modelle entladen."
    ;;
  qwen3b)    run_model "qwen2.5:3b" ;;
  deepseek8b) run_model "huihui_ai/deepseek-r1-abliterated:8b" ;;
  granite8b) run_model "granite3.3:8b" ;;
  granite20b) run_model "granite-code:20b-instruct" ;;
  run)
    [ -n "${2:-}" ] || { echo "Modellname fehlt"; exit 1; }
    run_model "$2"
    ;;
  *)
    echo "Nutzung: $0 {status|stop|qwen3b|deepseek8b|granite8b|granite20b|run <model>}"
    echo "  Immer nur 1 Modell geladen, CPU-only (OLLAMA_NUM_GPU=0)."
    echo "  Projekt-Default fuer QS: granite3.3:8b (2. Meinung). qwen/deepseek optional."
    exit 1
    ;;
esac
