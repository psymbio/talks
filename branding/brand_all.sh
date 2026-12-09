#!/usr/bin/env bash
# Gives every talk a web/ folder and the shared icon.
#
# Run it from the repository root:
#
#     bash branding/brand_all.sh
#
# For a talk that has no web/ folder it runs `flutter create --platforms=web`,
# which is the only supported way to get one. That command also scatters
# project boilerplate — test/, .idea/, an .iml file — and overwrites README.md
# and .gitignore. This saves those two first, puts them back afterwards, and
# deletes the rest, so the talk is left with web/ and nothing else new.

set -euo pipefail

if [ ! -d talks ] || [ ! -d branding ]; then
  echo "Run this from the repository root (the folder holding talks/)." >&2
  exit 1
fi

root="$(pwd)"
made=0
branded=0

for dir in talks/*/; do
  name="$(basename "$dir")"
  [ -f "${dir}pubspec.yaml" ] || continue

  (
    cd "$dir"

    if [ ! -d web ]; then
      echo "== ${name}: creating web/"
      keep="$(mktemp -d)"
      for f in README.md .gitignore analysis_options.yaml; do
        [ -f "$f" ] && cp "$f" "$keep/$f"
      done

      flutter create --platforms=web . >/dev/null

      # put back anything flutter create trampled
      for f in README.md .gitignore analysis_options.yaml; do
        if [ -f "$keep/$f" ]; then
          cp "$keep/$f" "$f"
        else
          # it did not exist before, so it is boilerplate: drop it
          [ "$f" = analysis_options.yaml ] || rm -f "$f"
        fi
      done
      rm -rf "$keep"

      # and the rest of the scaffolding we never asked for
      rm -rf test .idea android ios linux macos windows
      rm -f ./*.iml
    fi

    python3 "${root}/branding/apply.py"
  )
  branded=$((branded + 1))
done

echo
echo "Branded ${branded} talks. Check what changed with:  git status --short"
