# shellcheck shell=sh disable=SC2034
# Shared by jiggler-on / jiggler-off / jiggler-status on macOS and Linux.
STATE="${XDG_STATE_HOME:-$HOME/.local/state}/jiggler"
PIDFILE="$STATE/pid"
LOG="$STATE/jiggler.log"

if [ "$(id -u)" -eq 0 ]; then echo "sudo ile calistirma, sadece: ${0##*/}"; exit 1; fi
mkdir -p "$STATE"

case "$(uname -s)" in
  Darwin) OS=mac ;;
  Linux)  OS=linux ;;
  *) echo "Desteklenmeyen sistem: $(uname -s). Windows'ta .cmd dosyalarini kullan."; exit 1 ;;
esac

# Run the platform program with the given arguments.
daemon() {
  if [ "$OS" = mac ]; then exec "$STATE/jiggler-daemon" "$@"
  else exec python3 "$ROOT/linux/jiggler.py" "$@"; fi
}

# Print the PID if our daemon is running (a reused PID does not count).
running_pid() {
  [ -f "$PIDFILE" ] || return 1
  pid=$(cat "$PIDFILE")
  case "$(ps -p "$pid" -o args= 2>/dev/null)" in
    *jiggler-daemon*|*jiggler.py*) echo "$pid" ;;
    *) return 1 ;;
  esac
}
