#!/usr/bin/env bash
# Orchestrator: instruiert den lokalen Qwen4-35B (llama-server) mit dem
# vollständigen Projekt-Auftrag (AGENTEN-AUFTRAG.md + PROJECTE.md + QK/Listen).
#
# Modi:
#   status  - Ist-Zustand, Manifest, Dienste, QK
#   prompt  - erzeugt logs/qwen-auftrag.md (ohne Ausführung, sicher zum Prüfen)
#   api     - kurzer Test-Completion an /v1/chat/completions (keine Datei-Änderungen)
#   run     - übergibt den Auftrag an `opencode run --model llama/qwen4-35b`
#
# Sicherheitsregeln: API-Key nur aus Datei, nie im Klartext; VRAM-Check; Logs ignoriert.
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"
LOGDIR="$DIR/logs"
mkdir -p "$LOGDIR"
KEYFILE="$HOME/.config/opencode/llama-api-key"
BASE="http://127.0.0.1:8080/v1"
MODEL="llama/qwen4-35b"

need_llama() {
  curl -sf --max-time 3 -H "Authorization: Bearer $(tr -d '\r\n' < "$KEYFILE")" "$BASE/models" >/dev/null \
    || { echo "FEHLER: llama-server nicht erreichbar. Zuerst: ./scripts/ai-rotate.sh llama"; exit 1; }
}

build_prompt() {
  {
    echo "# AUFTRAG AN QWEN4-35B — Alle Projekte fertigstellen"
    echo
    echo "## Instruktion"
    cat AGENTEN-AUFTRAG.md
    echo
    echo "## Projekt-Manifest"
    cat PROJECTE.md
    echo
    echo "## Qualitätskontrollen (Auszug)"
    sed -n '1,40p' QUALITAETSKONTROLLEN.md
  } > "$LOGDIR/qwen-auftrag.md"
}

case "${1:-status}" in
  status)
    echo "=== Orchestrator-Status ==="
    echo "Modell: $MODEL → $BASE"
    ./scripts/tools-inventory.sh
    echo "=== Projekt-Manifest ==="
    grep -E '^\| [0-9]+ \|' PROJECTE.md | sed 's/|[^|]*$//'
    echo "=== Qualitätskontrolle ==="
    ./scripts/qa.sh || true
    ;;
  prompt)
    build_prompt
    echo "Auftrag erzeugt: $LOGDIR/qwen-auftrag.md ($(wc -c < "$LOGDIR/qwen-auftrag.md") Bytes)"
    echo "Kein Modell aufgerufen, keine Dateien geändert."
    ;;
  api)
    need_llama
    read -r -d '' SYS << 'EOF' || true
Du bist Systemadmin & Lead Developer auf CachyOS (RTX 4090 Laptop 16 GB VRAM).
Antworte kurz im Format: PROJEKT | AKTION | TOOL | ERGEBNIS | QK-STATUS.
Halte dich strikt an VRAM-Rotation, Worktree-Trennung, Open-Source/Free-Lizenzen und QK vor "fertig".
Keine Secrets ausgeben.
EOF
    python3 - "$BASE" "$KEYFILE" "$SYS" "$LOGDIR/qwen-antwort.md" << 'PY'
import json, sys, urllib.request
base, keyfile, sysprompt, out = sys.argv[1:5]
key = open(keyfile).read().strip()
body = {
    "model": "qwen4-35b",
    "messages": [
        {"role": "system", "content": sysprompt},
        {"role": "user", "content": "Lies die Projektdokumentation (PROJECTE.md, ARBEITSPLAN.md) und bestätige kurz mit BEREIT sowie dem ersten konkreten Schritt aus Phase 1."}
    ],
    "max_tokens": 256,
    "temperature": 0.2
}
req = urllib.request.Request(base + "/chat/completions",
    data=json.dumps(body).encode(),
    headers={"Authorization": "Bearer " + key, "Content-Type": "application/json"})
with urllib.request.urlopen(req, timeout=180) as r:
    d = json.load(r)
text = d["choices"][0]["message"]["content"]
open(out, "w").write(text + "\n")
print("Antwort gespeichert:", out)
print(text)
PY
    ;;
  run)
    need_llama
    build_prompt
    if [ "${DRY_RUN:-0}" = "1" ]; then
      echo "DRY-RUN: opencode run --model $MODEL --auto \"<Auftrag aus $LOGDIR/qwen-auftrag.md>\""
      exit 0
    fi
    echo "Starte opencode run mit $MODEL ... (Log: $LOGDIR/qwen-run.log)"
    exec opencode run --model "$MODEL" --auto \
      "Führe den vollständigen Auftrag aus $LOGDIR/qwen-auftrag.md aus. Lies zuerst AGENTEN-AUFTRAG.md, PROJECTE.md, ARBEITSPLAN.md, CHECKLISTEN.md, QUALITAETSKONTROLLEN.md und die referenierten Dateien. Arbeite die Reihenfolge strikt ab, nutze die richtigen Tools, dokumentiere jeden Schritt und lass vor jedem 'fertig' ./scripts/qa.sh laufen. Berichte am Ende Fertig/Offen/Blockiert."
    ;;
  *)
    echo "Nutzung: $0 {status|prompt|api|run}"; exit 1 ;;
esac
