#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
source common.sh

echo "Killing processes on port 3001-3004"
servers() { lsof -tiTCP:3001-3004 -sTCP:LISTEN || true; }
k=$(servers)
if [ -n "$k" ]; then
  kill $k
  for _ in {1..50}; do
    [ -z "$(servers)" ] && break
    sleep 0.1
  done
  [ -z "$(servers)" ] || abort "ports 3001-3004 are still in use"
fi

mkdir -p ../logs
cd ../frameworks || exit 1
for p in */package.json; do
  (
    framework=$(dirname "$p")
    cd "$framework" || abort "cd"
    nohup pnpm --loglevel=error run "$1-test" > "../../logs/$framework.log" 2>&1 &
    echo "Starting $framework (pid $!)…"
 ) || abort "starting failed"
done

echo "Waiting for servers to start…"
for port in {3001..3004}; do
    if curl -s -f \
        --retry 60 \
        --retry-delay 1 \
        --retry-connrefused \
        --max-time 2 \
        "http://localhost:$port" > /dev/null; then
      open "http://localhost:$port"
    else
      abort ":$port not responding, see logs/"
    fi
done
