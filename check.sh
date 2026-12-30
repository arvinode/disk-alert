#!/usr/bin/env bash
set -euo pipefail

TARGET="${1:-/mnt/c}"      # which disk to watch
WARN="${WARN:-75}"
CRIT="${CRIT:-90}"
DIR="$HOME/disk-alert"

disk=$(df --output=pcent "$TARGET" | tail -n 1 | tr -dc '0-9')

if   [ "$disk" -ge "$CRIT" ]; then level="CRITICAL"
elif [ "$disk" -ge "$WARN" ]; then level="WARNING"
else level="OK"
fi

last=$(cat "$DIR/last_level" 2>/dev/null || echo "OK")

if [ "$level" != "$last" ]; then      # alert only when the level changes
  echo "$(date '+%F %T') $level: $TARGET is ${disk}% full" | tee -a "$DIR/alerts.log"
  echo "$level" > "$DIR/last_level"
fi

date '+%F %T' > "$DIR/last_run"       # heartbeat
