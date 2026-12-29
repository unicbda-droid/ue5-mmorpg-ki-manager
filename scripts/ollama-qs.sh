#!/usr/bin/env bash
# Projekt-QS: Modelle laufen NACHEINANDER (immer nur 1 geladen, CPU-only) ueber Projekt-Artefakte.
# "Parallel" im Sinne von mehreren Pruefperspektiven/Modellen, aber RAM-sicher serialisiert.
# Ich (Agent/Admin) kann Ausgaben sammeln/ueberwachen: logs/ollama-qs/<ts>/
#
# Nutzung:
#   ./scripts/ollama-qs.sh status
#   ./scripts/ollama-qs.sh diff                 # reviewt feat/code diff (klein, gekuerzt)
#   ./scripts/ollama-qs.sh step 6                # reviewt logs/step-6.log
#   ./scripts/ollama-qs.sh docs                  # reviewt Plan/Tasks/Fragen-Konsistenz
#   MODELS="qwen2.5:3b granite3.3:8b" ./scripts/ollama-qs.sh diff
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CODE="${CODE_DIR:-$HOME/LivingWorldMMO-code}"
OUTBASE="$DIR/logs/ollama-qs"
mkdir -p "$OUTBASE"

# Default: nur Granite als 2. Meinung (QS). Immer nur 1 Modell geladen.
# qwen2.5:3b / huihui optional manuell: MODELS="qwen2.5:3b granite3.3:8b" ./scripts/ollama-qs.sh diff
MODELS_DEFAULT=("granite3.3:8b")
if [ -n "${MODELS:-}" ]; then read -r -a MODELS_ARR <<< "$MODELS"; else MODELS_ARR=("${MODELS_DEFAULT[@]}"); fi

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

have_model() { ollama list --noheading 2>/dev/null | awk '{print $1}' | grep -Fxq "$1"; }

collect_scope() {
  local scope="$1" arg="${2:-}"
  case "$scope" in
    diff)
      {
        echo "=== GIT STATUS ==="; git -C "$CODE" status --short | head -40 || true
        echo "=== GIT LOG ==="; git -C "$CODE" log --oneline -12 || true
        echo "=== DIFF STAT main...feat/code ==="; git -C "$CODE" diff --stat main...feat/code | tail -60 || true
        echo "=== DIFF (gekürzt, max 350 Zeilen) ==="; git -C "$CODE" diff --unified=3 main...feat/code | sed -n '1,350p' || true
      }
      ;;
    step)
      local n="${arg:?Schrittnummer fehlt}"
      echo "=== STEP ${n} LOG (tail 260) ==="; tail -260 "$DIR/logs/step-${n}.log" 2>/dev/null || echo "(kein Log)"
      ;;
    docs)
      {
        echo "=== FRAGEN OFFEN ==="; grep -n '| OFFEN |' "$DIR/FRAGEN-UND-PROBLEME.md" | head -20 || true
        echo "=== TASKS PLAN (Kopf) ==="; sed -n '1,120p' "$DIR/tasks/plan.md"
        echo "=== TASKS CODE (Kopf/letzte Spec) ==="; sed -n '1,90p' "$DIR/tasks/code.md"; echo "---"; sed -n '200,260p' "$DIR/tasks/code.md"
        echo "=== PM STATUS ==="; sed -n '1,70p' "$DIR/PM-UEBERSICHT.md"
      }
      ;;
    *)
      echo "Unbekannter scope: $scope (erlaubt: diff|step N|docs)"; exit 1
      ;;
  esac
}

run_one() {
  local model="$1" scope="$2" input="$3" outfile="$4"
  echo "==> [$scope] Modell: $model (CPU-only, 1 aktiv)"
  stop_loaded
  python3 - "$model" "$scope" "$outfile" << 'PY' <<< "$input"
import json, sys, urllib.request
model, scope, out = sys.argv[1], sys.argv[2], sys.argv[3]
text_in = sys.stdin.read()
prompt = f"""Du bist ein strenger QS-Reviewer fuer ein UE5-MMO-Projekt.
Scope: {scope}
Aufgabe: pruefe den Input auf Fehler, Risiken, fehlende Akzeptanzkriterien, Build/UE5-Fallen, Inkonsistenzen.
Antworte kurz und konkret auf Deutsch.
Format:
- BEFUND: ...
- RISIKO: HOCH/MITTEL/NIEDRIG
- FIX/NAECHSTER SCHRITT: ...

INPUT:
{text_in[:18000]}
"""
payload = {"model": model, "prompt": prompt, "stream": False,
           "options": {"num_gpu": 0, "temperature": 0.2, "num_ctx": 4096, "num_predict": 700}}
req = urllib.request.Request("http://127.0.0.1:11434/api/generate", data=json.dumps(payload).encode(),
                             headers={"Content-Type": "application/json"})
try:
    with urllib.request.urlopen(req, timeout=900) as r:
        data = json.loads(r.read().decode())
    text = data.get("response", "").strip()
    meta = {"eval_count": data.get("eval_count"), "total_duration_ns": data.get("total_duration")}
except Exception as e:
    text = f"[FEHLER] {e}"; meta = {}
open(out, "w", encoding="utf-8").write(text + "\n")
print((text[:1400] or "[leer]"))
print("--- META", meta)
PY
}

case "${1:-status}" in
  status)
    echo "=== Ollama serve ==="
    curl -sf -o /dev/null http://127.0.0.1:11434/api/tags && echo "active" || echo "inactive"
    echo "=== Geladen (soll max 1 sein) ==="; ollama ps 2>/dev/null || true
    echo "=== RAM frei ==="; free -h | awk 'NR==2{print $7" frei / "$2" gesamt"}'
    echo "=== Letzte QS-Reports ==="; ls -1t "$OUTBASE" 2>/dev/null | head -10 || true
    ;;
  diff|docs|step)
    scope="$1"; arg="${2:-}"
    ensure_serve
    TS="$(date +%Y%m%d-%H%M%S)"
    RDIR="$OUTBASE/${TS}-${scope}${arg:+-$arg}"
    mkdir -p "$RDIR"
    INPUT="$(collect_scope "$scope" "$arg")"
    printf '%s\n' "$INPUT" > "$RDIR/input.txt"
    echo "QS-Run: $RDIR"
    echo "Modelle (sequenziell, 1 aktiv): ${MODELS_ARR[*]}"
    for M in "${MODELS_ARR[@]}"; do
      if ! have_model "$M"; then echo "SKIP (nicht lokal): $M" | tee "$RDIR/$(echo "$M"|tr '/:' '__').skip"; continue; fi
      SAFE="$(echo "$M" | tr '/:' '__')"
      run_one "$M" "$scope" "$INPUT" "$RDIR/${SAFE}.txt" | tee "$RDIR/${SAFE}.console.txt"
    done
    stop_loaded
    {
      echo "# QS Summary $TS $scope ${arg:-}"
      echo "Modelle: ${MODELS_ARR[*]}"
      echo "Input: $RDIR/input.txt"
      echo "Reports:"; ls -1 "$RDIR"/*.txt 2>/dev/null | sed 's#^.*/#- #'
    } > "$RDIR/SUMMARY.md"
    echo "Fertig. SUMMARY: $RDIR/SUMMARY.md"
    ;;
  *)
    echo "Nutzung: $0 {status|diff|step N|docs}"
    echo "  Modelle nacheinander, immer nur 1 geladen (CPU-only)."
    echo "  MODELS=\"granite3.3:8b\" $0 diff   (Default: nur Granite als 2. Meinung)"
    exit 1
    ;;
esac
