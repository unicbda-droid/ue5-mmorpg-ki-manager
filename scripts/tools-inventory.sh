#!/usr/bin/env bash
# Live-Inventar aller freien/open-source Tools und Dienste
set -uo pipefail
echo "=== Dienste ==="
for u in llama-server www.service; do printf '%-18s %s\n' "$u" "$(systemctl --user is-active "$u" 2>/dev/null)"; done
curl -sf -o /dev/null --max-time 2 -H "Authorization: Bearer $(tr -d '\r\n' < ~/.config/opencode/llama-api-key)" http://127.0.0.1:8080/v1/models && echo "port 8080      UP" || echo "port 8080      down"
for p in 8188 11434 8443; do
  curl -sf -o /dev/null --max-time 2 "http://127.0.0.1:$p/" && echo "port $p        UP" || echo "port $p        down"
done
echo "=== KI-Modelle ==="
curl -s --max-time 2 -H "Authorization: Bearer $(tr -d '\r\n' < ~/.config/opencode/llama-api-key)" http://127.0.0.1:8080/v1/models 2>/dev/null | python3 -c "import json,sys; d=json.load(sys.stdin); print('llama.cpp:', [m['id'].split('/')[-1] for m in d.get('data',[])])" 2>/dev/null || echo 'llama.cpp: offline'
ollama list 2>/dev/null | tail -n +2 | awk '{print "ollama:   ", $1, $3}'
echo "=== Tools ==="
for c in opencode codium blender code thunderbird krita gimp cmake g++ gh docker ollama llama-server; do
  printf '%-14s %s\n' "$c" "$(command -v "$c" || echo '-')"
done
echo "=== Lokale Repos / Tutorials ==="
for d in ~/UnrealEngine ~/LivingWorldMMO ~/LivingWorldMMO-code ~/AI/ComfyUI ~/AI/stable-diffusion-webui-neo ~/opencode-llama-tutorial tutorials/nehe-opengl; do
  [ -e "$d" ] && echo "OK  $d" || echo "--  $d"
done
echo "=== VRAM / Disk ==="
nvidia-smi --query-gpu=memory.used,memory.free --format=csv,noheader | awk -F',' '{printf "VRAM used/free: %s / %s\n", $1, $2}'
df -h /home/admin | tail -1
