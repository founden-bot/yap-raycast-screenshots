#!/bin/bash
# Exploration run: capture the screen and every Raycast window at each step, with logs, into out/.
set -x
mkdir -p out
swiftc -O windows.swift -o windows-bin 2>out/swiftc.log
shot() {
  screencapture -x "out/$1-screen.png"
  ./windows-bin > "out/$1-windows.txt" 2>&1
  awk -F'\t' '$2=="Raycast" {split($5,b,","); if (b[3]>200 && b[4]>100) print $1}' "out/$1-windows.txt" | while read id; do screencapture -x -o -l "$id" "out/$1-raycast-$id.png"; done
}
system_profiler SPDisplaysDataType > out/display.txt 2>&1
shot 00-desktop
open -a Raycast; sleep 25; shot 01-launched
EXT=ext/extensions/yap-dictation
(cd "$EXT" && npm ci --no-audit --no-fund) > out/npm.log 2>&1
(cd "$EXT" && nohup npx ray develop > "$GITHUB_WORKSPACE/out/develop.log" 2>&1 &)
sleep 75; shot 02-develop
open "raycast://extensions/yapapp/yap-dictation/search-dictations"; sleep 10; shot 03-search
open "raycast://extensions/yapapp/yap-dictation/search-dictations?fallbackText=build"; sleep 8; shot 04-search-build
mv "$HOME/Library/Application Support/Yap" "$HOME/Library/Application Support/Yap-off"
open "raycast://extensions/yapapp/yap-dictation/search-dictations"; sleep 8; shot 05-no-yap
log show --last 6m --predicate 'process CONTAINS "Raycast"' --style compact > out/raycast-log.txt 2>&1
ls -la "$HOME/.config/raycast" "$HOME/Library/Application Support/com.raycast.macos" > out/raycast-dirs.txt 2>&1
exit 0
