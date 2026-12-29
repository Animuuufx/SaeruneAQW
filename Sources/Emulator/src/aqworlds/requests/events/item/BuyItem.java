//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.item;

import aqworlds.db.model.ShopSeasonal;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;

import java.util.Date;
import java.util.Iterator;
import java.util.Map;
import java.util.Map.Entry;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import aqworlds.db.model.Item;
import aqworlds.db.model.Shop;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;

public class BuyItem implements IRequest {

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int itemId = Integer.parseInt(params[0]);
        int shopId = Integer.parseInt(params[1]);
        int shopItemId = Integer.parseInt(params[2]);
        int qty = Integer.parseInt(params[3]);

        Item item = world.items.get(itemId);
        Shop shop = world.shops.get(shopId);
        Map factions = (Map) user.properties.get(Users.FACTIONS);

        if (item == null || shop == null) {
            throw new RequestExceptionMessage("This item or shop is unavailable.");
        }

        String shopPermission = shop.getRequiredPermission();
        if (shopPermission != null && !world.staffManager.hasPermission(user, shopPermission)) {
            world.users.log(user, "Packet Edit [BuyItem]", "Attempted to purchase from a shop without its rank permission");
            throw new RequestExceptionMessage("Your rank does not have access to this shop.");
        }

        String itemPermission = item.getRequiredPermission();
        if (itemPermission != null && !world.staffManager.hasPermission(user, itemPermission)) {
            world.users.log(user, "Packet Edit [BuyItem]", "Attempted to purchase an item without its rank permission");
            throw new RequestExceptionMessage("Your rank does not have access to this item.");
        }

        if (!shop.items.containsValue(itemId)) {
            world.users.log(user, "Packet Edit [BuyItem]", "Attempted to purchase an item from wrong shop");
            return;
        }

        if (item.getFactionId() > 1 && (!factions.containsKey(item.getFactionId()) || (Integer) factions.get(item.getFactionId()) < item.getReqReputation()))
        {
            world.users.log(user, "Packet Edit [EquipItem]", "Attempted to equip an item without required reputation.");
            return;
        }

        ShopSeasonal shopSeasonal = world.shopSeasonal.getOrDefault(shopId, null);
        if (shopSeasonal != null && new Date().after(shopSeasonal.getEndDate())) throw new RequestExceptionMessage("This shop is currently unavailable for purchases.");

        int cost = item.getCost() * (item.getStack() > 1 ? (item.getQuantity() * qty) : 1);
        boolean upgrade = (Integer) user.properties.get(Users.UPGRADE_DAYS) > 0;

        JSONObject buy = new JSONObject();
        buy.put("cmd", "buyItem");
        buy.put("bitSuccess", 1);
        buy.put("CharItemID", -1);
        buy.put("iQty", 0);

        if (item.isUpgrade() && !upgrade) {
            buy.put("strMessage", "This item is member only!");
            buy.put("bitSuccess", 0);
        } else if (item.getLevel() > (Integer) user.properties.get(Users.LEVEL)) {
            buy.put("strMessage", "Level requirement not met!");
            buy.put("bitSuccess", 0);
        } else {
        } else {
            if (shop.isLimited()) {
                int remainingQuantity = world.db.getJdbc().queryForInt("SELECT QuantityRemain FROM shops_items WHERE ShopID = ? AND ItemID = ?", shopId, itemId);
                if (remainingQuantity <= 0) {
                    buy.put("strMessage", item.getName());
                    buy.put("bSoldOut", 1);
                    world.send(buy, user);
                    return;
                }
            } else {
                int houseCount = world.db.getJdbc().queryForInt("SELECT COUNT(*) AS rowcount FROM users_items LEFT JOIN items ON items.id = users_items.ItemID WHERE Equipment IN ('ho','hi') AND Bank = 0 AND UserID = ?", user.properties.get(Users.DATABASE_ID));

                if (shop.isHouse()) {
                    if (houseCount >= (Integer)user.properties.get(Users.SLOTS_HOUSE)) {
                        buy.put("strMessage", "House Inventory Full!");
                        buy.put("bitSuccess", 0);
                    }
                } else {
                    int inventoryCount = world.db.getJdbc().queryForInt("SELECT COUNT(*) AS rowcount FROM users_items LEFT JOIN items ON items.id = users_items.ItemID WHERE Equipment NOT IN ('ho','hi') AND Bank = 0 AND UserID = ?", user.properties.get(Users.DATABASE_ID));

                    if (!shop.isHouse() && inventoryCount >= (Integer)user.properties.get(Users.SLOTS_BAG)) {
                        buy.put("strMessage", "Inventory Full!");
                        buy.put("bitSuccess", 0);
                    }
                }
            }

            QueryResult userResult = world.db.getJdbc().query("SELECT Gold, Coins FROM users WHERE id = ?", user.properties.get(Users.DATABASE_ID));

            if (userResult.next()) {
                int gold = userResult.getInt("Gold");
                int coins = userResult.getInt("Coins");
                userResult.close();

                if ((!item.isCoins() && gold < cost) || (item.isCoins() && coins < cost)) {
                    buy.put("strMessage", "Insufficient funds!");
                    buy.put("bitSuccess", 0);
                }
            } else {
                buy.put("strMessage", "An error occurred while buying this item. Please contact staff.");
                buy.put("bitSuccess", 0);
                userResult.close();
            }

            if (!item.requirements.isEmpty() && !world.users.turnInItems(user, item.requirements)) {
                buy.put("strMessage", "You do not meet the requirements to buy this item.");
                buy.put("bitSuccess", 0);
            }

            world.db.getJdbc().beginTransaction();

            try {
                if ((Integer) buy.get("bitSuccess") == 1) {
                    QueryResult userItemResult = world.db.getJdbc().query("SELECT id, Quantity FROM users_items WHERE UserID = ? AND ItemID = ? AND Bank = 0", user.properties.get(Users.DATABASE_ID), itemId);

                    if (userItemResult.next()) {
                        int charItemQuantity = userItemResult.getInt("Quantity");
                        int charItemId = userItemResult.getInt("id");
                        userItemResult.close();

                        if ((item.getStack() > 1 && charItemQuantity >= item.getStack()) || item.getStack() == 1) {
                            world.db.getJdbc().rollbackTransaction();
                            buy.put("strMessage", "You cannot have more than " + item.getStack() + " of that item!");
                            buy.put("bitSuccess", 0);
                        } else {
                            world.db.getJdbc().run("UPDATE users_items SET Quantity = ? WHERE id = ?", (charItemQuantity + qty), charItemId);
                            buy.put("CharItemID", charItemId);
                        }
                    } else {
                        world.db.getJdbc().run("INSERT INTO users_items (UserID, ItemID, EnhID, Equipped, Quantity, Bank, DatePurchased) VALUES (?, ?, ?, 0, ?, 0, NOW())", user.properties.get(Users.DATABASE_ID), itemId, item.getEnhId(), qty);
                        buy.put("CharItemID", world.db.getJdbc().getLastInsertId());
                    }
                    userItemResult.close();

                    if ((Integer) buy.get("CharItemID") > -1 && (Integer) buy.get("bitSuccess") == 1) {
                        if (item.isCoins())
                            world.db.getJdbc().run("UPDATE users SET Coins = (Coins - ?) WHERE id = ?", cost, user.properties.get(Users.DATABASE_ID));
                        else
                            world.db.getJdbc().run("UPDATE users SET Gold = (Gold - ?) WHERE id = ?", cost, user.properties.get(Users.DATABASE_ID));

                        if (shop.isLimited())
                            world.db.getJdbc().run("UPDATE shops_items SET QuantityRemain = (QuantityRemain - ?) WHERE id = ? AND ShopID = ? AND ItemID = ? LIMIT 1", qty, shopItemId, shopId, itemId);

                        buy.put("bCoins", item.isCoins() ? 1 : 0);
                        buy.put("iCost", cost);
                        buy.put("iQty", qty);

                        world.db.getJdbc().commitTransaction();
                    } else {
                        world.db.getJdbc().rollbackTransaction();
                        buy.put("strMessage", "An error occurred while purchasing the item! (1)");
                        buy.put("bitSuccess", 0);
                        buy.put("CharItemID", -1);
                    }
                }
            } catch (JdbcException jdbcException) {
                if (world.db.getJdbc().isInTransaction()) {
                    world.db.getJdbc().rollbackTransaction();
                }

                SmartFoxServer.log.severe("Error in buy item transaction: " + jdbcException.getMessage());
            } finally {
                if (world.db.getJdbc().isInTransaction()) {
                    world.db.getJdbc().commitTransaction();
                }

            }
        }

        world.send(buy, user);

    }
}
