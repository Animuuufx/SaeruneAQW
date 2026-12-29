# Saerune database-backed staff ranks

## Install

1. Stop SmartFoxServer.
2. In phpMyAdmin, select the existing `saerune` game database.
3. Import `staff-system.sql`.
4. Pull the latest `main` branch and start SmartFoxServer.

The SQL is additive. It creates the rank and permission tables, adds `users.StaffRankID`, and adds optional `AccessPermission` fields to `shops` and `items`. It does not delete player data or change `users.Access`.

Existing accounts are assigned once from their old Access value:
- `Access >= 100` -> Owner
- `Access >= 60` -> Administrator
- `Access >= 40` -> Moderator
- All other accounts, including banned accounts -> Player

`Access = 0` remains the existing disabled/banned-account flag. Do not use it to assign ranks. New accounts default to Player through the `StaffRankID` column default.

## Default ranks

| Rank | Prefix | Permissions |
|---|---|---|
| Player | *(empty)* | No staff permissions. Normal chat remains `Username: message`. |
| Player Support | Player Support | `content.preview` only. Visible support identity, no moderation/admin commands. |
| Moderator | Moderator | Mute, unmute, kick, pull, broadcast, and selected moderator tools. |
| Administrator | Administrator | Moderator capabilities plus server controls, player grants, mail, rates, and administration tools. |
| Owner | Owner | `*` wildcard: all permissions. |

The `Prefix` column stores the text without square brackets. The client adds brackets when rendering it. Leave the Player prefix empty.

Each rank also stores `LabelColor` and `ChatColor` as six-digit RGB hex values. The client uses those values for the character nameplate and chat. Player uses a blank prefix and the normal zone chat color, so it renders as `Username: message`.

## Create a custom rank

Example: a limited-time Event Tester role that can preview selected event items but has no staff commands.

```sql
INSERT INTO staff_ranks
  (Name, Description, Prefix, LabelColor, ChatColor, IsStaff, IsDefault, Priority, Enabled)
VALUES
  ('Event Tester', 'Preview access for event testing.', 'Event Tester',
   '66CC99', '66CC99', 1, 0, 20, 1);

SET @event_tester_rank = LAST_INSERT_ID();

INSERT INTO staff_rank_permissions (RankID, PermissionKey, Allowed)
VALUES (@event_tester_rank, 'content.preview', 1);
```

Color values are six-digit hexadecimal RGB values; the leading `#` is optional. `Priority` is used for staff-protection comparisons. `Enabled = 0` disables a rank; users assigned to a disabled or missing rank fall back to the configured default rank (Player by default). Keep the configured default rank enabled.

Assign the rank to an account:

```sql
UPDATE users
SET StaffRankID = (SELECT id FROM staff_ranks WHERE Name = 'Event Tester' LIMIT 1)
WHERE Name = 'PlayerName';
```

After changing ranks, permissions, or player assignments in phpMyAdmin, an Administrator or Owner can run `/clear staff`. This reloads the rank/permission definitions and reapplies them to all online players, so they do not need to relog.

## Permission system

Each permission is a row in `staff_rank_permissions`. A rank receives only the keys explicitly assigned to it. The Owner wildcard `*` grants every permission. Category wildcards also work: `staff.moderation.*` grants all permission keys below that category.

Common keys used by the emulator:

| Permission key | What it allows |
|---|---|
| `staff.moderation.mute` | Mute other players |
| `staff.moderation.unmute` | Unmute players |
| `staff.moderation.kick` | Kick players |
| `staff.moderation.ban` | Ban/unban players |
| `staff.moderation.pull` | Pull a player to the current room |
| `staff.moderation.clear_cache` | Refresh emulator data caches |
| `staff.moderation.override_rank_protection` | Override equal/higher-rank moderation protection |
| `staff.chat.broadcast` | Use the staff broadcast command |
| `staff.chat.emote_all` | Send an emote to everyone in the room |
| `staff.players.goto_bypass` | Bypass another player's goto preference |
| `staff.players.ignore_preferences` | Bypass player invitation preferences |
| `staff.players.change_gender` | Use the staff gender-change command |
| `staff.players.grant_item` | Grant items through staff commands |
| `staff.players.grant_gold` | Grant gold |
| `staff.players.grant_coins` | Grant AC |
| `staff.players.grant_xp` | Grant XP |
| `staff.players.grant_cp` | Grant class points |
| `staff.players.grant_reputation` | Grant faction reputation |
| `staff.players.set_level` | Change a player's level |
| `staff.mail.send` | Send individual mailbox letters |
| `staff.mail.broadcast` | Send mailbox letters to all accounts |
| `staff.server.rates` | Change server rates |
| `staff.server.reload` | Reload the extension |
| `staff.server.restart` | Restart the server |
| `staff.server.shutdown` | Shut down the server |
| `server.maintenance.bypass` | Enter while staff-only maintenance mode is enabled |
| `staff.shop.open` | Use the manual /shop chat command |
| `staff.map.move_cell` | Use the /cell chat command |
| `staff.map.reload` | Use the /reload chat command |
| `staff.debug.captest` | Use the /captest chat command |
| `staff.debug.room_frame` | View room-frame debug output |
| `staff.debug.quest_ids` | View quest debug information |
| `staff.debug.shop_id` | View a missing shop ID for debugging |
| `staff.duel.same_ip_bypass` | Bypass the same-network duel restriction |
| `staff.trade.with_staff` | Trade with protected staff ranks |
| `staff.trade.protected` | Protect this rank from regular-player trade requests |
| `staff.auction.buy_from_staff` | Buy auctions listed by protected staff ranks |
| `staff.auction.buy_from_players` | Allow staff to buy regular-player auctions |
| `staff.auction.protected_seller` | Protect this rank as an auction seller |
| `content.staff` | Access legacy Staff=1 shops/items and staff-only maps |
| `content.preview` | Access content specifically marked for preview testers |

A rank can have a custom prefix and colors without any permissions. `IsStaff` only controls the visible official-staff identity; it does not grant commands or restricted content access.

## Give Player Support preview access

Player Support has `content.preview`, but shops and items only use it when their own `AccessPermission` field is set.

```sql
-- Give the support role access to one shop.
UPDATE shops
SET AccessPermission = 'content.preview'
WHERE id = 123;

-- Give it access to selected new items.
UPDATE items
SET AccessPermission = 'content.preview'
WHERE id IN (1001, 1002, 1003);
```

If `AccessPermission` is empty, normal shops/items remain public. A legacy row with `Staff = 1` and no `AccessPermission` requires `content.staff`. Set `AccessPermission = 'content.preview'` to let Player Support access that specific shop or item without giving them general staff content access.

## Notes

- Permission checks are enforced by the Java emulator. Client-side permissions only hide/show staff-only command options; they are not the security boundary.
- The client receives only the current player's permission list for interface visibility. Other players receive rank display fields, not their permissions.
- After changing a rank, permissions, or a player's `StaffRankID`, run `/clear staff` as an Administrator or Owner. This refreshes online permission sets and rank display data without restarting the emulator or requiring players to relog.
