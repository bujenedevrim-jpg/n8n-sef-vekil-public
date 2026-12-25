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

# Fast DB check: reset empty v2.x schema if needed, and check if workflow is already imported
NEED_IMPORT="1"
DB_CHECK=$(NODE_PATH=/usr/local/lib/node_modules/n8n/node_modules:/usr/local/lib/node_modules node -e '
  const { Client } = require("pg");
  (async () => {
    const c = new Client({
      host: process.env.DB_POSTGRESDB_HOST,
      port: Number(process.env.DB_POSTGRESDB_PORT || 5432),
      database: process.env.DB_POSTGRESDB_DATABASE,
      user: process.env.DB_POSTGRESDB_USER,
      password: process.env.DB_POSTGRESDB_PASSWORD,
      ssl: process.env.DB_POSTGRESDB_SSL_ENABLED === "true" ? { rejectUnauthorized: false } : false,
    });
    await c.connect();
    const migTable = await c.query("SELECT to_regclass('public.migrations') AS t");
    if (migTable.rows[0].t) {
      const fut = await c.query("SELECT count(*)::int AS cnt FROM migrations WHERE timestamp > 1742000000000");
      const usr = await c.query("SELECT count(*)::int AS cnt FROM \"user\" WHERE \"email\" IS NOT NULL");
      if (fut.rows[0].cnt > 0 && usr.rows[0].cnt === 0) {
        await c.query("DROP SCHEMA public CASCADE; CREATE SCHEMA public;");
        console.log("RESET_AND_IMPORT");
        await c.end();
        return;
      }
    }
    const wfTable = await c.query("SELECT to_regclass('public.workflow_entity') AS t");
    if (wfTable.rows[0].t) {
      const wf = await c.query("SELECT count(*)::int AS cnt FROM workflow_entity WHERE id = $1 OR name LIKE $2", ["SefVekil6NodeWf01", "Telegram Şef + Vekil A/B%"]);
      if (wf.rows[0].cnt > 0) {
        console.log("ALREADY_IMPORTED");
        await c.end();
        return;
      }
    }
    console.log("NEED_IMPORT");
    await c.end();
  })().catch(e => { console.error(e.message); console.log("FALLBACK"); });
' 2>&1 || echo FALLBACK)
echo "[start.sh] DB check result: $DB_CHECK"

if echo "$DB_CHECK" | grep -q "ALREADY_IMPORTED"; then
  NEED_IMPORT="0"
  echo "[start.sh] Workflow already in DB; fast startup."
fi

if [ "$NEED_IMPORT" = "1" ] && [ -f /app/workflow.json ]; then
  echo "[start.sh] Importing /app/workflow.json..."
  if n8n import:workflow --input=/app/workflow.json; then
    echo "[start.sh] Workflow import succeeded."
  else
    echo "[start.sh] Workflow import failed or skipped; continuing startup."
  fi
fi

exec /docker-entrypoint.sh
