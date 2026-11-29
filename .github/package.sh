#!/usr/bin/env bash
# Builds one ready-to-run zip with the server, the collector and the dashboard.
#   .github/package.sh <runtime> <label> <output folder>
# Runtimes: win-x64, win-arm64, osx-arm64, osx-x64, linux-x64, linux-arm64.
# Build macOS zips on a Mac: Apple silicon only runs signed programs, and .NET signs them there.
set -euo pipefail
rid=$1
label=$2
mkdir -p "$3"
out=$(cd "$3" && pwd)
name="agent-mon-$label-$rid"
work=$(mktemp -d)

for app in server/AgentMon.Server collector/AgentMon.Collector; do
  dotnet publish "$app" -c Release -r "$rid" --self-contained true \
    -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:DebugType=none \
    -o "$work/$name"
done
cp README.md LICENSE "$work/$name/"
test -f "$work/$name/dashboard/index.html"

if command -v zip >/dev/null; then
  (cd "$work" && zip -qr "$out/$name.zip" "$name")
else
  # Windows build machines have PowerShell but not zip.
  pwsh -NoProfile -Command "Compress-Archive -Path '$(cygpath -w "$work/$name")' -DestinationPath '$(cygpath -w "$out/$name.zip")'"
fi
ls -la "$out"
