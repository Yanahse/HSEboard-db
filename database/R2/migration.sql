CREATE TABLE IF NOT EXISTS object_history (
    id SERIAL PRIMARY KEY,
    object_id INTEGER NOT NULL REFERENCES objects(id) ON DELETE CASCADE,
    changed_by INTEGER REFERENCES users(id) ON DELETE SET NULL,
    old_type TEXT NOT NULL,
    old_text TEXT NOT NULL,
    old_color TEXT NOT NULL,
    old_x INTEGER NOT NULL,
    old_y INTEGER NOT NULL,
    old_width INTEGER NOT NULL,
    old_height INTEGER NOT NULL,
    changed_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS history_object_idx ON object_history(object_id);

CREATE OR REPLACE FUNCTION save_object_history()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO object_history (
        object_id, changed_by, old_type, old_text, old_color,
        old_x, old_y, old_width, old_height
    )
    VALUES (
        OLD.id,
        NULLIF(current_setting('app.user_id', true), '')::INTEGER,
        OLD.type, OLD.text, OLD.color,
        OLD.x, OLD.y, OLD.width, OLD.height
    );
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS object_update_history ON objects;
CREATE TRIGGER object_update_history
AFTER UPDATE ON objects
FOR EACH ROW
WHEN (OLD.* IS DISTINCT FROM NEW.*)
EXECUTE FUNCTION save_object_history();
