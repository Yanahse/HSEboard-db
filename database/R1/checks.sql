-- Выполнять каждый запрос отдельно на демонстрационной базе.
SELECT * FROM objects ORDER BY id; -- 3 объекта

SELECT b.name, u.email FROM board_members m
JOIN boards b ON m.board_id = b.id
JOIN users u ON m.user_id = u.id; -- 2 участника

INSERT INTO board_members (board_id, user_id) VALUES (1, 2); -- 23505
UPDATE objects SET x = -100 WHERE id = 1; -- 23514
UPDATE objects SET board_id = 999 WHERE id = 1; -- 23503

SELECT * FROM objects ORDER BY id; -- прежние данные
