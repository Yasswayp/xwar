#!/usr/bin/env bash
set -x
export PAPERCLIP_HOME="$HOME/.paperclip"
npm install -g paperclipai@latest || exit 1
paperclipai --version || exit 1
paperclipai onboard --yes --bind lan --no-install-service || paperclipai onboard --yes --no-install-service || exit 1
nohup paperclipai run > /tmp/paperclip.log 2>&1 &
sleep 45
tail -40 /tmp/paperclip.log || true
curl -sS -m 10 http://localhost:3100/api/health || true
