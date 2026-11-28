#!/usr/bin/env bash
# Create (and optionally build) the source tree of one gem5 timing model.
#
#   ./setup-model.sh MODEL [--build] [JOBS]
#   ./setup-model.sh --list
#
# gem5/ is the common base. Each model is the base plus models/MODEL.patch. The tree is created once in
# trees/MODEL/ and reused. --build compiles trees/MODEL/build/X86/gem5.opt with GCC 5 (JOBS defaults to 8).
set -eu
ROOT=$(cd "$(dirname "$0")" && pwd)
case "${1:-}" in
  ""|-h|--help) sed -n '2,8p' "$0"; exit 1 ;;
  --list) ls "$ROOT/models" | sed 's/\.patch$//'; exit 0 ;;
esac
MODEL=$1; BUILD=${2:-}; JOBS=${3:-8}
PATCH=$ROOT/models/$MODEL.patch
TREE=$ROOT/trees/$MODEL
[ -f "$PATCH" ] || { echo "unknown model '$MODEL'; models: $(ls "$ROOT/models" | sed 's/\.patch$//' | tr '\n' ' ')" >&2; exit 1; }

if [ ! -f "$TREE/.model-ready" ]; then
  echo "Creating $TREE"
  rm -rf "$TREE"; mkdir -p "$TREE"
  cp -a "$ROOT/gem5/." "$TREE/"
  # Apply as a plain patch: stop git from treating an enclosing repository as the target.
  (cd "$TREE" && GIT_CEILING_DIRECTORIES="$ROOT/trees" git apply --whitespace=nowarn "$PATCH")
  touch "$TREE/.model-ready"
fi

if [ "$BUILD" = --build ]; then
  (cd "$TREE" && CC=gcc-5 CXX=g++-5 scons build/X86/gem5.opt -j"$JOBS")
fi
