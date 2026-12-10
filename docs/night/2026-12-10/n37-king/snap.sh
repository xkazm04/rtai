#!/usr/bin/env bash
# n37 king: mirrors the working tree into build/snap so numbers can run there while the tree is edited.
#   snap.sh            -> build/snap = the tree as it stands (run right after a commit: = HEAD)
set -u
ROOT="C:/Users/kazda/kiro/gtai-wt/n37-king"; SNAP="$ROOT/build/snap"
mkdir -p "$SNAP"
for d in project tools; do
  robocopy "$(cygpath -w "$ROOT/$d")" "$(cygpath -w "$SNAP/$d")" //MIR //NFL //NDL //NJH //NJS //NP //R:1 //W:1 > /dev/null
done
cp "$ROOT"/*.toml "$ROOT"/*.json "$ROOT"/justfile "$SNAP"/ 2>/dev/null
echo "snap: $(git -C "$ROOT" rev-parse --short HEAD) + $(git -C "$ROOT" status --short -- project | wc -l) uncommitted project paths -> $SNAP"
