-- Saerune character stat point system
-- Adds a persistent pool and six saved allocations to each character.
-- Existing characters receive the points they would have earned since level 1.
-- The one-time backfill only runs when StatPoints is first added.

SET @saerune_had_stat_points = (
    SELECT COUNT(*)
    FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE()
      AND TABLE_NAME = 'users'
      AND COLUMN_NAME = 'StatPoints'
);

SET @saerune_sql = IF(
    @saerune_had_stat_points = 0,
    'ALTER TABLE users ADD COLUMN StatPoints INT UNSIGNED NOT NULL DEFAULT 0 AFTER Exp',
    'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

SET @saerune_sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'StatStrength') = 0,
    'ALTER TABLE users ADD COLUMN StatStrength SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER StatPoints',
    'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

SET @saerune_sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'StatIntellect') = 0,
    'ALTER TABLE users ADD COLUMN StatIntellect SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER StatStrength',
    'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

SET @saerune_sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'StatDexterity') = 0,
    'ALTER TABLE users ADD COLUMN StatDexterity SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER StatIntellect',
    'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

SET @saerune_sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'StatEndurance') = 0,
    'ALTER TABLE users ADD COLUMN StatEndurance SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER StatDexterity',
    'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

SET @saerune_sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'StatWisdom') = 0,
    'ALTER TABLE users ADD COLUMN StatWisdom SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER StatEndurance',
    'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

SET @saerune_sql = IF(
    (SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'StatLuck') = 0,
    'ALTER TABLE users ADD COLUMN StatLuck SMALLINT UNSIGNED NOT NULL DEFAULT 0 AFTER StatWisdom',
    'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

SET @saerune_sql = IF(
    @saerune_had_stat_points = 0,
    'UPDATE users SET StatPoints = (GREATEST(CAST(Level AS SIGNED) - 1, 0) * 3)',
    'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;
