#!/usr/bin/env bash

# Build, install, and collect first-screen evidence from the booted iOS Simulator.
# Prerequisites: Xcode Simulator running, `agent-device doctor` passing.
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ios_dir="$(cd "$script_dir/.." && pwd)"
project="$ios_dir/mymiao.xcodeproj"
derived_data="${TMPDIR:-/tmp}/meowmove-agent-device-build"
app="$derived_data/Build/Products/Debug-iphonesimulator/mymiao.app"
artifacts="$ios_dir/artifacts/agent-device"

mkdir -p "$artifacts"

agent-device doctor
xcodebuild \
  -project "$project" \
  -scheme mymiao \
  -configuration Debug \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath "$derived_data" \
  CODE_SIGNING_ALLOWED=NO \
  build

# agent-device can return a non-zero status after a successful install when its
# daemon reports a non-blocking warning. Continue so an already installed build
# can still be launched and its UI evidence collected.
if ! agent-device install "$app" --platform ios; then
  echo "Warning: agent-device reported an install warning; attempting to launch the installed app." >&2
fi
agent-device open meowmove.mymiao --platform ios --relaunch \
  --launch-console "$artifacts/launch-console.log"
agent-device snapshot -i
agent-device screenshot "$artifacts/login.png"
agent-device close
