#!/bin/bash
# Checks the virtual mouse at kernel level. Needs read access to /dev/uinput and /dev/input.
set -euo pipefail
cd "$(dirname "$0")/.."
export WAYLAND_DISPLAY=wayland-test JIGGLER_INTERVAL=1
./jiggler-on
python3 - <<'PY'
import glob, os, struct, time
node = next(f"/dev/input/{os.path.basename(p)}" for p in glob.glob("/sys/class/input/event*")
            if open(p + "/device/name").read().strip() == "jiggler")
fd, moves = os.open(node, os.O_RDONLY | os.O_NONBLOCK), []
end = time.time() + 5
while time.time() < end:
    try:
        _, _, kind, code, value = struct.unpack("llHHi", os.read(fd, 24))
        if (kind, code) == (2, 0): moves.append(value)
    except BlockingIOError:
        time.sleep(0.01)
print(node, moves)
assert len(moves) >= 6 and abs(sum(moves)) <= 1 and set(moves) == {1, -1}
PY
./jiggler-off | grep kapandi
echo PASS
