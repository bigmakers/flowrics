#!/usr/bin/env bash
# JIZURA 本家(https://github.com/852wa/JIZURA)の最新版から app/jizura.js を作り直す。
# エディタ UI(12_ui.js)と書き出し(11_export.js)を除いた src/*.js を名前順に連結し、先頭にライセンス表示を付ける。
# 使い方: ./app/test/update-jizura.sh  → 差分を確認して node app/test/run.js を通してからコミット
set -euo pipefail
cd "$(dirname "$0")/.."
TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT
GIT_LFS_SKIP_SMUDGE=1 git clone -q --depth 1 https://github.com/852wa/JIZURA "$TMP/jizura"
VER="$(cat "$TMP/jizura/VERSION")"
FILES="$(cd "$TMP/jizura" && ls src/*.js | grep -v -E '12_ui|11_export')"
{
  printf '/*! JIZURA 字面 v%s engine build for Flowrics Web — https://github.com/852wa/JIZURA\n' "$VER"
  printf ' * MIT License, Copyright (c) 2026 hakoniwa. Editor UI (12_ui.js) and MP4/PNG export (11_export.js) are not included.\n'
  printf ' * Source files concatenated in order:%s\n */\n' "$(echo "$FILES" | xargs -n1 basename | tr '\n' ' ')"
  for f in $FILES; do cat "$TMP/jizura/$f"; echo; done
} > jizura.js
node -e "new Function(require('fs').readFileSync('jizura.js','utf8'))" && echo "== jizura.js を v$VER に更新しました ($(wc -c < jizura.js) bytes)"
