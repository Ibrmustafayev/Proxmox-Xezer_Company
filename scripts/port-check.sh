#!/bin/bash
# Checks from inside a guest whether a TCP port can be reached.
# It needs only bash, so nothing has to be installed on the server.
#
# Usage:   ./port-check.sh host:port [host:port ...]
# Example: ./port-check.sh deb.debian.org:80 192.168.132.10:8006
#
# Always include one target that should be OPEN. If everything says BLOCKED,
# the test itself may be broken.

if [ $# -eq 0 ]; then
    echo "Usage: $0 host:port [host:port ...]" >&2
    exit 1
fi

for target in "$@"; do
    host=${target%:*}
    port=${target##*:}
    if timeout 10 bash -c '</dev/tcp/"$1"/"$2"' _ "$host" "$port" 2>/dev/null; then
        echo "$target OPEN"
    else
        echo "$target BLOCKED"
    fi
done
