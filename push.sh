#!/usr/bin/env bash
# Kullanim: bash push.sh https://github.com/KULLANICI/REPO.git
set -e
REMOTE="$1"
[ -z "$REMOTE" ] && { echo "Kullanim: bash push.sh <repo-url>"; exit 1; }
TMP=$(mktemp -d)
git clone "$REMOTE" "$TMP/repo" || { mkdir -p "$TMP/repo"; git -C "$TMP/repo" init -b main; git -C "$TMP/repo" remote add origin "$REMOTE"; }
cp -r architecture.md business-context.md c4 docs "$TMP/repo/"
cd "$TMP/repo"
git add architecture.md business-context.md c4 docs
git commit -m "Add ColdChain Monitor business context and C4 architecture"
git push -u origin HEAD
