#!/bin/bash
# Needs an X server and xdotool: xvfb-run test/linux-x11.sh
set -euo pipefail
cd "$(dirname "$0")/.."
export JIGGLER_INTERVAL=1 JIGGLER_IDLE=2
fail() { echo "FAIL: $*"; ./jiggler-off; exit 1; }
idle() { python3 linux/jiggler.py --idle; }
over() { awk "BEGIN{exit !($1 > $2)}"; }

xdotool mousemove 200 150
./jiggler-status | grep KAPALI
sleep 5; i=$(idle); echo "off: idle $i"; over "$i" 4 || fail "idle time should grow while off"
before=$(xdotool getmouselocation)
./jiggler-on
./jiggler-on | grep "zaten acik"
./jiggler-status | grep ACIK
sleep 3
for _ in 1 2 3 4 5; do sleep 1; i=$(idle); echo "on: idle $i"; over "$i" 3.5 && fail "idle time should stay low while on"; done
./jiggler-off | grep kapandi
[ "$(xdotool getmouselocation)" = "$before" ] || fail "cursor moved away: $before"
./jiggler-status | grep KAPALI
pgrep -f linux/jiggler.py && fail "process still running"
sleep 5; i=$(idle); echo "off again: idle $i"; over "$i" 4 || fail "idle time should grow after off"
echo PASS
