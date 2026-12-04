#!/bin/bash
# Exploration run 2: every step has a time limit; the screen and each Raycast window are captured at each step into out/.
set -x
mkdir -p out
t() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
t 120 swiftc -O windows.swift -o windows-bin 2>out/swiftc.log
t 120 swiftc -O display.swift -o display-bin 2>>out/swiftc.log
shot() {
  t 20 screencapture -x "out/$1-screen.png"
  t 20 ./windows-bin > "out/$1-windows.txt" 2>&1
  awk -F'\t' '$2=="Raycast" {split($5,b,","); if (b[3]>200 && b[4]>100) print $1}' "out/$1-windows.txt" | while read id; do t 20 screencapture -x -o -l "$id" "out/$1-raycast-$id.png"; done
  t 40 osascript ax.applescript > "out/$1-ax.txt" 2>&1
}
t 30 ./display-bin > out/display-modes.txt 2>&1
t 30 ./display-bin set >> out/display-modes.txt 2>&1
sleep 5
t 30 ./display-bin > out/display-modes-after.txt 2>&1
shot 00-desktop
xattr -dr com.apple.quarantine /Applications/Raycast.app
t 30 open -g -a Raycast || (nohup /Applications/Raycast.app/Contents/MacOS/Raycast > out/raycast-stdout.txt 2>&1 &)
sleep 30; shot 01-launched
for i in 1 2 3 4 5 6 7 8; do
  t 40 osascript click.applescript "Get Started" "Continue" "Next" "Skip" "Done" "Finish" "Not Now" "Later" "Maybe Later" "Start Using Raycast" "Open Raycast" "Close" "OK" > "out/02-click-$i.txt" 2>&1
  sleep 4; shot "02-step-$i"
  grep -q "nothing to click" "out/02-click-$i.txt" && break
done
t 20 defaults read com.raycast.macos > out/raycast-defaults.txt 2>&1
EXT=ext/extensions/yap-dictation
(cd "$EXT" && t 300 npm ci --no-audit --no-fund) > out/npm.log 2>&1
(cd "$EXT" && nohup perl -e 'alarm 600; exec @ARGV' npx ray develop > "$GITHUB_WORKSPACE/out/develop.log" 2>&1 &)
sleep 90; shot 03-develop
t 20 open -g "raycast://extensions/yapapp/yap-dictation/search-dictations"; sleep 12; shot 04-search
t 20 open -g "raycast://extensions/yapapp/yap-dictation/search-dictations?fallbackText=build"; sleep 10; shot 05-search-build
mv "$HOME/Library/Application Support/Yap" "$HOME/Library/Application Support/Yap-off"
t 20 open -g "raycast://extensions/yapapp/yap-dictation/search-dictations"; sleep 10; shot 06-no-yap
t 60 log show --last 10m --predicate 'process CONTAINS "Raycast"' --style compact > out/raycast-log.txt 2>&1
ls -la "$HOME/.config/raycast" "$HOME/Library/Application Support/com.raycast.macos" > out/raycast-dirs.txt 2>&1
exit 0
