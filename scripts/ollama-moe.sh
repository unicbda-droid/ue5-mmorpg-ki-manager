#!/usr/bin/env bash
# Sequentielles Modell-Panel ("Mixture-of-Experts"-Workflow, kein echtes Architektur-MoE).
# Ein Prompt wird nacheinander von mehreren Ollama-Modellen bewertet/bearbeitet.
# Immer nur 1 Modell geladen (CPU-only, num_gpu=0). llama-server :8080 bleibt unberuehrt.
#
# Nutzung:
#   ./scripts/ollama-moe.sh "Pruefe diese Aufgabe: ..."
#   ./scripts/ollama-moe.sh --file logs/step-6.log
#   MODELS="qwen2.5:3b huihui_ai/deepseek-r1-abliterated:8b" ./scripts/ollama-moe.sh "Prompt"
set -euo pipefail

# Default: nur Granite als 2. Meinung (QS). Optional: MODELS="qwen2.5:3b granite3.3:8b"
MODELS_DEFAULT=("granite3.3:8b")
OUTDIR="${OUTDIR:-/home/admin/Dokumente/vscodium/ue5-mmorpg-session/logs/ollama-moe}"
mkdir -p "$OUTDIR"

PROMPT=""
if [ "${1:-}" = "--file" ]; then
  [ -n "${2:-}" ] || { echo "Datei fehlt"; exit 1; }
  PROMPT="$(cat -- "$2")"
  shift 2
fi
if [ -z "$PROMPT" ]; then
  PROMPT="${1:-}"
fi
[ -n "$PROMPT" ] || { echo "Nutzung: $0 [--file datei] \"Prompt\""; exit 1; }

if [ -n "${MODELS:-}" ]; then
  # shellcheck disable=SC2206
  MODELS_ARR=($MODELS)
else
  MODELS_ARR=("${MODELS_DEFAULT[@]}")
fi

ensure_serve() {
  if curl -sf -o /dev/null http://127.0.0.1:11434/api/tags; then return; fi
  mkdir -p ~/AI/logs
  OLLAMA_NUM_GPU=0 setsid nohup ollama serve > ~/AI/logs/ollama.log 2>&1 < /dev/null & disown
  for i in $(seq 1 20); do curl -sf -o /dev/null http://127.0.0.1:11434/api/tags && return; sleep 1; done
  echo "ollama serve nicht erreichbar"; exit 1
}

stop_loaded() {
  ollama ps --noheading 2>/dev/null | awk '{print $1}' | while read -r m; do
    [ -n "$m" ] && ollama stop "$m" >/dev/null 2>&1 || true
  done
}

ensure_serve
TS="$(date +%Y%m%d-%H%M%S)"
SUMMARY="$OUTDIR/${TS}-summary.txt"
{
  echo "# Ollama MoE/Panel Run $TS"
  echo "Modelle: ${MODELS_ARR[*]}"
  echo "Prompt-Laenge: ${#PROMPT} Zeichen"
  echo
} > "$SUMMARY"

for MODEL in "${MODELS_ARR[@]}"; do
  SAFE="$(echo "$MODEL" | tr '/:' '__')"
  OUT="$OUTDIR/${TS}-${SAFE}.txt"
  echo "==> Modell: $MODEL"
  stop_loaded
  python3 - "$MODEL" "$PROMPT" "$OUT" << 'PY'
import json, sys, urllib.request
model, prompt, out = sys.argv[1], sys.argv[2], sys.argv[3]
payload = {
    "model": model,
    "prompt": prompt,
    "stream": False,
    "options": {"num_gpu": 0, "temperature": 0.2, "num_ctx": 4096}
}
req = urllib.request.Request(
    "http://127.0.0.1:11434/api/generate",
    data=json.dumps(payload).encode(),
    headers={"Content-Type": "application/json"},
)
try:
    with urllib.request.urlopen(req, timeout=600) as r:
        data = json.loads(r.read().decode())
    text = data.get("response", "")
    meta = {k: data.get(k) for k in ("total_duration","load_duration","eval_count","eval_duration")}
except Exception as e:
    text = f"[FEHLER] {e}"
    meta = {}
open(out, "w", encoding="utf-8").write(text)
print(text[:1200])
print("\n---")
print("META", meta)
PY
  echo "MODEL=$MODEL OUT=$OUT" >> "$SUMMARY"
done

stop_loaded
echo
echo "Fertig. Zusammenfassung: $SUMMARY"
echo "Ausgaben: $OUTDIR/${TS}-*.txt"
