#!/bin/sh
# CCO is ephemeral by design: it calls process.exit(0) after ~5 min with no browser
# connected (or 30s after the last tab closes). To keep the container up as a service,
# relaunch it in a loop — when you open the URL again, it serves within ~2s.
set -u
PORT="${CCO_PORT:-3847}"
echo "[cco] relaunch loop on :${PORT} (CCO self-exits when idle; container stays up)"
while true; do
  claude-code-organizer --port "${PORT}"
  echo "[cco] CCO exited ($?); relaunching in 2s..."
  sleep 2
done
