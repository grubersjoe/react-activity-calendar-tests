#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
source common.sh

echo "Installing packages"
(cd .. && pnpm --loglevel=error i --ignore-scripts) || abort "installing packages failed"

echo "Building react-activity-calendar"
(
  cd ../react-activity-calendar && \
  pnpm --loglevel=error i --ignore-scripts && \
  pnpm --loglevel=error build --silent > /dev/null
) || abort "building failed"

cd ../frameworks || exit 1
for p in */package.json; do
  (
    framework=$(dirname "$p")
    cd "$framework" || abort "cd"
    target=node_modules/react-activity-calendar
    rm -rf "$target/build" "$target/package.json"
    cp -r ../../react-activity-calendar/{build,package.json} "$target/" || abort "copying build artifacts failed"
  ) || abort "copying failed"
done
