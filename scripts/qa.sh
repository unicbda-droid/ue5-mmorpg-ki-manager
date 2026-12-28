#!/usr/bin/env bash
# Qualitätskontrolle QK-01..QK-06 (siehe QUALITAETSKONTROLLEN.md)
set -uo pipefail
cd "$(dirname "${BASH_SOURCE[0]}")/.."
FAIL=0
chk() { if eval "$2" >/dev/null 2>&1; then echo "PASS $1"; else echo "FAIL $1"; FAIL=$((FAIL+1)); fi; }

echo "=== QK ==="
chk "QK-01 Shell-Syntax" 'for f in scripts/*.sh build-ue5.sh; do bash -n "$f" || exit 1; done'
chk "QK-02 Python-Syntax" 'python3 -m py_compile ~/Dokumente/vscodium/blender-laufender-mensch/build_figur.py ~/Dokumente/vscodium/blender-laufender-mensch/animiere_lauf.py'
chk "QK-03 llama-server /v1/models" 'curl -sf -H "Authorization: Bearer $(tr -d "\r\n" < ~/.config/opencode/llama-api-key)" http://127.0.0.1:8080/v1/models | grep -q Qwen4'
chk "QK-04 Ollama qwen2.5:3b" 'ollama list | grep -q "qwen2.5:3b"'
chk "QK-05 Git-Worktree feat/code" 'git -C ~/LivingWorldMMO worktree list | grep -q "feat/code"'
chk "QK-06 VRAM < 16000 MiB (Auto-Fit ~15,2 GB)" '[ "$(nvidia-smi --query-gpu=memory.used --format=csv,noheader,nounits | head -1)" -lt 16000 ]'
echo "=== $((6-FAIL))/6 bestanden ==="
exit "$FAIL"
