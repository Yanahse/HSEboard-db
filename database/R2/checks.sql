-- Исходные данные R1; история пуста. Выполнять блоки по порядку.
SELECT * FROM objects ORDER BY id; -- данные R1 сохранены
SELECT * FROM object_history; -- 0 строк до изменений

BEGIN;
SET LOCAL app.user_id = '1';
UPDATE objects SET text = 'Новая идея проекта' WHERE id = 1;
COMMIT;

SELECT * FROM objects WHERE id = 1;
SELECT * FROM object_history ORDER BY id; -- 1 запись, changed_by = 1

BEGIN;
SET LOCAL app.user_id = '2';
UPDATE objects o
SET type = h.old_type, text = h.old_text, color = h.old_color,
    x = h.old_x, y = h.old_y, width = h.old_width, height = h.old_height
FROM object_history h
WHERE o.id = h.object_id AND h.id = 1;
COMMIT;

SELECT * FROM objects WHERE id = 1; -- Идея проекта
SELECT * FROM object_history ORDER BY id; -- 2 записи

BEGIN;
SET LOCAL app.user_id = '3';
UPDATE objects SET text = 'Изменение Наташи' WHERE id = 1;
ROLLBACK;

SELECT * FROM objects WHERE id = 1; -- Идея проекта
SELECT * FROM object_history ORDER BY id; -- по-прежнему 2 записи
