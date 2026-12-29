-- Saerune database-backed staff ranks and permissions
-- Safe/additive setup: does not delete or rewrite player data.
-- Select the existing game database (normally `saerune`) before importing.

CREATE TABLE IF NOT EXISTS `staff_ranks` (
  `id` smallint(5) unsigned NOT NULL AUTO_INCREMENT,
  `Name` varchar(64) NOT NULL,
  `Description` varchar(255) NOT NULL DEFAULT '',
  `Prefix` varchar(48) NOT NULL DEFAULT '',
  `LabelColor` char(6) NOT NULL DEFAULT 'FFFFFF',
  `ChatColor` char(6) NOT NULL DEFAULT '9CCAFD',
  `IsStaff` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `IsDefault` tinyint(1) unsigned NOT NULL DEFAULT 0,
  `Priority` smallint(5) NOT NULL DEFAULT 0,
  `Enabled` tinyint(1) unsigned NOT NULL DEFAULT 1,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_staff_ranks_name` (`Name`),
  KEY `idx_staff_ranks_enabled` (`Enabled`, `Priority`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `staff_rank_permissions` (
  `RankID` smallint(5) unsigned NOT NULL,
  `PermissionKey` varchar(120) NOT NULL,
  `Allowed` tinyint(1) unsigned NOT NULL DEFAULT 1,
  PRIMARY KEY (`RankID`, `PermissionKey`),
  KEY `idx_staff_permissions_key` (`PermissionKey`),
  CONSTRAINT `fk_staff_permissions_rank`
    FOREIGN KEY (`RankID`) REFERENCES `staff_ranks` (`id`)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Add StaffRankID to existing users table without replacing the legacy Access
-- field. Access=0 continues to mean a banned/disabled account; it is no longer
-- used as the staff-rank authority.
SET @saerune_sql = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'users' AND COLUMN_NAME = 'StaffRankID') = 0,
  'ALTER TABLE users ADD COLUMN StaffRankID SMALLINT(5) UNSIGNED NULL DEFAULT NULL AFTER Access, ADD KEY idx_users_staff_rank (StaffRankID)',
  'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

-- Optional per-shop and per-item permission overrides. When empty, legacy
-- Staff=1 rows require content.staff; normal rows remain public.
SET @saerune_sql = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'shops' AND COLUMN_NAME = 'AccessPermission') = 0,
  'ALTER TABLE shops ADD COLUMN AccessPermission VARCHAR(120) NULL DEFAULT NULL',
  'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

SET @saerune_sql = IF(
  (SELECT COUNT(*) FROM information_schema.COLUMNS
   WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'items' AND COLUMN_NAME = 'AccessPermission') = 0,
  'ALTER TABLE items ADD COLUMN AccessPermission VARCHAR(120) NULL DEFAULT NULL',
  'SELECT 1'
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

-- Seed the standard ranks once. Re-importing this file does not overwrite
-- existing rank names, colors, prefixes, priorities, or enabled state.
INSERT IGNORE INTO `staff_ranks`
  (`Name`, `Description`, `Prefix`, `LabelColor`, `ChatColor`, `IsStaff`, `IsDefault`, `Priority`, `Enabled`)
VALUES
  ('Player', 'Default player rank.', '', 'FFFFFF', '9CCAFD', 0, 1, 0, 1),
  ('Player Support', 'Preview access for testing new content and helping players. No moderation permissions.', 'Player Support', '55C7C2', '55C7C2', 1, 0, 10, 1),
  ('Moderator', 'Community moderation permissions.', 'Moderator', '50B7E8', '50B7E8', 1, 0, 40, 1),
  ('Administrator', 'Game administration permissions.', 'Administrator', 'F0B34B', 'F0B34B', 1, 0, 60, 1),
  ('Owner', 'Full server permissions.', 'Owner', 'C58BFF', 'C58BFF', 1, 0, 100, 1);

-- Map existing legacy access ranks once, without changing Access or bans.
UPDATE `users` u
JOIN `staff_ranks` r
  ON r.`Name` = CASE
    WHEN u.`Access` >= 100 THEN 'Owner'
    WHEN u.`Access` >= 60 THEN 'Administrator'
    WHEN u.`Access` >= 40 THEN 'Moderator'
    ELSE 'Player'
  END
SET u.`StaffRankID` = r.`id`
WHERE u.`StaffRankID` IS NULL;

-- New accounts default to the Player rank. The seed order puts Player first
-- on an empty installation, and this uses that seeded rank ID explicitly.
SET @saerune_player_rank = (SELECT `id` FROM `staff_ranks` WHERE `Name` = 'Player' LIMIT 1);
SET @saerune_sql = CONCAT(
  'ALTER TABLE users MODIFY StaffRankID SMALLINT(5) UNSIGNED NOT NULL DEFAULT ',
  @saerune_player_rank
);
PREPARE saerune_stmt FROM @saerune_sql;
EXECUTE saerune_stmt;
DEALLOCATE PREPARE saerune_stmt;

-- Every owner permission is granted by the wildcard. Wildcards also support
-- category grants such as staff.moderation.*.
INSERT IGNORE INTO `staff_rank_permissions` (`RankID`, `PermissionKey`, `Allowed`)
SELECT r.`id`, '*', 1 FROM `staff_ranks` r WHERE r.`Name` = 'Owner';

-- Moderators can moderate players and use the moderator broadcast/tools,
-- but cannot manage the server, staff ranks, or grant items/currency.
INSERT IGNORE INTO `staff_rank_permissions` (`RankID`, `PermissionKey`, `Allowed`)
SELECT r.`id`, p.`PermissionKey`, 1
FROM `staff_ranks` r
JOIN (
  SELECT 'staff.moderation.mute' AS PermissionKey
  UNION ALL SELECT 'staff.moderation.unmute'
  UNION ALL SELECT 'staff.moderation.kick'
  UNION ALL SELECT 'staff.moderation.pull'
  UNION ALL SELECT 'staff.chat.broadcast'
  UNION ALL SELECT 'staff.players.goto_bypass'
  UNION ALL SELECT 'server.maintenance.bypass'
  UNION ALL SELECT 'staff.command.srates'
  UNION ALL SELECT 'staff.command.count'
  UNION ALL SELECT 'staff.command.help'
  UNION ALL SELECT 'staff.map.move_cell'
  UNION ALL SELECT 'staff.map.reload'
  UNION ALL SELECT 'staff.shop.open'
  UNION ALL SELECT 'staff.players.ignore_preferences'
  UNION ALL SELECT 'staff.duel.same_ip_bypass'
  UNION ALL SELECT 'staff.chat.emote_all'
  UNION ALL SELECT 'staff.players.change_gender'
  UNION ALL SELECT 'staff.debug.captest'
  UNION ALL SELECT 'staff.debug.room_frame'
  UNION ALL SELECT 'staff.debug.quest_ids'
  UNION ALL SELECT 'staff.debug.shop_id'
  UNION ALL SELECT 'staff.auction.buy_from_staff'
  UNION ALL SELECT 'staff.trade.with_staff'
  UNION ALL SELECT 'content.staff'
  UNION ALL SELECT 'staff.trade.protected'
  UNION ALL SELECT 'staff.auction.protected_seller'
) p
WHERE r.`Name` = 'Moderator';

-- Administrators receive the moderator set plus server, account, rewards,
-- and mail-management permissions. Owner-only rank/permission management
-- remains covered by the Owner wildcard only.
INSERT IGNORE INTO `staff_rank_permissions` (`RankID`, `PermissionKey`, `Allowed`)
SELECT r.`id`, p.`PermissionKey`, 1
FROM `staff_ranks` r
JOIN (
  SELECT 'staff.moderation.mute' AS PermissionKey
  UNION ALL SELECT 'staff.moderation.unmute'
  UNION ALL SELECT 'staff.moderation.kick'
  UNION ALL SELECT 'staff.moderation.pull'
  UNION ALL SELECT 'staff.moderation.ban'
  UNION ALL SELECT 'staff.moderation.clear_cache'
  UNION ALL SELECT 'staff.chat.broadcast'
  UNION ALL SELECT 'staff.players.goto_bypass'
  UNION ALL SELECT 'staff.players.grant_item'
  UNION ALL SELECT 'staff.players.grant_gold'
  UNION ALL SELECT 'staff.players.grant_coins'
  UNION ALL SELECT 'staff.players.grant_xp'
  UNION ALL SELECT 'staff.players.grant_cp'
  UNION ALL SELECT 'staff.players.grant_reputation'
  UNION ALL SELECT 'staff.players.set_level'
  UNION ALL SELECT 'staff.mail.send'
  UNION ALL SELECT 'staff.mail.broadcast'
  UNION ALL SELECT 'staff.server.rates'
  UNION ALL SELECT 'staff.server.reload'
  UNION ALL SELECT 'staff.server.restart'
  UNION ALL SELECT 'staff.server.shutdown'
  UNION ALL SELECT 'staff.server.maintenance_bypass'
  UNION ALL SELECT 'staff.command.srates'
  UNION ALL SELECT 'staff.command.count'
  UNION ALL SELECT 'staff.command.help'
  UNION ALL SELECT 'staff.chat.emote_all'
  UNION ALL SELECT 'staff.players.change_gender'
  UNION ALL SELECT 'staff.players.grant_achievement'
  UNION ALL SELECT 'staff.debug.room_frame'
  UNION ALL SELECT 'staff.debug.quest_ids'
  UNION ALL SELECT 'staff.duel.same_ip_bypass'
  UNION ALL SELECT 'staff.trade.with_staff'
  UNION ALL SELECT 'staff.auction.buy_from_staff'
  UNION ALL SELECT 'staff.auction.buy_from_players'
  UNION ALL SELECT 'staff.map.move_cell'
  UNION ALL SELECT 'staff.map.reload'
  UNION ALL SELECT 'staff.debug.captest'
  UNION ALL SELECT 'staff.debug.shop_id'
  UNION ALL SELECT 'staff.shop.open'
  UNION ALL SELECT 'server.maintenance.bypass'
  UNION ALL SELECT 'staff.players.ignore_preferences'
  UNION ALL SELECT 'staff.trade.protected'
  UNION ALL SELECT 'staff.auction.protected_seller'
  UNION ALL SELECT 'content.staff'
) p
WHERE r.`Name` = 'Administrator';

-- Player Support can access only content explicitly marked content.preview.
-- It has no moderator, admin, broadcast, ban, kick, or server permissions.
INSERT IGNORE INTO `staff_rank_permissions` (`RankID`, `PermissionKey`, `Allowed`)
SELECT r.`id`, 'content.preview', 1
FROM `staff_ranks` r
WHERE r.`Name` = 'Player Support';

-- EXAMPLES:
-- Give an account Player Support without changing their account status:
-- UPDATE users SET StaffRankID = (SELECT id FROM staff_ranks WHERE Name='Player Support' LIMIT 1)
-- WHERE Name = 'PlayerName';
--
-- Restrict a shop and its preview items to Player Support:
-- UPDATE shops SET AccessPermission = 'content.preview' WHERE id = 123;
-- UPDATE items SET AccessPermission = 'content.preview' WHERE id IN (1001,1002,1003);
--
-- Create a new rank:
-- INSERT INTO staff_ranks (Name, Description, Prefix, LabelColor, ChatColor, IsStaff, Priority)
-- VALUES ('Event Tester', 'Tests event content.', 'Event Tester', '66CC99', '66CC99', 1, 20);
-- Then grant permissions in staff_rank_permissions using the new rank id.
