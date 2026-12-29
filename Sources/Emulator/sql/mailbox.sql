-- Saerune mailbox storage
-- Import this once into the existing `saerune` game database.
-- Mail is character-scoped; the SmartFox handlers always check UserID.

CREATE TABLE IF NOT EXISTS `users_mail` (
  `id` int(11) UNSIGNED NOT NULL AUTO_INCREMENT,
  `UserID` int(11) UNSIGNED NOT NULL,
  `Sender` varchar(64) NOT NULL DEFAULT 'Saerune Team',
  `Subject` varchar(160) NOT NULL,
  `Body` mediumtext NOT NULL,
  `SentAt` datetime NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ExpiresAt` datetime DEFAULT NULL,
  `IsRead` tinyint(1) UNSIGNED NOT NULL DEFAULT 0,
  `Attachments` longtext DEFAULT NULL,
  `Claimed` tinyint(1) UNSIGNED NOT NULL DEFAULT 0,
  PRIMARY KEY (`id`),
  KEY `idx_users_mail_user_id` (`UserID`, `id`),
  KEY `idx_users_mail_user_read` (`UserID`, `IsRead`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Optional manual test letter (replace the username with the desired character):
-- INSERT INTO users_mail (UserID, Sender, Subject, Body, Attachments)
-- SELECT id, 'Saerune Team', 'Mailbox test',
--        'Welcome to Saerune! Your mailbox is now connected.',
--        '[]'
-- FROM users WHERE Name = 'Animu' LIMIT 1;

-- Reward attachment JSON examples:
-- Item:  [{"t":"item","iid":123,"q":1,"n":"Item Name"}]
-- Gold:  [{"t":"gold","q":1000,"n":"Gold"}]
-- AC:    [{"t":"ac","q":50,"n":"AC"}]
-- XP:    [{"t":"xp","q":500,"n":"XP"}]
-- CP:    [{"t":"cp","q":250,"n":"Class Points"}]
-- Rep:   [{"t":"rep","fid":2,"q":500,"n":"Reputation"}]
