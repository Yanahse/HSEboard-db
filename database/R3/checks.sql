-- Не выполнять весь файл одним запуском.
-- Каждый указанный шаг выполнять отдельно в соответствующем Query Tool.
-- Оба окна должны быть подключены к одной БД.
-- Исходное состояние: R1 + R2, объект 2 имеет version = 1.

-- Миграция: проверить старые объекты и историю.
SELECT * FROM objects ORDER BY id;
SELECT * FROM object_history ORDER BY id;

-- Без защиты (операция как в R1; version сознательно не используется).
-- 1. В обоих окнах:
BEGIN;
SELECT id, text, version FROM objects WHERE id = 2;

-- 2. Окно Яны:
UPDATE objects SET text = 'Изменение Яны' WHERE id = 2 RETURNING *;

-- 3. Окно Даши (ждёт):
UPDATE objects SET text = 'Изменение Даши' WHERE id = 2 RETURNING *;

-- 4. Окно Яны:
COMMIT;

-- 5. Окно Даши после завершения UPDATE:
COMMIT;
SELECT id, text, version FROM objects WHERE id = 2;
-- Изменение Даши, version = 1; изменение Яны перезаписано.

-- С оптимистичной блокировкой.
-- 6. В обоих окнах:
BEGIN;
SELECT id, text, version FROM objects WHERE id = 2;

-- 7. Окно Яны:
SET LOCAL app.user_id = '1';
UPDATE objects SET text = 'Изменение Яны', version = version + 1
WHERE id = 2 AND version = 1 RETURNING *;

-- 8. Окно Даши (ждёт):
SET LOCAL app.user_id = '2';
UPDATE objects SET text = 'Изменение Даши', version = version + 1
WHERE id = 2 AND version = 1 RETURNING *;

-- 9. Окно Яны:
COMMIT;

-- 10. Окно Даши после завершения UPDATE (0 строк):
COMMIT;
SELECT id, text, version FROM objects WHERE id = 2;
-- Изменение Яны, version = 2.

-- 11. Повтор с актуальной версией:
BEGIN;
SET LOCAL app.user_id = '2';
UPDATE objects SET text = 'Новое изменение Даши', version = version + 1
WHERE id = 2 AND version = 2 RETURNING *;
COMMIT;

SELECT id, text, version FROM objects WHERE id = 2; -- version = 3
SELECT id, object_id, changed_by, old_text, changed_at
FROM object_history WHERE object_id = 2 ORDER BY id;
-- 4 записи при выполнении сценария на исходном наборе без повторов.
