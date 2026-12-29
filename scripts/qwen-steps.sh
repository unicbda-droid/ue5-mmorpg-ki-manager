#!/usr/bin/env bash
# Pausierbarer Schritt-Controller für Qwen4-35B (mehrere Stunden/Tage).
# Jeder Schritt ist eine Datei in steps/NN-*.md; State liegt in logs/steps-state.json.
# WICHTIG: Diese Datei NICHT editieren, solange ein Schritt läuft (bash liest
# die Datei inkrementell → Byte-Offset-Verschiebung führt zu Fehlmeldungen).
# Nutzung: status | next | auto | pause | resume | skip | goto N | reset
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$DIR"
STEPS_DIR="$DIR/steps"
LOGDIR="$DIR/logs"
STATE="$LOGDIR/steps-state.json"
SHIFT_LOG="$LOGDIR/steps.log"
KEYFILE="$HOME/.config/opencode/llama-api-key"
MODEL="${MODEL:-llama/qwen4-35b}"
mkdir -p "$LOGDIR"

mapfile -t STEPS < <(find "$STEPS_DIR" -maxdepth 1 -name '*.md' | sort)
N=${#STEPS[@]}
[ "$N" -gt 0 ] || { echo "Keine Schrittdateien in $STEPS_DIR"; exit 1; }

py_state() { # python3 helper: get/set Felder
  python3 - "$STATE" "$@" << 'PY'
import json, sys, os
p = sys.argv[1]
d = json.load(open(p)) if os.path.exists(p) else {"index": 0, "status": "idle", "history": []}
a = sys.argv[2:]
if a[0] == "get":
    print(d.get(a[1], ""))
elif a[0] == "set":
    key, val = a[1], a[2]
    if val.isdigit(): val = int(val)
    d[key] = val
    json.dump(d, open(p, "w"), indent=2, ensure_ascii=False)
elif a[0] == "bump":
    idx, note = int(d["index"]), a[1]
    d["history"].append({"step": idx + 1, "file": os.path.basename(STEPS[idx]) if False else "", "note": note})
    d["index"] = min(idx + 1, len(STEPS) if False else 9999)
    json.dump(d, open(p, "w"), indent=2, ensure_ascii=False)
PY
}

get() { python3 -c 'import json,sys,os; p=sys.argv[1]; d=json.load(open(p)) if os.path.exists(p) else {"index":0,"status":"idle","history":[]}; print(d.get(sys.argv[2],""))' "$STATE" "$1"; }
setf() { python3 -c 'import json,sys; p=sys.argv[1]; d=json.load(open(p)); v=sys.argv[3]; d[sys.argv[2]]=int(v) if v.isdigit() else v; json.dump(d,open(p,"w"),indent=2,ensure_ascii=False)' "$STATE" "$1" "$2"; }
log() { printf '%s | %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*" | tee -a "$SHIFT_LOG"; }

idx="$(get index)"; st="$(get status)"
[ -f "$STATE" ] || echo '{"index": 0, "status": "idle", "history": []}' > "$STATE"

cur_file() { [ "$idx" -lt "$N" ] && echo "${STEPS[$idx]}" || echo ""; }

ISSUES="$DIR/FRAGEN-UND-PROBLEME.md"
QUESTIONS_LOG="$LOGDIR/fragen.log"

case "${1:-status}" in
  report)
    echo "=== PM-Report: Qwen4 Schritt-Lauf ==="
    echo "Status: $(get status) | Fortschritt: $((idx+1))/$N | $(date '+%Y-%m-%d %H:%M:%S')"
    printf '%-4s %-10s %-22s %-14s %s\n' 'NR' 'PHASE' 'SCHRITT' 'STATUS' 'QK'
    for ((i=0; i<N; i++)); do
      f="$(basename "${STEPS[$i]}")"
      num="$(printf '%02d' $((i+1)))"
      phase="$(grep -m1 '^| '"$num"' |' "$DIR/PM-UEBERSICHT.md" 2>/dev/null | awk -F'|' '{gsub(/ /,"",$3); print $3}')"
      qk="$(grep -m1 '^| '"$num"' |' "$DIR/PM-UEBERSICHT.md" 2>/dev/null | awk -F'|' '{gsub(/ /,"",$9); print $9}')"
      if [ "$i" -lt "$idx" ]; then s="ERLEDIGT"; elif [ "$i" -eq "$idx" ]; then s="$st"; else s="OFFEN"; fi
      printf '%-4s %-10s %-22s %-14s %s\n' "$num" "${phase:-—}" "${f:0:22}" "$s" "${qk:-—}"
    done
    echo "Offene Fragen/Probleme: $(grep -c '| OFFEN |' "$ISSUES" 2>/dev/null || true)"
    echo "=== Meilensteine ==="
    printf '%-5s %-22s %-8s %s\n' 'ID' 'NAME' 'NACH' 'STATUS'
    grep -E '^\| \*\*M[0-9]' "$DIR/MEILENSTEINE.md" | while IFS='|' read -r _ id name after _ rest; do
      id="$(echo "$id" | tr -d ' *')"; name="$(echo "$name" | sed 's/^ *//;s/ *$//')"
      n="$(echo "$after" | grep -oE '[0-9]+' | head -1)"
      if [ -n "$n" ] && [ "$idx" -ge "$n" ]; then ms="ERREICHT"; else ms="OFFEN"; fi
      printf '%-5s %-22s %-8s %s\n' "$id" "${name:0:22}" "Schritt $n" "$ms"
    done
    echo "Log: $SHIFT_LOG"
    ;;
  issues)
    echo "=== Offene Fragen & Probleme ==="
    grep '| OFFEN |' "$ISSUES" || echo "(keine offenen Einträge)"
    echo "Log: $QUESTIONS_LOG"
    ;;
  ask)
    Q="${2:?Frage/Problem angeben}"
    COUNT="$(grep -cE '^\| F-[0-9]{3} \|' "$ISSUES" 2>/dev/null || true)"; COUNT="${COUNT:-0}"
    ID="$(printf 'F-%03d' $((COUNT + 1)))"
    LINE="| $ID | $((idx+1)) | FRAGE | $Q | User/Admin | — | — | OFFEN | $(date +%F) |"
    python3 - "$ISSUES" "$LINE" << 'PY'
import sys
p, line = sys.argv[1], sys.argv[2]
s = open(p).read()
s = s.replace("| — | — | — | *(keine offenen Einträge)* | — | — | — | — | — |", line) if "*(keine offenen Einträge)*" in s else s.rstrip() + "\n" + line
open(p, "w").write(s + "\n")
PY
    printf '%s | %s | SCHRITT %s | %s\n' "$(date '+%F %T')" "$ID" "$((idx+1))" "$Q" >> "$QUESTIONS_LOG"
    setf status blocked
    log "FRAGE/Problem gestellt ($ID, Schritt $((idx+1))): $Q → Lauf BLOCKIERT"
    echo "$ID eingetragen und gestellt. Lauf blockiert bis resolve."
    echo "Bitte beantworten: ./scripts/qwen-steps.sh resolve $ID \"Antwort/Entscheidung\""
    ;;
  resolve)
    ID="${2:?ID angeben (z.B. F-001)}"; ANS="${3:?Antwort/Lösung angeben}"
    python3 - "$ISSUES" "$ID" "$ANS" << 'PY'
import sys
p, id_, ans = sys.argv[1], sys.argv[2], sys.argv[3]
lines = open(p).read().splitlines()
out = []
for l in lines:
    if l.startswith("| " + id_ + " |"):
        parts = [x.strip() for x in l.strip().strip('|').split('|')]
        while len(parts) < 9: parts.append('—')
        parts[5], parts[6], parts[7], parts[8] = ans, "Lauf freigegeben, Schritt erneut prüfen", "GELÖST", __import__('datetime').date.today().isoformat()
        l = "| " + " | ".join(parts) + " |"
    out.append(l)
open(p, "w").write("\n".join(out) + "\n")
PY
    printf '%s | %s | GELÖST | %s\n' "$(date '+%F %T')" "$ID" "$ANS" >> "$QUESTIONS_LOG"
    setf status idle
    log "GELÖST $ID: $ANS → Lauf freigegeben (Schritt $((idx+1)))"
    echo "$ID gelöst. Weiter: ./scripts/qwen-steps.sh next (oder goto $((idx+1)))"
    ;;
  status)
    echo "=== Qwen4 Schritt-Lauf ==="
    echo "Status:  $st   | Schritt $((idx+1))/$N"
    echo "Fragen:  $(grep -c '| OFFEN |' "$ISSUES" 2>/dev/null || true) offen"
    f="$(cur_file)"; [ -n "$f" ] && echo "Aktuell: $(basename "$f")" || echo "Aktuell: (alle Schritte erledigt)"
    echo "State:   $STATE"
    echo "Pause:   ./scripts/qwen-steps.sh pause | Weiter: ./scripts/qwen-steps.sh resume | Nächster: next"
    echo "=== VRAM / Dienste ==="
    ./scripts/tools-inventory.sh | sed -n '1,8p'
    ;;
  pause)
    setf status paused; log "PAUSE bei Schritt $((idx+1))/$N"; echo "Pausiert. Automation überspringt Läufe bis resume."
    ;;
  resume)
    if grep -q '| OFFEN |' "$ISSUES"; then
      echo "NICHT fortsetzbar: offene Fragen/Probleme vorhanden. Zuerst resolve (siehe ./scripts/qwen-steps.sh issues)."
      exit 1
    fi
    setf status idle; log "RESUME ab Schritt $((idx+1))/$N"; echo "Fortgesetzt."
    ;;
  skip)
    if [ "$idx" -lt "$N" ]; then
      log "SKIP Schritt $((idx+1)): $(basename "${STEPS[$idx]}")"
      setf index $((idx+1)); setf status idle
    fi
    ;;
  goto)
    n="${2:?Nummer angeben}"; [ "$n" -ge 1 ] && [ "$n" -le "$N" ] || { echo "1..$N"; exit 1; }
    setf index $((n-1)); setf status idle; log "GOTO Schritt $n"; echo "Springe zu Schritt $n."
    ;;
  reset)
    setf index 0; setf status idle; log "RESET auf Schritt 1"; echo "Zurückgesetzt."
    ;;
  auto)
    if [ "$st" = "paused" ] || [ "$st" = "blocked" ]; then echo "$st — kein Schritt ausgeführt."; exit 0; fi
    exec "$0" next
    ;;
  next)
    if [ "$st" = "paused" ] || [ "$st" = "blocked" ]; then echo "Status $st — erst resume / resolve."; exit 0; fi
    f="$(cur_file)"
    if [ -z "$f" ]; then echo "Alle $N Schritte erledigt."; setf status done; exit 0; fi
    # Hauptprogramm: llama-server soll autonom laufen (keine AI-Rotation).
    # Nebenprogramm-Rotation (Ollama/CPU+DRAM) nur manuell separat.
    if ! curl -sf --max-time 3 -H "Authorization: Bearer $(tr -d '\r\n' < "$KEYFILE")" http://127.0.0.1:8080/v1/models >/dev/null; then
      echo "WARNUNG: llama-server :8080 nicht erreichbar. Kein Auto-Rotate (Hauptprogramm laeuft autonom). Bitte Server manuell starten."
    fi
    TITLE="$(head -1 "$f" | sed 's/^# *//')"
    setf status running
    log "START Schritt $((idx+1))/$N: $TITLE"
    LIMIT="${STEP_TIMEOUT:-2700}"   # default 45 min pro Schritt
    # Isoliertes Schritt-Verzeichnis: verhindert, dass der Agent automatisch alle
    # Doku-Dateien des Projekts in den 16k-Kontext laedt (Ursache von F-001/F-002).
    SB="$LOGDIR/sandbox/step-$((idx+1))"
    rm -rf "$SB"; mkdir -p "$SB"
    {
      echo "# Schritt $((idx+1)) von $N — $(head -1 "$f")"
      echo "Projektordner: $DIR"
      echo
      cat "$f"
      echo
      echo "## Kurzregeln"
      echo "- VRAM-Rotation: ./scripts/ai-rotate.sh {llama|comfy|ue5|ollama3b}"
      echo "- Plan/Doku nur in $DIR, Code nur in ~/LivingWorldMMO-code (feat/code)"
      echo "- Nur Open Source/Free (CC0/MIT/Apache/GPL), keine Secrets ausgeben"
      echo "- Vor 'fertig': cd $DIR && ./scripts/qa.sh (6/6)"
      echo "- Bei Unklarheit/Problem: cd $DIR && ./scripts/qwen-steps.sh ask \"Frage\" → blockiert Lauf"
      echo "- KONTEXTSCHUTZ: keine Datei > 5 KB vollständig lesen! MMORPG-Plan.md (75 KB) NUR mit sed -n 'A,Bp' laut Schrittdatei; UE5-Engine-Header/Quellcode NIE ganz lesen, nur grep -n -m 10; keine Verzeichnis-Listings des Projektordners."
      echo "- OUTPUT-SCHUTZ: mehrere kleine Edit-/Write-Calls (je < 1200, max. ~3000 Tokens), nach jeder Dateigruppe Zwischenstand-Commit auf feat/code (F-013/F-014)."
    } > "$SB/AUFGABE.md"
    PROMPT="Lies AUSSCHLIESSLICH AUFGABE.md in diesem Verzeichnis und führe genau diesen einen Schritt aus. Lies KEINE anderen Dateien automatisch und kein Verzeichnis-Listing des Projektordners; falls eine bestimmte Datei benötigt wird, lies nur diese eine gezielt per Absolutpfad. Bericht im Format: PROJEKT | AKTION | TOOL | ERGEBNIS | QK-STATUS."
    if timeout "$LIMIT" opencode run --model "$MODEL" --auto "$PROMPT" "$SB" > "$LOGDIR/step-$((idx+1)).log" 2>&1; then
      ./scripts/qa.sh >> "$LOGDIR/step-$((idx+1)).log" 2>&1 || true
      log "ENDE  Schritt $((idx+1))/$N: $TITLE (Log: step-$((idx+1)).log)"
      setf index $((idx+1)); setf status idle
      echo "Fertig: Schritt $((idx+1))/$N. Nächster: ./scripts/qwen-steps.sh next (oder pause)"
    else
      setf status error
      log "FEHLER Schritt $((idx+1))/$N: $TITLE (siehe step-$((idx+1)).log)"
      echo "Schritt $((idx+1)) fehlgeschlagen / Timeout. Status=error. Log: $LOGDIR/step-$((idx+1)).log"
      exit 1
    fi
    ;;
  *)
    echo "Nutzung: $0 {status|next|auto|pause|resume|skip|goto N|reset}"
    echo "  STEP_TIMEOUT=600 $0 next   # Zeitlimit pro Schritt (Sekunden)"
    exit 1 ;;
esac
