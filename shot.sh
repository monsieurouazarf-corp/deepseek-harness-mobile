#!/bin/sh
PKG=com.labteto.dshmobile
adb install -r app/build/outputs/apk/github/debug/app-github-debug.apk
PKG=$(adb shell pm list packages | grep dshmobile | head -1 | cut -d: -f2 | tr -d '\r')
echo "pkg=$PKG"
adb reverse tcp:3190 tcp:3190
adb shell pm grant "$PKG" android.permission.POST_NOTIFICATIONS
mkdir -p shots

snap() { sleep 2; adb exec-out screencap -p > "shots/$1.png"; adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; adb pull /sdcard/u.xml "shots/$1.xml" >/dev/null 2>&1; }
tap() {
  adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; adb pull /sdcard/u.xml u.xml >/dev/null 2>&1
  line=$(sed 's/></>\n</g' u.xml | grep -i "text=\"$1\"" | head -1)
  [ -z "$line" ] && line=$(sed 's/></>\n</g' u.xml | grep -i "content-desc=\"$1\"" | head -1)
  b=$(echo "$line" | sed -n 's/.*bounds="\[\([0-9]*\),\([0-9]*\)\]\[\([0-9]*\),\([0-9]*\)\]".*/\1 \2 \3 \4/p')
  if [ -z "$b" ]; then echo "tap: '$1' not found"; return 1; fi
  set -- $b; adb shell input tap $(( ($1+$3)/2 )) $(( ($2+$4)/2 )); echo "tap ok"
}

run_theme() {
  T=$1
  adb shell cmd uimode night $( [ "$T" = dark ] && echo yes || echo no )
  adb shell am force-stop "$PKG"
  adb shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null
  sleep 12
  snap "$T-01-connexion"
  tap "Local network"; snap "$T-02-reseau-local"
  tap "Relay"; snap "$T-03-relais"
  tap "Local network"; sleep 1
  # champ d'adresse : premier EditText
  adb shell uiautomator dump /sdcard/u.xml >/dev/null 2>&1; adb pull /sdcard/u.xml u.xml >/dev/null 2>&1
  b=$(sed 's/></>\n</g' u.xml | grep "EditText" | head -1 | sed -n 's/.*bounds="\[\([0-9]*\),\([0-9]*\)\]\[\([0-9]*\),\([0-9]*\)\]".*/\1 \2 \3 \4/p')
  if [ -n "$b" ]; then
    set -- $b; adb shell input tap $(( ($1+$3)/2 )) $(( ($2+$4)/2 ))
    adb shell input text "127.0.0.1:3190"; snap "$T-04-adresse"
    adb shell input keyevent 4
    tap "Connect" || tap "Continue"; sleep 10; snap "$T-05-apres-connexion"
    tap "Skip"; sleep 3; snap "$T-06-suite"
  fi
}
run_theme dark
run_theme light
exit 0
