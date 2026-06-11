#!/usr/bin/env bash
set -euo pipefail

profile="${NLM_PROFILE:-default}"
screen_width="${SCREEN_WIDTH:-1440}"
screen_height="${SCREEN_HEIGHT:-1000}"
chrome_profile_dir="/root/.notebooklm-mcp-cli/chrome-profiles/${profile}"

mkdir -p "$chrome_profile_dir"
rm -f \
  "$chrome_profile_dir"/SingletonCookie \
  "$chrome_profile_dir"/SingletonLock \
  "$chrome_profile_dir"/SingletonSocket

cleanup() {
  jobs -p | xargs -r kill 2>/dev/null || true
}
trap cleanup EXIT

Xvfb "$DISPLAY" -screen 0 "${screen_width}x${screen_height}x24" -nolisten tcp &
x11vnc -display "$DISPLAY" -forever -shared -nopw -listen 0.0.0.0 -xkb -rfbport 5900 >/tmp/x11vnc.log 2>&1 &
websockify --web=/usr/share/novnc 0.0.0.0:7900 localhost:5900 >/tmp/websockify.log 2>&1 &

chromium \
  --no-sandbox \
  --disable-dev-shm-usage \
  --disable-gpu \
  --user-data-dir="$chrome_profile_dir" \
  --remote-debugging-address=127.0.0.1 \
  --remote-debugging-port=9222 \
  https://notebooklm.google.com/ >/tmp/chromium.log 2>&1 &

echo "NotebookLM auth browser is running."
echo "Open the mapped noVNC URL from: docker compose port notebooklm-auth 7900"
echo "After sign-in, auth is saved into the notebooklm-auth Docker volume."

while true; do
  if nlm login --provider openclaw --cdp-url http://127.0.0.1:9222 --profile "$profile"; then
    echo "NotebookLM authentication saved for profile: ${profile}"
    tail -f /dev/null
  fi

  echo "Authentication did not complete. Keeping browser open and retrying in 5 seconds..."
  sleep 5
done
