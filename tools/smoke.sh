#!/usr/bin/env bash
# Emülatörde her APK'yı kurup açar; açık kalıp kalmadığını RESULT.txt'ye yazar.
PKG=com.eren.escapefromthechef
OUT=build/android
: > $OUT/RESULT.txt
for A in $OUT/*.apk; do
  N=$(basename "$A" .apk)
  adb uninstall $PKG >/dev/null 2>&1
  adb install -r "$A" > $OUT/$N-install.txt 2>&1
  adb logcat -c
  adb shell monkey -p $PKG -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
  sleep 30
  adb exec-out screencap -p > $OUT/$N-screen.png 2>/dev/null
  PID=$(adb shell pidof $PKG | tr -d '\r')
  adb logcat -d > $OUT/$N-logcat-full.txt 2>/dev/null
  grep -iE "godot|AndroidRuntime|FATAL|$PKG" $OUT/$N-logcat-full.txt > $OUT/$N-logcat.txt
  if grep -q "Unable to start engine" $OUT/$N-logcat-full.txt; then R="BASLAMADI (Unable to start engine)"
  elif [ -z "$PID" ]; then R="COKTU/KAPANDI"
  else R="ACIK KALDI (calisiyor)"; fi
  echo "$N : $R" | tee -a $OUT/RESULT.txt
  echo "---- $N godot/FATAL satirlari ----"
  grep -aE " godot |Godot  *:|FATAL|AndroidRuntime" $OUT/$N-logcat-full.txt | grep -v "InitEngine\|OnStart\|OnResume\|OnInitRender" | cut -c1-260 | head -60
  echo "---- $N logcat: uygulama sureci E/W satirlari ----"
  APID=$(grep -a "Start proc .*$PKG" $OUT/$N-logcat-full.txt | head -1 | sed -E 's/.*pid=([0-9]+).*/\1/; t; s/.*/x/')
  grep -aE " [EF] (AndroidRuntime|Godot|godot|GodotPlugin|System.err|DEBUG|libc|ActivityManager)|FATAL|Caused by|Exception|Plugin" $OUT/$N-logcat-full.txt | grep -v "InitEngine" | cut -c1-300 | head -80
  echo "---- $N APK icerik (assets, imported haric) ----"
  unzip -l "$A" | awk '{print $1, $4}' | grep "assets/" | grep -v "godot/imported" | head -80
done
