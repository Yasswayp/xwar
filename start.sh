#!/usr/bin/env bash
# Start Paperclip on this Codespace (XWAR). Safe to re-run.
# Runs Paperclip on port 4100 (3100 is behind the Codespaces auth proxy)
# and exposes it publicly through a cloudflared quick tunnel.
set -e
cd /workspaces/xwar
P="$(npm root -g)/paperclipai"
if [ ! -d "$P/node_modules/split2" ]; then (cd "$P" && npm install split2 @opentelemetry/api); fi
PORT=4100
pkill -f paperclipai || true
pkill -f cloudflared || true
sleep 2
PORT=$PORT nohup paperclipai run > /tmp/pc.log 2>&1 &
rm -f /tmp/cf.log
nohup npx -y cloudflared tunnel --url http://localhost:$PORT > /tmp/cf.log 2>&1 &
U=""
for i in $(seq 1 40); do
  U=$(grep -o 'https://[a-z0-9-]*\.trycloudflare\.com' /tmp/cf.log 2>/dev/null | head -1 || true)
  [ -n "$U" ] && break
  sleep 2
done
if [ -n "$U" ]; then
  npx paperclipai allowed-hostname "${U#https://}" >/dev/null 2>&1 || true
  pkill -f paperclipai || true
  sleep 2
  PORT=$PORT nohup paperclipai run > /tmp/pc.log 2>&1 &
  sleep 8
  echo "Paperclip public URL: $U"
  echo "Local: http://localhost:$PORT  (logs: /tmp/pc.log , /tmp/cf.log)"
else
  echo "Tunnel URL not found - see /tmp/cf.log"
fi
