#!/usr/bin/env bash
# Start Paperclip on this Codespace (XWAR). Safe to re-run.
# Stable public URL: https://<codespace>-4100.app.github.dev
# The port must be public once per codespace:
#   gh codespace ports visibility 4100:public -c <codespace>
set -e
cd /workspaces/xwar
P="$(npm root -g)/paperclipai"
if [ ! -d "$P/node_modules/split2" ]; then (cd "$P" && npm install split2 @opentelemetry/api); fi
PORT=4100
HOST="${CODESPACE_NAME}-4100.app.github.dev"
npx paperclipai allowed-hostname "$HOST" >/dev/null 2>&1 || true
pkill -f paperclipai || true
sleep 2
PORT=$PORT nohup paperclipai run > /tmp/pc.log 2>&1 &
sleep 6
echo "Paperclip: https://$HOST"
echo "Log: /tmp/pc.log"

# xwar-tools MCP service
if pgrep -f "node server.mjs" >/dev/null 2>&1; then :; else (cd /workspaces/xwar/xwar-tools && nohup node server.mjs > /tmp/xwar-tools.log 2>&1 &); fi
