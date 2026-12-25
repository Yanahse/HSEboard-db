-- Только для пустой локальной демонстрационной базы. Не запускать на публичном сайте.
-- Значения password_hash в этом наборе условные и не предназначены для авторизации.
INSERT INTO users (email, password_hash) VALUES
('yana@example.com', '67'),
('dasha@example.com', '6767'),
('natasha@example.com', '676767');

INSERT INTO boards (name, user_id) VALUES ('Командный проект', 1);
INSERT INTO board_members (board_id, user_id) VALUES (1, 2), (1, 3);

INSERT INTO objects (board_id, type, text, color, x, y, width, height) VALUES
(1, 'note', 'Идея проекта', '#f9df84', 100, 100, 140, 100),
(1, 'text', 'План работы', '#25344b', 300, 100, 140, 50),
(1, 'rect', '', '#b9d1ff', 500, 100, 140, 100);
