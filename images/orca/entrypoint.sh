#!/bin/sh
set -eu

# Cursor downloads in the background so an upstream outage cannot stop Orca.
install-cursor-agent || echo "Cursor installation failed; the prior launcher, if present, is still available." >&2 &

if [ -n "${ORCA_RELAY_SOCKET:-}" ]; then
    port=6768
    previous=
    for argument do
        if [ "$previous" = "--port" ]; then
            port=$argument
        fi
        previous=$argument
    done
    case "$port" in
        ''|*[!0-9]*) echo "Invalid Orca relay port: $port" >&2; exit 1 ;;
    esac
    socat "UNIX-LISTEN:$ORCA_RELAY_SOCKET,unlink-early,fork,mode=0600" "TCP4:127.0.0.1:$port" &
fi

exec orca-ide "$@"
