import express from 'express'
import { query, transaction } from './db.js'
import { validObject, validId, fields } from './helpers.js'

export const objects = express.Router()

objects.get('/', async (req, res) => {
  const result = await query(
    'SELECT * FROM objects WHERE board_id = $1 ORDER BY id',
    [req.board.id]
  )
  res.json(result.rows)
})

objects.post('/', async (req, res) => {
  const data = req.body

  if (!validObject(data)) {
    return res.status(400).json({
      error: 'Некорректные данные объекта'
    })
  }

  const result = await query(
    `INSERT INTO objects
     (board_id, type, text, color, x, y, width, height)
     VALUES ($1,$2,$3,$4,$5,$6,$7,$8)
     RETURNING *`,
    [req.board.id, ...fields.map(k => data[k])]
  )

  res.status(201).json(result.rows[0])
})

objects.patch('/:objectId', async (req, res) => {
  const { version, ...data } = req.body || {}

  if (!validId(req.params.objectId) ||
      !validId(version) ||
      !validObject(data, true)) {
    return res.status(400).json({
      error: 'Некорректные данные объекта'
    })
  }

  const keys = fields.filter(k => Object.hasOwn(data, k))
  const values = keys.map(k => data[k])

  const set = keys
    .map((k, i) => `${k} = $${i + 1}`)
    .join(', ')

  const result = await transaction(req.user.id, client =>
    client.query(
      `UPDATE objects
       SET ${set}, version = version + 1
       WHERE id = $${keys.length + 1}
       AND board_id = $${keys.length + 2}
       AND version = $${keys.length + 3}
       RETURNING *`,
      [...values, req.params.objectId, req.board.id, version]
    )
  )

  if (!result.rows.length) {
    return res.status(409).json({
      error: 'Объект уже изменён или удалён. Данные необходимо обновить.'
    })
  }

  res.json(result.rows[0])
})

objects.get('/:objectId/history', async (req, res) => {
  if (!validId(req.params.objectId)) {
    return res.status(400).json({
      error: 'Некорректный ID'
    })
  }

  const result = await query(
    `SELECT h.*, u.email
     FROM object_history h
     JOIN objects o ON o.id = h.object_id
     LEFT JOIN users u ON u.id = h.changed_by
     WHERE o.id = $1 AND o.board_id = $2
     ORDER BY h.id DESC`,
    [req.params.objectId, req.board.id]
  )

  res.json(result.rows)
})

objects.post('/:objectId/restore/:historyId', async (req, res) => {
  const version = req.body?.version

  if (!validId(req.params.objectId) ||
      !validId(req.params.historyId) ||
      !validId(version)) {
    return res.status(400).json({
      error: 'Некорректные данные'
    })
  }

  const result = await transaction(req.user.id, client =>
    client.query(
      `UPDATE objects o
       SET type = h.old_type,
           text = h.old_text,
           color = h.old_color,
           x = h.old_x,
           y = h.old_y,
           width = h.old_width,
           height = h.old_height,
           version = o.version + 1
       FROM object_history h
       WHERE o.id = $1
       AND o.board_id = $2
       AND h.id = $3
       AND h.object_id = o.id
       AND o.version = $4
       RETURNING o.*`,
      [
        req.params.objectId,
        req.board.id,
        req.params.historyId,
        version
      ]
    )
  )

  if (!result.rows.length) {
    return res.status(409).json({
      error: 'Не удалось восстановить объект. Обновите данные.'
    })
  }

  res.json(result.rows[0])
})

objects.delete('/:objectId', async (req, res) => {
  if (!validId(req.params.objectId)) {
    return res.status(400).json({
      error: 'Некорректный ID'
    })
  }

  const result = await query(
    `DELETE FROM objects
     WHERE id = $1 AND board_id = $2
     RETURNING id`,
    [req.params.objectId, req.board.id]
  )

  if (!result.rows.length) {
    return res.status(404).json({
      error: 'Объект не найден'
    })
  }

  res.json({ ok: true })
})