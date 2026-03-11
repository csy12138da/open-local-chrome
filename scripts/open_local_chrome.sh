#!/usr/bin/env bash
set -euo pipefail

url="${1:-about:blank}"
if [[ $# -gt 0 ]]; then
  shift
fi

uid="$(id -u)"

export DISPLAY="${DISPLAY:-:1}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$uid}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}"

if [[ -z "${XAUTHORITY:-}" ]]; then
  for candidate in \
    "$XDG_RUNTIME_DIR/gdm/Xauthority" \
    "/run/user/$uid/gdm/Xauthority" \
    "$HOME/.Xauthority"
  do
    if [[ -r "$candidate" ]]; then
      export XAUTHORITY="$candidate"
      break
    fi
  done
fi

chrome_bin=""
for candidate in \
  /usr/bin/google-chrome \
  /usr/bin/google-chrome-stable \
  google-chrome \
  google-chrome-stable
do
  if command -v "$candidate" >/dev/null 2>&1; then
    chrome_bin="$(command -v "$candidate")"
    break
  fi
  if [[ -x "$candidate" ]]; then
    chrome_bin="$candidate"
    break
  fi
done

if [[ -z "$chrome_bin" ]]; then
  echo "google-chrome not found" >&2
  exit 127
fi

tmp_log="$(mktemp)"
trap 'rm -f "$tmp_log"' EXIT

"$chrome_bin" --new-window "$url" "$@" >"$tmp_log" 2>&1 &
sleep 2

if grep -Eq 'Missing X server|\$DISPLAY|The platform failed to initialize|ozone_platform_x11' "$tmp_log"; then
  cat "$tmp_log" >&2
  exit 1
fi

if [[ -s "$tmp_log" ]]; then
  cat "$tmp_log"
fi

echo "Chrome launch requested with DISPLAY=$DISPLAY"