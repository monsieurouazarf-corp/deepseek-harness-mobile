#!/bin/sh
adb install -r app/build/outputs/apk/github/debug/app-github-debug.apk
adb shell cmd uimode night yes
PKG=$(adb shell pm list packages | grep dshmobile | head -1 | cut -d: -f2 | tr -d '\r')
echo "pkg=$PKG"
adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1
sleep 15
adb exec-out screencap -p > shot-dark-1.png
sleep 5
adb exec-out screencap -p > shot-dark-2.png
exit 0
