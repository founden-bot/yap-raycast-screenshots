#!/bin/bash
# Run 3: a virtual Retina display as the main screen, dark appearance, Raycast with the extension loaded through
# `ray develop`, the deeplink prompt pressed, then each Store view captured (screen + every Raycast window) into out/.
set -x
mkdir -p out
t() { local s=$1; shift; perl -e 'alarm shift; exec @ARGV' "$s" "$@"; }
for f in windows display ui; do t 180 swiftc -O $f.swift -o $f-bin 2>>out/build.log; done
t 60 clang -O -fobjc-arc -framework Foundation -framework CoreGraphics vdisplay.m -o vdisplay-bin 2>>out/build.log
shot() {
  t 20 screencapture -x -m "out/$1-screen.png"
  t 20 ./windows-bin > "out/$1-windows.txt" 2>&1
  awk -F'\t' '$2=="Raycast" {split($5,b,","); if (b[3]>200 && b[4]>100) print $1}' "out/$1-windows.txt" | while read id; do t 20 screencapture -x -o -l "$id" "out/$1-raycast-$id.png"; done
  t 40 ./ui-bin tree Raycast > "out/$1-tree.txt" 2>&1
}
./ui-bin trusted > out/trusted.txt 2>&1
defaults write -g AppleInterfaceStyle Dark
nohup ./vdisplay-bin > out/vdisplay.txt 2>&1 &
sleep 6
cat out/vdisplay.txt
VID=$(sed -n 's/^virtual display \([0-9]*\).*/\1/p' out/vdisplay.txt)
t 30 ./display-bin list > out/displays-before.txt 2>&1
if [ -n "$VID" ] && [ "$VID" != "0" ]; then
  t 30 ./display-bin retina "$VID" >> out/displays.txt 2>&1; sleep 3
  t 30 ./display-bin main "$VID" >> out/displays.txt 2>&1; sleep 4
fi
t 30 ./display-bin list > out/displays-after.txt 2>&1
./ui-bin mouse 800 500
shot 00-desktop
xattr -dr com.apple.quarantine /Applications/Raycast.app
t 30 open -g -a Raycast || (nohup /Applications/Raycast.app/Contents/MacOS/Raycast > out/raycast-stdout.txt 2>&1 &)
sleep 25; shot 01-launched
EXT=ext/extensions/yap-dictation
(cd "$EXT" && t 300 npm ci --no-audit --no-fund) > out/npm.log 2>&1
(cd "$EXT" && nohup perl -e 'alarm 900; exec @ARGV' npx ray develop > "$GITHUB_WORKSPACE/out/develop.log" 2>&1 &)
for i in $(seq 1 40); do grep -q "built extension successfully" out/develop.log && break; sleep 3; done
sleep 8; shot 02-develop
t 20 open -g "raycast://extensions/yapapp/yap-dictation/search-dictations"; sleep 6; shot 03-prompt
t 20 ./ui-bin press Raycast "Always Open Command" > out/03-press.txt 2>&1
grep -q "^press" out/03-press.txt || { XY=$(t 20 ./ui-bin frame Raycast "Always Open Command"); [ -n "$XY" ] && ./ui-bin click $XY >> out/03-press.txt 2>&1; }
sleep 6; shot 10-search
./ui-bin key down; sleep 2; shot 11-second
./ui-bin type "build"; sleep 3; shot 12-build
./ui-bin key cmda; ./ui-bin key delete; sleep 2
./ui-bin key cmdk; sleep 3; shot 13-actions
./ui-bin key escape; sleep 2; ./ui-bin key escape; sleep 2
t 20 open -g "raycast://extensions/yapapp/yap-dictation/search-dictations?fallbackText=lisbon"; sleep 6; shot 14-deeplink-text
./ui-bin key escape; sleep 2; ./ui-bin key escape; sleep 2
t 20 open -g "raycast://"; sleep 4; ./ui-bin type "dictation"; sleep 4; shot 15-root
./ui-bin key escape; sleep 2
mv "$HOME/Library/Application Support/Yap" "$HOME/Library/Application Support/Yap-off"
t 20 open -g "raycast://extensions/yapapp/yap-dictation/search-dictations"; sleep 8; shot 16-no-yap
t 60 log show --last 12m --predicate 'process CONTAINS "Raycast"' --style compact > out/raycast-log.txt 2>&1
exit 0
