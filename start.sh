#!/bin/sh
set -e

export N8N_PORT="${PORT:-5678}"
export N8N_LISTEN_ADDRESS="0.0.0.0"
export N8N_PROTOCOL="${N8N_PROTOCOL:-https}"
export NODE_OPTIONS="${NODE_OPTIONS:---max-old-space-size=300}"

if [ -n "$RENDER_EXTERNAL_HOSTNAME" ]; then
  export N8N_HOST="${N8N_HOST:-$RENDER_EXTERNAL_HOSTNAME}"
  export N8N_WEBHOOK_URL="${N8N_WEBHOOK_URL:-https://${RENDER_EXTERNAL_HOSTNAME}/}"
  export WEBHOOK_URL="${WEBHOOK_URL:-https://${RENDER_EXTERNAL_HOSTNAME}/}"
fi

if [ -f /app/workflow.json ]; then
  echo "[start.sh] Checking existing workflows..."
  EXISTING="$(n8n list:workflow 2>/dev/null || true)"
  if echo "$EXISTING" | grep -q "Telegram Şef + Vekil A/B"; then
    echo "[start.sh] Workflow already imported; skipping."
  else
    echo "[start.sh] Importing /app/workflow.json..."
    if n8n import:workflow --input=/app/workflow.json; then
      echo "[start.sh] Workflow import succeeded."
    else
      echo "[start.sh] Workflow import failed or skipped; continuing startup."
    fi
  fi
fi

exec /docker-entrypoint.sh
