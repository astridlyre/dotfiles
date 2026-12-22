#!/bin/sh
# Open a terminal window through the foot server. Takes the same arguments as foot.
# -N: don't wait for the window to close.  -E: use the caller's environment.
footclient -N -E "$@" 2>/dev/null && exit

# No server (crashed or not started yet): start one for next time, use plain foot now
setsid -f foot --server >/dev/null 2>&1
exec foot "$@"
