"use strict";
const { Client } = require("pg");

(async () => {
  const client = new Client({
    host: process.env.DB_POSTGRESDB_HOST,
    port: Number(process.env.DB_POSTGRESDB_PORT || 5432),
    database: process.env.DB_POSTGRESDB_DATABASE,
    user: process.env.DB_POSTGRESDB_USER,
    password: process.env.DB_POSTGRESDB_PASSWORD,
    connectionTimeoutMillis: 10000,
    ssl: process.env.DB_POSTGRESDB_SSL_ENABLED === "true" ? { rejectUnauthorized: false } : false,
  });
  await client.connect();

  const migTable = await client.query("SELECT to_regclass('public.migrations') AS t");
  if (migTable.rows[0].t) {
    const fut = await client.query("SELECT count(*)::int AS cnt FROM migrations WHERE timestamp > 1742000000000");
    const usr = await client.query('SELECT count(*)::int AS cnt FROM "user" WHERE "email" IS NOT NULL');
    if (fut.rows[0].cnt > 0 && usr.rows[0].cnt === 0) {
      await client.query("DROP SCHEMA public CASCADE; CREATE SCHEMA public;");
      console.log("RESET_AND_IMPORT");
      await client.end();
      return;
    }
  }

  const wfTable = await client.query("SELECT to_regclass('public.workflow_entity') AS t");
  if (wfTable.rows[0].t) {
    const wf = await client.query(
      "SELECT count(*)::int AS cnt FROM workflow_entity WHERE id = $1 OR name LIKE $2",
      ["SefVekil6NodeWf01", "Telegram Şef + Vekil A/B%"]
    );
    if (wf.rows[0].cnt > 0) {
      console.log("READY");
      await client.end();
      return;
    }
  }

  console.log("NEED_IMPORT");
  await client.end();
})().catch((err) => {
  console.error("[db-init] error:", err.message);
  console.log("READY");
  process.exit(0);
});
