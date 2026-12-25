import pg from 'pg'
import { readFile } from 'node:fs/promises'

export const pool = new pg.Pool({
  connectionString: process.env.DATABASE_URL
})

export const query = (sql, params = []) => pool.query(sql, params)

export async function initDb() {
  const files = [
    '../database/init.sql',
    '../database/R2/migration.sql',
    '../database/R3/migration.sql'
  ]

  const client = await pool.connect()

  try {
    await client.query('BEGIN')
    await client.query('SELECT pg_advisory_xact_lock(674203)')
    for (const file of files) {
      const sql = await readFile(new URL(file, import.meta.url), 'utf8')
      await client.query(sql)
    }
    await client.query('COMMIT')
  } catch (error) {
    await client.query('ROLLBACK')
    throw error
  } finally {
    client.release()
  }
}

export async function transaction(userId, action) {
  const client = await pool.connect()

  try {
    await client.query('BEGIN')
    await client.query(
      "SELECT set_config('app.user_id', $1, true)",
      [String(userId)]
    )
    const result = await action(client)
    await client.query('COMMIT')
    return result
  } catch (error) {
    await client.query('ROLLBACK')
    throw error
  } finally {
    client.release()
  }
}
