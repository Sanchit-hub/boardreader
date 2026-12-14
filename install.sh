#!/bin/bash
# Board Reader installer for macOS.
#   curl -fsSL https://boardreader.sanchitthareja.dev/install.sh | bash
# Downloads Board Reader 1.0.0, checks it, and puts it in Applications.
# Everything is inside main(), so a half-downloaded script never runs.

main() {
  set -euo pipefail
  local url="https://boardreader.sanchitthareja.dev/BoardReader-1.0.0.dmg"
  local sha="c21baef1022220296108e98d4ba478eabf4930a02ba9fb031e18fb63401ee7a8"
  local min_major="11"
  local dest="${BOARDREADER_DEST:-/Applications}"

  if [ "$(uname -s)" != "Darwin" ]; then
    echo "This installer is for macOS only."; exit 1
  fi
  if [ "$(uname -m)" != "arm64" ]; then
    echo "This version of Board Reader needs a Mac with Apple silicon (M1 or later)."; exit 1
  fi
  local os_major
  os_major="$(sw_vers -productVersion | cut -d. -f1)"
  if [ "$os_major" -lt "$min_major" ]; then
    echo "Board Reader needs macOS $min_major or later (this Mac has $(sw_vers -productVersion))."; exit 1
  fi
  if [ ! -w "$dest" ]; then
    dest="$HOME/Applications"
    mkdir -p "$dest"
  fi

  local tmp
  tmp="$(mktemp -d)"
  trap 'hdiutil detach -quiet "'"$tmp"'/mnt" >/dev/null 2>&1 || true; rm -rf "'"$tmp"'"' EXIT

  echo "Downloading Board Reader 1.0.0…"
  curl -fL --progress-bar -o "$tmp/BoardReader.dmg" "$url"
  if [ "$(shasum -a 256 "$tmp/BoardReader.dmg" | cut -d' ' -f1)" != "$sha" ]; then
    echo "The download didn't match the expected checksum. Nothing was installed; please try again."; exit 1
  fi

  mkdir "$tmp/mnt"
  hdiutil attach -quiet -nobrowse -readonly -mountpoint "$tmp/mnt" "$tmp/BoardReader.dmg"
  if pgrep -xq "Board Reader"; then
    echo "Closing Board Reader to update it…"
    osascript -e 'tell application id "com.boardreader.app" to quit' >/dev/null 2>&1 || true
    sleep 2
  fi
  rm -rf "$dest/Board Reader.app"
  ditto "$tmp/mnt/Board Reader.app" "$dest/Board Reader.app"

  echo "Installed: $dest/Board Reader.app"
  if [ -z "${BOARDREADER_NO_OPEN:-}" ]; then
    open "$dest/Board Reader.app"
  fi
}

main "$@"
