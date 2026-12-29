package aqworlds.requests.events.mail;

import aqworlds.db.model.Enhancement;
import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.QueryResult;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * SmartFox mailbox handlers used by the existing Flash MailHub UI.
 *
 * Mail messages are stored per character in users_mail. All request handlers
 * scope reads and writes by the authenticated character id.
 */
public final class MailRequests {

    private static final int PAGE_SIZE = 20;
    private static final int MAX_REWARD_AMOUNT = 100000000;

    private MailRequests() {
    }

    private static int characterId(User user) {
        return ((Integer) user.properties.get(Users.DATABASE_ID)).intValue();
    }

    private static JSONArray parseAttachments(String raw) {
        if (raw == null || raw.trim().length() == 0) {
            return new JSONArray();
        }
        try {
            return JSONArray.fromObject(raw);
        } catch (Exception ignored) {
            return new JSONArray();
        }
    }

    private static void sendClaimError(World world, User user, int mailId, String message) {
        JSONObject response = new JSONObject();
        response.put("cmd", "mailClaim");
        response.put("id", mailId);
        response.put("ok", 0);
        response.put("claimed", 0);
        response.put("busy", 0);
        response.put("msg", message);
        response.put("got", new JSONArray());
        response.put("skip", new JSONArray());
        world.send(response, user);
    }

    private static int positiveAmount(JSONObject attachment, String key) {
        if (attachment == null || !attachment.containsKey(key)) {
            return 0;
        }
        try {
            int value = Integer.parseInt(String.valueOf(attachment.get(key)));
            if (value < 0 || value > MAX_REWARD_AMOUNT) {
                return 0;
            }
            return value;
        } catch (Exception ignored) {
            return 0;
        }
    }

    private static int integerValue(JSONObject object, String key, int fallback) {
        if (object == null || !object.containsKey(key)) {
            return fallback;
        }
        try {
            return Integer.parseInt(String.valueOf(object.get(key)));
        } catch (Exception ignored) {
            return fallback;
        }
    }

    private static JSONObject itemPayload(Item item, int quantity, int characterItemId, World world) {
        Enhancement enhancement = world.enhancements.get(item.getEnhId());
        JSONObject payload = (enhancement == null)
                ? Item.getItemJSON(item)
                : Item.getItemJSON(item, enhancement);

        payload.put("iQty", quantity);
        payload.put("CharItemID", characterItemId);
        payload.put("bBank", 0);
        payload.put("iReqCP", item.getReqClassPoints());
        payload.put("iReqRep", item.getReqReputation());
        payload.put("FactionID", item.getFactionId());
        payload.put("sFaction", world.factions.get(item.getFactionId()));
        return payload;
    }

    public static final class ListMail implements IRequest {
        @Override
        public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
            int before = 0;
            if (params != null && params.length > 0) {
                try {
                    before = Math.max(0, Integer.parseInt(params[0]));
                } catch (NumberFormatException ignored) {
                    before = 0;
                }
            }

            int userId = characterId(user);
            QueryResult rows = world.db.getJdbc().query(
                    "SELECT id, Sender, Subject, UNIX_TIMESTAMP(SentAt) AS SentEpoch, " +
                    "IFNULL(UNIX_TIMESTAMP(ExpiresAt), 0) AS ExpEpoch, IsRead, Attachments, Claimed " +
                    "FROM users_mail WHERE UserID = ? AND (ExpiresAt IS NULL OR ExpiresAt > NOW()) " +
                    "AND (? <= 0 OR id < ?) ORDER BY id DESC LIMIT ?",
                    userId, before, before, PAGE_SIZE + 1
            );

            JSONArray mails = new JSONArray();
            JSONObject itemLookup = new JSONObject();
            int next = 0;
            int count = 0;
            int lastReturnedId = 0;

            while (rows.next()) {
                if (count >= PAGE_SIZE) {
                    next = lastReturnedId;
                    break;
                }

                int id = rows.getInt("id");
                JSONObject mail = new JSONObject();
                mail.put("id", id);
                mail.put("from", rows.getString("Sender"));
                mail.put("subj", rows.getString("Subject"));
                mail.put("sent", rows.getInt("SentEpoch"));
                int expiryEpoch = rows.getInt("ExpEpoch");
                if (expiryEpoch > 0) {
                    mail.put("exp", expiryEpoch);
                }
                mail.put("read", rows.getInt("IsRead"));

                JSONArray attachments = parseAttachments(rows.getString("Attachments"));
                boolean claimed = rows.getInt("Claimed") == 1;

                for (int i = 0; i < attachments.size(); i++) {
                    Object rawAttachment = attachments.get(i);
                    if (!(rawAttachment instanceof JSONObject)) {
                        continue;
                    }

                    JSONObject attachment = (JSONObject) rawAttachment;
                    if (claimed) {
                        attachment.put("ok", 1);
                    }

                    if ("item".equalsIgnoreCase(String.valueOf(attachment.get("t")))) {
                        int itemId = integerValue(attachment, "iid", 0);
                        Item item = world.items.get(itemId);
                        if (item != null) {
                            itemLookup.put(String.valueOf(itemId), Item.getItemJSON(item));
                        }
                    }
                }

                mail.put("att", attachments);
                mails.add(mail);
                lastReturnedId = id;
                count++;
            }
            rows.close();

            JSONObject response = new JSONObject();
            response.put("cmd", "mailList");
            response.put("before", before);
            response.put("next", next);
            response.put("mails", mails);
            response.put("items", itemLookup);
            world.send(response, user);
        }
    }

    public static final class ReadMail implements IRequest {
        @Override
        public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
            if (params == null || params.length < 1) {
                return;
            }

            int mailId;
            try {
                mailId = Integer.parseInt(params[0]);
            } catch (NumberFormatException ignored) {
                return;
            }

            world.db.getJdbc().run(
                    "UPDATE users_mail SET IsRead = 1 WHERE id = ? AND UserID = ?",
                    mailId, characterId(user)
            );
        }
    }

    public static final class GetMailBody implements IRequest {
        @Override
        public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
            int mailId;
            try {
                mailId = Integer.parseInt(params[0]);
            } catch (Exception ignored) {
                mailId = 0;
            }

            JSONObject response = new JSONObject();
            response.put("cmd", "mailBody");
            response.put("id", mailId);

            QueryResult result = world.db.getJdbc().query(
                    "SELECT Body FROM users_mail WHERE id = ? AND UserID = ? " +
                    "AND (ExpiresAt IS NULL OR ExpiresAt > NOW()) LIMIT 1",
                    mailId, characterId(user)
            );

            if (result.next()) {
                response.put("body", result.getString("Body"));
            } else {
                response.put("gone", 1);
            }
            result.close();
            world.send(response, user);
        }
    }

    private static final class ItemGrant {
        final Item item;
        final int itemId;
        final int existingId;
        int quantity;

        ItemGrant(Item item, int itemId, int existingId, int quantity) {
            this.item = item;
            this.itemId = itemId;
            this.existingId = existingId;
            this.quantity = quantity;
        }
    }

    public static final class ClaimMail implements IRequest {
        @Override
        @SuppressWarnings({"unchecked", "rawtypes"})
        public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
            int mailId;
            try {
                mailId = Integer.parseInt(params[0]);
            } catch (Exception ignored) {
                sendClaimError(world, user, 0, "This letter could not be claimed.");
                return;
            }

            int userId = characterId(user);
            Map<Integer, ItemGrant> grants = new LinkedHashMap<Integer, ItemGrant>();
            Map<Integer, Integer> reputationRewards = new LinkedHashMap<Integer, Integer>();
            JSONArray attachments;
            JSONArray got = new JSONArray();
            JSONArray skipped = new JSONArray();
            JSONArray notes = new JSONArray();

            int goldReward = 0;
            int coinReward = 0;
            int xpReward = 0;
            int cpReward = 0;
            int currentGold = 0;
            int currentCoins = 0;
            int currentExp = 0;
            int currentLevel = 1;
            int currentCp = ((Integer) user.properties.get(Users.CLASS_POINTS)).intValue();
            int newLevel = currentLevel;
            int newExp = currentExp;
            int newGold = 0;
            int newCoins = 0;
            int newCp = currentCp;
            boolean alreadyClaimed = false;

            JSONObject addedItems = new JSONObject();

            try {
                world.db.getJdbc().beginTransaction();

                QueryResult mail = world.db.getJdbc().query(
                        "SELECT Attachments, Claimed, (ExpiresAt IS NULL OR ExpiresAt > NOW()) AS Active " +
                        "FROM users_mail WHERE id = ? AND UserID = ? FOR UPDATE",
                        mailId, userId
                );

                if (!mail.next()) {
                    mail.close();
                    world.db.getJdbc().rollbackTransaction();
                    sendClaimError(world, user, mailId, "This letter could not be found.");
                    return;
                }

                attachments = parseAttachments(mail.getString("Attachments"));
                alreadyClaimed = mail.getInt("Claimed") == 1;
                boolean active = mail.getInt("Active") == 1;
                mail.close();

                if (!active) {
                    world.db.getJdbc().rollbackTransaction();
                    sendClaimError(world, user, mailId, "This letter has expired.");
                    return;
                }

                if (alreadyClaimed) {
                    world.db.getJdbc().rollbackTransaction();
                    JSONObject response = new JSONObject();
                    response.put("cmd", "mailClaim");
                    response.put("id", mailId);
                    response.put("ok", 1);
                    response.put("claimed", 1);
                    response.put("got", got);
                    response.put("skip", skipped);
                    response.put("notes", notes);
                    world.send(response, user);
                    return;
                }

                QueryResult account = world.db.getJdbc().query(
                        "SELECT Gold, Coins, Exp, Level FROM users WHERE id = ? FOR UPDATE",
                        userId
                );
                if (!account.next()) {
                    account.close();
                    throw new IllegalStateException("Your character record could not be loaded.");
                }
                currentGold = account.getInt("Gold");
                currentCoins = account.getInt("Coins");
                currentExp = account.getInt("Exp");
                currentLevel = account.getInt("Level");
                account.close();

                // Validate all attachments before changing any inventory or currency.
                int newBagSlots = 0;
                int newHouseSlots = 0;
                for (int i = 0; i < attachments.size(); i++) {
                    Object raw = attachments.get(i);
                    if (!(raw instanceof JSONObject)) {
                        throw new IllegalArgumentException("This letter contains an invalid reward.");
                    }

                    JSONObject attachment = (JSONObject) raw;
                    if (integerValue(attachment, "ok", 0) == 1) {
                        continue;
                    }

                    String type = String.valueOf(attachment.get("t")).toLowerCase();
                    int quantity = positiveAmount(attachment, "q");
                    if (quantity <= 0) {
                        throw new IllegalArgumentException("This letter contains an invalid reward quantity.");
                    }

                    if ("gold".equals(type)) {
                        goldReward += quantity;
                    } else if ("ac".equals(type)) {
                        coinReward += quantity;
                    } else if ("xp".equals(type)) {
                        xpReward += quantity;
                    } else if ("cp".equals(type)) {
                        cpReward += quantity;
                    } else if ("rep".equals(type)) {
                        int factionId = integerValue(attachment, "fid", 0);
                        if (factionId <= 1 || !world.factions.containsKey(factionId)) {
                            throw new IllegalArgumentException("This letter contains an invalid faction reward.");
                        }
                        Integer previous = reputationRewards.get(factionId);
                        reputationRewards.put(factionId, (previous == null ? 0 : previous.intValue()) + quantity);
                    } else if ("item".equals(type)) {
                        int itemId = integerValue(attachment, "iid", 0);
                        Item item = world.items.get(itemId);
                        if (item == null || item.isTemporary()) {
                            throw new IllegalArgumentException("An item in this letter is unavailable.");
                        }

                        int maxStack = Math.max(1, item.getStack());
                        QueryResult owned = world.db.getJdbc().query(
                                "SELECT id, Quantity FROM users_items " +
                                "WHERE UserID = ? AND ItemID = ? AND Bank = 0 LIMIT 1 FOR UPDATE",
                                userId, itemId
                        );

                        int existingId = 0;
                        int existingQuantity = 0;
                        if (owned.next()) {
                            existingId = owned.getInt("id");
                            existingQuantity = owned.getInt("Quantity");
                        }
                        owned.close();

                        ItemGrant existingGrant = grants.get(itemId);
                        int alreadyPlanned = (existingGrant == null ? 0 : existingGrant.quantity);
                        if (maxStack == 1 && (existingId > 0 || existingGrant != null)) {
                            skipped.add(i);
                            attachment.put("ok", 1);
                            attachment.put("skip", 1);
                            notes.add("You already own " + item.getName() + ".");
                            continue;
                        }

                        if (existingQuantity + alreadyPlanned + quantity > maxStack) {
                            skipped.add(i);
                            attachment.put("ok", 1);
                            attachment.put("skip", 1);
                            notes.add("You already have the maximum amount of " + item.getName() + ".");
                            continue;
                        }

                        if (existingGrant == null) {
                            grants.put(itemId, new ItemGrant(item, itemId, existingId, quantity));
                            if (existingId == 0) {
                                if (item.isHouse()) {
                                    newHouseSlots++;
                                } else {
                                    newBagSlots++;
                                }
                            }
                        } else {
                            existingGrant.quantity += quantity;
                        }

                        got.add(i);
                    } else {
                        throw new IllegalArgumentException("This letter contains an unsupported reward type.");
                    }
                }

                int bagUsed = world.db.getJdbc().queryForInt(
                        "SELECT COUNT(*) FROM users_items ui INNER JOIN items i ON i.id = ui.ItemID " +
                        "WHERE ui.UserID = ? AND ui.Bank = 0 AND i.Equipment NOT IN ('ho', 'hi')",
                        userId
                );
                int houseUsed = world.db.getJdbc().queryForInt(
                        "SELECT COUNT(*) FROM users_items ui INNER JOIN items i ON i.id = ui.ItemID " +
                        "WHERE ui.UserID = ? AND ui.Bank = 0 AND i.Equipment IN ('ho', 'hi')",
                        userId
                );

                int bagSlots = ((Integer) user.properties.get(Users.SLOTS_BAG)).intValue();
                int houseSlots = ((Integer) user.properties.get(Users.SLOTS_HOUSE)).intValue();
                if (bagUsed + newBagSlots > bagSlots || houseUsed + newHouseSlots > houseSlots) {
                    throw new IllegalArgumentException("Your inventory is full. Make room before claiming these rewards.");
                }

                int goldCap = ((Number) world.coreValues.get("intGoldCap")).intValue();
                int coinsCap = ((Number) world.coreValues.get("intCoinsCap")).intValue();
                newGold = Math.min(goldCap, currentGold + goldReward);
                newCoins = Math.min(coinsCap, currentCoins + coinReward);

                int maxLevel = ((Number) world.coreValues.get("intLevelMax")).intValue();
                newLevel = currentLevel;
                newExp = currentExp + xpReward;
                while (newLevel < maxLevel && newExp >= world.getExpToLevel(newLevel)) {
                    newExp -= world.getExpToLevel(newLevel);
                    newLevel++;
                }

                int oldCpRank = Users.getRankFromPoints(currentCp);
                newCp = Math.min(302500, currentCp + cpReward);
                if (newCp > currentCp) {
                    JSONObject equipment = (JSONObject) user.properties.get(Users.EQUIPMENT);
                    if (equipment != null && equipment.containsKey("ar")) {
                        JSONObject classEquipment = equipment.getJSONObject("ar");
                        int classItemId = classEquipment.getInt("ItemID");
                        world.db.getJdbc().run(
                                "UPDATE users_items SET Quantity = ? WHERE UserID = ? AND ItemID = ? AND Bank = 0",
                                newCp, userId, classItemId
                        );
                    }
                }

                // Persist inventory rewards.
                for (ItemGrant grant : grants.values()) {
                    int charItemId = grant.existingId;
                    if (charItemId > 0) {
                        world.db.getJdbc().run(
                                "UPDATE users_items SET Quantity = (Quantity + ?) WHERE id = ? AND UserID = ?",
                                grant.quantity, charItemId, userId
                        );
                    } else {
                        world.db.getJdbc().run(
                                "INSERT INTO users_items (UserID, ItemID, EnhID, Equipped, Quantity, Bank, Wear, DatePurchased) " +
                                "VALUES (?, ?, ?, 0, ?, 0, 0, NOW())",
                                userId, grant.itemId, grant.item.getEnhId(), grant.quantity
                        );
                        charItemId = Long.valueOf(world.db.getJdbc().getLastInsertId()).intValue();
                    }
                    addedItems.put(String.valueOf(grant.itemId), itemPayload(grant.item, grant.quantity, charItemId, world));
                }

                // Persist currencies and experience in the same transaction as the mail claim.
                world.db.getJdbc().run(
                        "UPDATE users SET Gold = ?, Coins = ?, Exp = ?, Level = ? WHERE id = ?",
                        newGold, newCoins, newExp, newLevel, userId
                );

                // Persist faction reputation rewards.
                Map factionPoints = (Map) user.properties.get(Users.FACTIONS);
                for (Map.Entry<Integer, Integer> entry : reputationRewards.entrySet()) {
                    int factionId = entry.getKey().intValue();
                    int amount = entry.getValue().intValue();
                    QueryResult faction = world.db.getJdbc().query(
                            "SELECT id, Reputation FROM users_factions WHERE UserID = ? AND FactionID = ? FOR UPDATE",
                            userId, factionId
                    );
                    int reputation;
                    if (faction.next()) {
                        reputation = Math.min(302500, faction.getInt("Reputation") + amount);
                        world.db.getJdbc().run(
                                "UPDATE users_factions SET Reputation = ? WHERE id = ?",
                                reputation, faction.getInt("id")
                        );
                    } else {
                        reputation = Math.min(302500, amount);
                        world.db.getJdbc().run(
                                "INSERT INTO users_factions (UserID, FactionID, Reputation) VALUES (?, ?, ?)",
                                userId, factionId, reputation
                        );
                    }
                    faction.close();
                    factionPoints.put(factionId, reputation);
                }

                // Every attachment is either granted or explicitly skipped (for duplicate items).
                for (int i = 0; i < attachments.size(); i++) {
                    Object raw = attachments.get(i);
                    if (raw instanceof JSONObject) {
                        ((JSONObject) raw).put("ok", 1);
                    }
                }

                world.db.getJdbc().run(
                        "UPDATE users_mail SET IsRead = 1, Claimed = 1, Attachments = ? WHERE id = ? AND UserID = ?",
                        attachments.toString(), mailId, userId
                );

                world.db.getJdbc().commitTransaction();
            } catch (Exception error) {
                try {
                    if (world.db.getJdbc().isInTransaction()) {
                        world.db.getJdbc().rollbackTransaction();
                    }
                } catch (Exception ignored) {
                }
                String message = (error.getMessage() == null || error.getMessage().trim().length() == 0)
                        ? "The rewards could not be claimed."
                        : error.getMessage();
                sendClaimError(world, user, mailId, message);
                SmartFoxServer.log.warning("Mailbox claim failed for user " + userId + ", mail " + mailId + ": " + message);
                return;
            }

            // Update the live character state only after the database transaction commits.
            user.properties.put(Users.CLASS_POINTS, newCp);
            boolean leveledUp = newLevel != currentLevel;
            if (leveledUp) {
                user.properties.put(Users.LEVEL, newLevel);
                world.users.sendStats(user, true);
            }

            if (!addedItems.isEmpty()) {
                JSONObject add = new JSONObject();
                add.put("cmd", "addItems");
                add.put("items", addedItems);
                world.send(add, user);
            }

            if (goldReward > 0 || coinReward > 0 || xpReward > 0 || cpReward > 0) {
                JSONObject reward = new JSONObject();
                reward.put("cmd", "addGoldExp");
                reward.put("id", -1);
                reward.put("typ", "mail");
                if (newExp != currentExp || newLevel != currentLevel) {
                    reward.put("intExp", xpReward);
                }
                if (newGold > currentGold) {
                    reward.put("intGold", newGold - currentGold);
                }
                if (newCoins > currentCoins) {
                    reward.put("intCoins", newCoins - currentCoins);
                }
                if (newCp > currentCp) {
                    reward.put("iCP", newCp - currentCp);
                }
                world.send(reward, user);
            }

            if (leveledUp) {
                JSONObject levelUp = new JSONObject();
                levelUp.put("cmd", "levelUp");
                levelUp.put("intLevel", newLevel);
                levelUp.put("intExpToLevel", world.getExpToLevel(newLevel));
                levelUp.put("xp", newExp);
                world.send(levelUp, user);
            }

            for (Map.Entry<Integer, Integer> entry : reputationRewards.entrySet()) {
                JSONObject reward = new JSONObject();
                reward.put("cmd", "addGoldExp");
                reward.put("id", -1);
                reward.put("typ", "mail");
                reward.put("FactionID", entry.getKey().intValue());
                reward.put("iRep", entry.getValue().intValue());
                world.send(reward, user);
            }

            JSONObject response = new JSONObject();
            response.put("cmd", "mailClaim");
            response.put("id", mailId);
            response.put("ok", 1);
            response.put("claimed", 1);
            response.put("got", got);
            response.put("skip", skipped);
            response.put("notes", notes);
            world.send(response, user);

            if (newCp > currentCp) {
                try {
                    JSONObject equipment = (JSONObject) user.properties.get(Users.EQUIPMENT);
                    if (equipment != null && equipment.containsKey("ar")) {
                        int classItemId = equipment.getJSONObject("ar").getInt("ItemID");
                        Item classItem = world.items.get(classItemId);
                        if (classItem != null && Users.getRankFromPoints(newCp) > Users.getRankFromPoints(currentCp)) {
                            world.users.loadSkills(user, classItem, newCp);
                        }
                    }
                } catch (Exception ignored) {
                }
            }
        }
    }
}
