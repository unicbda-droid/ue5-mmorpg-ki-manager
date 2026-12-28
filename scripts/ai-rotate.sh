#!/usr/bin/env bash
# VRAM-Rotation: immer nur so viele KI-Dienste laufen, wie in 16 GB passen.
set -euo pipefail

stop_llama() { systemctl --user stop llama-server 2>/dev/null || true; pkill -f '/usr/bin/llama-server' 2>/dev/null || true; }
stop_comfy() { pkill -f 'ComfyUI/main.py' 2>/dev/null || true; }
stop_ollama() { pkill -x ollama 2>/dev/null || true; }
start_llama() { systemctl --user start llama-server; }
start_comfy() {
  if curl -sf -o /dev/null http://127.0.0.1:8188/; then echo "ComfyUI laeuft bereits"; return; fi
  (cd ~/AI/ComfyUI && setsid nohup venv/bin/python main.py --enable-manager --listen 127.0.0.1 --port 8188 > ~/AI/logs/comfyui.log 2>&1 < /dev/null & disown)
  for i in $(seq 1 30); do curl -sf -o /dev/null http://127.0.0.1:8188/ && { echo "ComfyUI bereit: http://127.0.0.1:8188"; return; }; sleep 2; done
  echo "ComfyUI Start fehlgeschlagen (siehe ~/AI/logs/comfyui.log)"; return 1
}

case "${1:-status}" in
  status)
    systemctl --user is-active llama-server | xargs printf 'llama-server: %s\n'
    curl -sf -o /dev/null http://127.0.0.1:8188/ && echo 'comfyui: active' || echo 'comfyui: inactive'
    curl -sf -o /dev/null http://127.0.0.1:11434/ && echo 'ollama: active' || echo 'ollama: inactive'
    nvidia-smi --query-gpu=memory.used,memory.free --format=csv,noheader | xargs printf 'VRAM used/free: %s MiB\n'
    ;;
  ue5)
    stop_llama; stop_comfy; stop_ollama
    echo "VRAM komplett frei fuer UE5-Editor."
    ;;
  llama)
    stop_comfy; stop_ollama; start_llama
    echo "llama-server aktiv: http://127.0.0.1:8080/v1"
    ;;
  comfy)
    stop_llama; stop_ollama; start_comfy
    ;;
  ollama3b)
    stop_comfy
    if ! pgrep -x ollama >/dev/null; then setsid nohup ollama serve > ~/AI/logs/ollama.log 2>&1 < /dev/null & disown; sleep 2; fi
    ollama run qwen2.5:3b ""
    echo "Ollama qwen2.5:3b geladen: http://127.0.0.1:11434"
    ;;
  *) echo "Nutzung: $0 {status|ue5|llama|comfy|ollama3b}"; exit 1 ;;
esac
