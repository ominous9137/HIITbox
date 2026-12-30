#!/usr/bin/env bash
# Doet de workout op het toestel en kijkt intussen bij Android na of de app
# andere muziek stiller zet, en daarna weer loslaat.
set -euo pipefail

apk=build/app/outputs/flutter-apk/app-debug.apk
focus=$(mktemp)

adb install "$apk"
while true; do
  adb shell dumpsys audio | grep -- '-- pack: app.hiitbox.timer .*MAY_DUCK' || echo vrij
  sleep 0.5
done >"$focus" 2>/dev/null &
watcher=$!
trap 'kill $watcher' EXIT

flutter drive -d emulator-5554 --no-pub \
  --driver=test_driver/integration_test.dart --use-application-binary="$apk"

echo "Wanneer de muziek stiller stond:"
cut -c1-120 "$focus" | uniq -c
# Na de laatste keer stiller moet de muziek ook weer vrij zijn.
grep -q MAY_DUCK "$focus"
[ "$(uniq "$focus" | grep -c MAY_DUCK)" -ge 3 ]
tail -1 "$focus" | grep -q vrij
