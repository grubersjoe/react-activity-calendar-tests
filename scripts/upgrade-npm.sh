#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1
source common.sh

echo "Upgrading react-activity-calendar package"
pnpm --loglevel=error upgrade react-activity-calendar || abort "upgrading failed"

# test-local.sh overwrites the installed package, so remove it to get the npm version back
cd .. || exit 1
rm -rf node_modules/.pnpm/react-activity-calendar@*
pnpm --loglevel=error i --ignore-scripts || abort "installing packages failed"
