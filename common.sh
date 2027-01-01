# shellcheck shell=sh disable=SC2034
# Shared by jiggler-on / jiggler-off / jiggler-status on Linux.
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/jiggler"
PIDFILE="$STATE/pid"
LOG="$STATE/jiggler.log"

if [ "$(id -u)" -eq 0 ]; then echo "sudo ile calistirma, sadece: ${0##*/}"; exit 1; fi
mkdir -p "$STATE"

if [ "$(uname -s)" != Linux ]; then echo "Bu dal yalniz Linux icin. Digerleri: https://github.com/ServerCetin/jiggler/branches"; exit 1; fi

# Run the program with the given arguments.
daemon() { exec python3 "$ROOT/linux/jiggler.py" "$@"; }

# Print the PID if our daemon is running (a reused PID does not count).
running_pid() {
  [ -f "$PIDFILE" ] || return 1
  pid=$(cat "$PIDFILE")
  case "$(ps -p "$pid" -o args= 2>/dev/null)" in
    *jiggler.py*) echo "$pid" ;;
    *) return 1 ;;
  esac
}
