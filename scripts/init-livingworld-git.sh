#!/usr/bin/env bash
set -euo pipefail
# Initialisiert ~/LivingWorldMMO als Git-Repo (einmalig), damit Worktrees moeglich sind.
LW="${1:-$HOME/LivingWorldMMO}"
if [ ! -d "$LW" ]; then
  echo "Fehler: $LW existiert nicht."; exit 1
fi
cd "$LW"
if [ -d .git ]; then
  echo "Git-Repo existiert bereits: $LW"
  exit 0
fi
git init
# Generierte/grosse Artefakte zuerst ausschliessen, bevor irgendetwas gestagt wird
if [ ! -f .gitignore ]; then
  cat > .gitignore << 'GI'
Binaries/
Intermediate/
Saved/
DerivedDataCache/
.vs/
*.sln
GI
fi
git add -A
git commit -m "Initial LivingWorldMMO project"
echo "OK. Naechster Schritt:"
echo "  cd $LW && git worktree add ../LivingWorldMMO-code -b feat/code"
