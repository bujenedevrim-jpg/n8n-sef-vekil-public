#!/bin/sh
set -e

export N8N_PORT="${PORT:-5678}"
export N8N_LISTEN_ADDRESS="0.0.0.0"
export N8N_PROTOCOL="${N8N_PROTOCOL:-https}"
export NODE_OPTIONS="${NODE_OPTIONS:---max-old-space-size=320}"

if [ -n "$RENDER_EXTERNAL_HOSTNAME" ]; then
  export N8N_HOST="${N8N_HOST:-$RENDER_EXTERNAL_HOSTNAME}"
  export WEBHOOK_URL="${WEBHOOK_URL:-https://${RENDER_EXTERNAL_HOSTNAME}/}"
fi

DB_CHECK="$(NODE_PATH=/usr/local/lib/node_modules/n8n/node_modules:/usr/local/lib/node_modules node /app/db-init.js 2>&1 || echo READY)"
echo "[start.sh] DB check: $DB_CHECK"

if echo "$DB_CHECK" | grep -qE "RESET_AND_IMPORT|NEED_IMPORT"; then
  if [ -f /app/workflow.json ]; then
    echo "[start.sh] Importing /app/workflow.json..."
    n8n import:workflow --input=/app/workflow.json || echo "[start.sh] Import skipped."
  fi
fi

exec /docker-entrypoint.sh
