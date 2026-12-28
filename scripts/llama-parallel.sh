#!/usr/bin/env bash
set -euo pipefail
# Startet llama-server VRAM-schonend (parallel zum UE5-Editor).
# Hinweis: Ohne --n-gpu-layers nutzt llama Auto-Fit = maximale Layer = schnellste
# Inferenz (systemd-Standard). Dieses Skript limitiert bewusst fuer Koexistenz.
# Stoppt ggf. den systemd-Service, damit nicht zwei Instanzen laufen.
systemctl --user stop llama-server 2>/dev/null || true
pkill -f "llama-server.*--port 8080" 2>/dev/null || true
sleep 1

exec /usr/bin/llama-server \
  -m /home/admin/models/qwen4-gguf/Qwen4-35B-A3B-Q4_K_M-00001-of-00003.gguf \
  --mmproj /home/admin/models/qwen4-gguf/mmproj-Qwen4-35B-A3B-F16.gguf \
  -c 32768 -n 4096 --parallel 1 -b 512 -ub 256 \
  --cache-type-k q8_0 --cache-type-v q8_0 \
  --n-gpu-layers 14 --image-min-tokens 256 \
  --no-reasoning-preserve --host 127.0.0.1 --port 8080 \
  --api-key-file /home/admin/.config/opencode/llama-api-key
