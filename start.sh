#!/usr/bin/env bash
# Start Paperclip on this Codespace (XWAR). Safe to re-run.
set -e
cd /workspaces/xwar
P="$(npm root -g)/paperclipai"
if [ ! -d "$P/node_modules/split2" ]; then (cd "$P" && npm install split2 @opentelemetry/api); fi
HOST="${CODESPACE_NAME}-3100.app.github.dev"
npx paperclipai allowed-hostname "$HOST" >/dev/null 2>&1 || true
pkill -f paperclipai || true
sleep 2
nohup paperclipai run > /tmp/pc.log 2>&1 &
echo "Paperclip started: https://$HOST   (log: /tmp/pc.log)"
