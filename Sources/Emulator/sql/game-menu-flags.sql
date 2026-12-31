-- Saerune GameMenu visibility flags
-- Safe to run more than once. Existing records remain hidden (gameMenu = 0)
-- until you explicitly set gameMenu = 1 in phpMyAdmin.

SET @shops_game_menu_column_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'shops' AND COLUMN_NAME = 'gameMenu'
);
SET @shops_game_menu_sql = IF(
    @shops_game_menu_column_exists = 0,
    'ALTER TABLE `shops` ADD COLUMN `gameMenu` TINYINT(1) NOT NULL DEFAULT 0 AFTER `Field`',
    'SELECT ''shops.gameMenu already exists'' AS migration_status'
);
PREPARE shops_game_menu_stmt FROM @shops_game_menu_sql;
EXECUTE shops_game_menu_stmt;
DEALLOCATE PREPARE shops_game_menu_stmt;

SET @maps_game_menu_column_exists = (
    SELECT COUNT(*) FROM information_schema.COLUMNS
    WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'maps' AND COLUMN_NAME = 'gameMenu'
);
SET @maps_game_menu_sql = IF(
    @maps_game_menu_column_exists = 0,
    'ALTER TABLE `maps` ADD COLUMN `gameMenu` TINYINT(1) NOT NULL DEFAULT 0 AFTER `PvP`',
    'SELECT ''maps.gameMenu already exists'' AS migration_status'
);
PREPARE maps_game_menu_stmt FROM @maps_game_menu_sql;
EXECUTE maps_game_menu_stmt;
DEALLOCATE PREPARE maps_game_menu_stmt;

-- Optional examples: set these to 1 only after reviewing the shop/map IDs.
-- UPDATE shops SET gameMenu = 1 WHERE id IN (1, 2);
-- UPDATE maps SET gameMenu = 1 WHERE id IN (1, 2);
