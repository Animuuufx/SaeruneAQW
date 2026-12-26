/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.requests.events.quest;

import aqworlds.db.model.*;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.requests.events.achievement.GetAchievement;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import com.google.common.collect.HashMultimap;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;

import java.util.*;
import java.util.List;
import java.util.Map.Entry;
import java.util.stream.Collectors;

import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import org.apache.commons.math3.distribution.EnumeratedDistribution;
import org.apache.commons.math3.util.Pair;

/**
 *
 * @author Mystical
 */
public class TryQuestComplete implements IRequest {

    private static final Random rand = new Random();
    private static final List<Integer> wheelQuests = Arrays.asList(1,2);
    private static final List<Integer> wheelTickets = Arrays.asList(12,13);
    private static final int boost = 3;
    private static final int potion = 11;

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int questId = Integer.parseInt(params[0]);
        int itemId = Integer.parseInt(params[1]);
        int quantity = Integer.parseInt(params[3]);

        Map<Integer, Integer> factions = (Map) user.properties.get(Users.FACTIONS);
        Set<Integer> userQuests = (Set) user.properties.get(Users.QUESTS);

        Quest quest = world.quests.get(questId);
        JSONObject ccqr = new JSONObject();

        ccqr.put("cmd", "ccqr");
        ccqr.put("QuestID", questId);
        ccqr.put("bSuccess", 0);

        JSONObject rewardObj;

        if (quest.isUpgrade() && (Integer)user.properties.get(Users.UPGRADE_DAYS) < 0) {
            world.send(ccqr, user);
            world.users.log(user, "Packet Edit [TryQuestComplete]", "Attempted to complete member-only quest.");
            return;
        }

        if (quest.getFactionId() > 1 && factions.containsKey(quest.getFactionId()) && factions.get(quest.getFactionId()) < quest.getReqReputation()) {
            world.send(ccqr, user);
            world.users.log(user, "Packet Edit [TryQuestComplete]", "Attempted to complete a quest without required reputation.");
            return;
        }

        if (!userQuests.contains(questId) && !wheelQuests.contains(questId) && quest.getWarId() <= 0) {
            ccqr.put("bSuccess", 0);
            world.users.log(user, "Packet Edit [TryQuestComplete]", "Attempted to complete an unaccepted quest: " + quest.getName());
            return;
        }

        if (!quest.getField().isEmpty() && world.users.getAchievement(quest.getField(), quest.getIndex(), user) != 0) {
            world.send(ccqr, user);
            world.users.log(user, "Packet Edit [TryQuestComplete]", "Failed to pass achievement validation while attempting to complete quest: " + quest.getName());
            world.send(new String[]{"server", "Quest daily/monthly limit has been reached. Please try again later."}, user);
            return;
        }

        if ((wheelQuests.contains(questId) && (Integer)user.properties.get(Users.LEVEL) < quest.getLevel())) {
            world.sendModal("You need to be atleast level " + quest.getLevel() + " to spin the wheel!", "red,medium", user);
            return;
        }

        Map<Integer, Integer> requirementItems = quest.requirements.entries().stream().collect(Collectors.toMap(Map.Entry::getKey, entry -> entry.getValue().quantity));

        if (!world.users.turnInItems(user, requirementItems)) {
            ccqr.put("bSuccess", 0);
            world.users.log(user, "Packet Edit [TryQuestComplete]", "Failed to pass turn in validation while attempting to complete quest: " + quest.getName());
            world.send(ccqr, user);
            return;
        }

        int exp = quest.getExperience() * quantity;
        int gold = quest.getGold() * quantity;
        int coins = quest.getCoins() * quantity;
        int classPoints = quest.getClassPoints() * quantity;
        int reputation = quest.getReputation() * quantity;

        if (wheelQuests.contains(questId) && quantity == 1)
        {
            doWheel(user, world);
        }
        else
        {
            for (int i = 0; i < quantity; i++)
            {
                if (quest.rewards.size() > 0) {
                    HashMultimap<Integer, Integer> randomItems = HashMultimap.create();

                    for (Entry<Integer, QuestReward> entry : quest.rewards.entries()) {
                        QuestReward info = entry.getValue();
                        String type = info.type;

                        switch (type) {
                            case "C":
                                if (itemId == info.itemId) world.users.dropItem(user, info.itemId, info.quantity);
                                else world.users.kick(user);
                                break;
                            case "R":
                            case "rand":
                                randomItems.put(info.itemId, info.quantity);
                                break;
                            case "S":
                            default:
                                world.users.dropItem(user, info.itemId, info.quantity);
                                break;
                        }
                    }

                    if (randomItems.size() > 0) {
                        List<Integer> keys = new ArrayList<>(randomItems.keySet());
                        int randomKey = keys.get(rand.nextInt(keys.size()));
                        Object[] qty = randomItems.get(randomKey).toArray();
                        int randomValue = (Integer) qty[rand.nextInt(qty.length)];
                        world.users.dropItem(user, randomKey, randomValue);
                    }
                }

            }
        }

        world.users.giveRewards(user, exp, gold, coins, classPoints, reputation, quest.getFactionId(), user.getUserId(), "p");

        rewardObj = new JSONObject();
        rewardObj.put("intGold", gold);
        rewardObj.put("intCoins", coins);
        rewardObj.put("intExp", exp);
        rewardObj.put("iCP", classPoints);

        if (quest.getFactionId() > 0) rewardObj.put("iRep", reputation);
        if (quest.getWarId() > 0) {
            int points = quest.isWarMega() ? 2 : 1;
            world.db.getJdbc().run("UPDATE wars SET Points = Points + ? WHERE id = ?", points, quest.getWarId());
        }

        ccqr.put("rewardObj", rewardObj);
        ccqr.put("sName", quest.getName());
        ccqr.put("bSuccess", 1);

        if (quest.getSlot() > 0 && world.users.getQuestValue(user, quest.getSlot()) < quest.getValue()) world.users.setQuestValue(user, quest.getSlot(), quest.getValue());
        if (!quest.getField().isEmpty()) world.users.setAchievement(quest.getField(), quest.getIndex(), 1, user);

        userQuests.remove(questId);

        world.send(ccqr, user);

        if (quest.getAchievementID() > 0) new GetAchievement().process(new String[]{ String.valueOf(quest.getAchievementID())}, user, world, room);
    }

    private void doWheel(User user, World world) throws RequestExceptionMessage {
        int charItemId = -1;
        int quantity1 = 0;
        int quantity2 = 0;
        int charItemId1 = -1;
        int charItemId2 = -1;
        boolean canDrop1 = true;
        boolean canDrop2 = true;
        boolean valid = false;

        for (int ticket : wheelTickets)
        {
            if (world.users.turnInItem(user, ticket, 1))
            {
                valid = true;
                break;
            }
        }

        if (!valid) throw new RequestExceptionMessage("Insufficient amount of tickets.");

        List<Pair<Integer, Double>> samples = new ArrayList<>(world.wheels.size());
        for (Entry<Integer, Wheel> entry : world.wheels.entrySet()) {
            Integer pickedItem = entry.getKey();
            Double Chance = (entry.getValue()).chance;
            samples.add(new Pair<>(pickedItem, Chance));
        }

        int itemId = (new EnumeratedDistribution<>(samples)).sample();

        world.db.getJdbc().beginTransaction();
        try {
            QueryResult userItemResult = world.db.getJdbc().query("SELECT id FROM users_items WHERE ItemID = ? AND UserID = ? FOR UPDATE", itemId, user.properties.get(Users.DATABASE_ID));
            if (userItemResult.next()) {
                charItemId = userItemResult.getInt("id");
            }
            userItemResult.close();

            QueryResult boostResult = world.db.getJdbc().query("SELECT id, Quantity FROM users_items WHERE ItemID = ? AND UserID = ? FOR UPDATE", boost, user.properties.get(Users.DATABASE_ID));
            if (boostResult.next()) {
                Item boostObj = world.items.get(boost);
                charItemId1 = boostResult.getInt("id");
                quantity1 = boostResult.getInt("Quantity");

                if (quantity1 >= boostObj.getStack())
                    canDrop1 = false;
                else
                    world.db.getJdbc().run("UPDATE users_items SET Quantity = (Quantity + 1) WHERE id = ?", charItemId1);

            } else {
                world.db.getJdbc().run("INSERT INTO users_items (UserID, ItemID, EnhID, Equipped, Quantity, Bank, DatePurchased) VALUES (?, ?, ?, 0, ?, 0, NOW())", user.properties.get(Users.DATABASE_ID), boost, 1, 1);
                charItemId1 = Long.valueOf(world.db.getJdbc().getLastInsertId()).intValue();
                quantity1 = 1;
            }
            boostResult.close();

            QueryResult potionResult = world.db.getJdbc().query("SELECT id, Quantity FROM users_items WHERE ItemID = ? AND UserID = ? FOR UPDATE", potion, user.properties.get(Users.DATABASE_ID));
            if (potionResult.next()) {
                Item potionObj = world.items.get(potion);
                charItemId2 = potionResult.getInt("id");
                quantity2 = potionResult.getInt("Quantity");

                if (quantity2 >= potionObj.getStack())
                    canDrop2 = false;
                else
                    world.db.getJdbc().run("UPDATE users_items SET Quantity = (Quantity + 1) WHERE id = ?", charItemId2);

            } else {
                world.db.getJdbc().run("INSERT INTO users_items (UserID, ItemID, EnhID, Equipped, Quantity, Bank, DatePurchased) VALUES (?, ?, ?, 0, ?, 0, NOW())", user.properties.get(Users.DATABASE_ID), potion, 1, 1);
                charItemId2 = Long.valueOf(world.db.getJdbc().getLastInsertId()).intValue();
                quantity2 = 1;
            }
            potionResult.close();
        } catch (JdbcException jdbcException) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
            SmartFoxServer.log.severe("Error in wheel transaction: " + jdbcException.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();
        }

        JSONObject wheelObj = new JSONObject();
        wheelObj.put("cmd", "Wheel");

        JSONObject dropItems = new JSONObject();

        Item item = world.items.get(itemId);
        wheelObj.put("Item", Item.getItemJSON(item));
        wheelObj.put("dropQty", (world.wheels.get(item.getId())).quantity);
        wheelObj.put("CharItemID", charItemId);

        if (canDrop1)
        {
            dropItems.put(String.valueOf(boost), Item.getItemJSON(world.items.get(boost)));
            wheelObj.put("charItem1", charItemId1);
            wheelObj.put("iQty1", quantity1);
        }

        if (canDrop2)
        {
            dropItems.put(String.valueOf(potion), Item.getItemJSON(world.items.get(potion)));
            wheelObj.put("charItem2", charItemId2);
            wheelObj.put("iQty2", quantity2);
        }

        wheelObj.put("dropItems", dropItems);

        world.send(wheelObj, user);

        Wheel wheel = world.wheels.getOrDefault(item.getId(), null);

        if (wheel == null || wheel.quantity < 1) return;

        if (charItemId < 1) {
            world.send(new String[]{"wheel", "You won " + item.getName()}, user);
            world.users.dropItem(user, item.getId(), world.wheels.get(item.getId()).quantity);
        }
    }

}