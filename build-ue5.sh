#!/usr/bin/env bash
# UE5 Source-Build auf CachyOS — 32 Kerne, clang 23, mono 6.12, dotnet 11
# Log -> ~/ue5-build.log und ~/Dokumente/vscodium/unreal-engine-build-log/
set -o pipefail

UE_DIR="$HOME/UnrealEngine"
LOG="$HOME/ue5-build.log"
DOC_REPO="$HOME/Dokumente/vscodium/unreal-engine-build-log"

echo "=== UE5 Build Start: $(date -Is) ===" | tee -a "$LOG"

cd "$UE_DIR" || exit 1

# 1. Git Dependencies (Assets)
echo "--- Setup (git pull dependencies) ---" | tee -a "$LOG"
./Setup.sh 2>&1 | tee -a "$LOG"

# 2. GeneratedProjectFiles falls nötig
echo "--- GenerateProjectFiles ---" | tee -a "$LOG"
./GenerateProjectFiles.sh 2>&1 | tee -a "$LOG"

# 3. Engine-Build (Development Editor) — korrekter Linux-Weg: UBT via RunUBT.sh
echo "--- Engine Build ---" | tee -a "$LOG"
# llama-server ggf. vorher stoppen: RAM sparen (21 GB!)
Engine/Build/BatchFiles/RunUBT.sh UnrealEditor Linux Development 2>&1 | tee -a "$LOG"

STATUS=$?
echo "=== UE5 Build Ende: $(date -Is), Exit-Code: $STATUS ===" | tee -a "$LOG"

# Doku-Repo aktualisieren
if [ -d "$DOC_REPO" ]; then
  cp "$LOG" "$DOC_REPO/ue5-build.log"
  cd "$DOC_REPO"
  git add -A
  git commit -m "Build-Log $(date +%F_%H%M) — Exit $STATUS" 2>&1
  git push 2>&1
fi

exit $STATUS