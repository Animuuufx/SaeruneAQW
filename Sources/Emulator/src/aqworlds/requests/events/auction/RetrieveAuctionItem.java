/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.requests.events.auction;

import aqworlds.db.model.Enhancement;
import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;

/**
 *
 * @author Rin
 */
public class RetrieveAuctionItem implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int userId = (Integer)user.properties.get(Users.DATABASE_ID);
        String auctionId = params[0];
        JSONObject sell = new JSONObject();
        sell.put("cmd", "retrieveAuctionItem");
        sell.put("bitSuccess", 0);
        sell.put("CharItemID", -1);
        world.db.getJdbc().beginTransaction();

        try {
            QueryResult auctionResult = world.db.getJdbc().query("SELECT * FROM users_markets WHERE id = ? AND Type = 'Auction'", auctionId);
            if (auctionResult.next()) {
                int inventoryCount = world.db.getJdbc().queryForInt("SELECT COUNT(*) AS rowcount FROM users_items LEFT JOIN items ON items.id = users_items.ItemID WHERE Equipment NOT IN ('ho','hi') AND Bank = 0 AND UserID = ? AND ItemID NOT IN (" + auctionResult.getInt("ItemID") + ")", user.properties.get(Users.DATABASE_ID));
                if (inventoryCount < (Integer)user.properties.get(Users.SLOTS_BAG)) {
                    if (userId == auctionResult.getInt("UserID")) {
                        if (auctionResult.getInt("Status") == 0) {
                            sell.put("AuctionID", auctionResult.getInt("id"));
                            JSONObject tr;
                            if (auctionResult.getInt("BuyerID") > 0) {
                                int gold = auctionResult.getInt("Gold") + world.db.getJdbc().queryForInt("SELECT Gold FROM users WHERE id = ?", userId);
                                int coins = auctionResult.getInt("Coins") + world.db.getJdbc().queryForInt("SELECT Coins FROM users WHERE id = ?", userId);
                                if (gold > world.coreValues.get("intGoldCap").intValue()) {
                                    sell.put("strMessage", "You have already reached maximum amount of gold!");
                                } else if (coins > world.coreValues.get("intCoinsCap").intValue()) {
                                    sell.put("strMessage", "You have already reached maximum amount of coins!");
                                } else {
                                    tr = new JSONObject();
                                    tr.put("cmd", "updateGoldCoins");
                                    tr.put("gold", gold);
                                    tr.put("coins", coins);
                                    world.send(tr, user);
                                    world.db.getJdbc().run("UPDATE users SET Coins = ?, Gold = ? WHERE id = ?", coins, gold, user.properties.get(Users.DATABASE_ID));
                                    world.db.getJdbc().run("UPDATE users_markets SET Status = 1 WHERE id = ? AND Type = 'Auction'", auctionId);
                                    sell.put("bitSuccess", 1);
                                }
                            } else {
                                Enhancement enhancement = (Enhancement)world.enhancements.get(auctionResult.getInt("EnhID"));
                                Item ItemObj = (Item)world.items.get(auctionResult.getInt("ItemID"));
                                tr = Item.getItemJSON(ItemObj, enhancement);
                                tr.put("iQty", auctionResult.getInt("Quantity"));
                                tr.put("iReqCP", ItemObj.getReqClassPoints());
                                tr.put("iReqRep", ItemObj.getReqReputation());
                                tr.put("FactionID", ItemObj.getFactionId());
                                tr.put("sFaction", world.factions.get(ItemObj.getFactionId()));
                                QueryResult UserItem = world.db.getJdbc().query("SELECT id FROM users_items WHERE ItemID = ? AND UserID = ? AND Bank = 0",ItemObj.getId(), (Integer)user.properties.get(Users.DATABASE_ID));
                                if (UserItem.next()) {
                                    sell.put("CharItemID", UserItem.getInt("id"));
                                    if (ItemObj.getStack() > 1) {
                                        int quantity = world.db.getJdbc().queryForInt("SELECT Quantity FROM users_items WHERE id = ? FOR UPDATE", UserItem.getInt("id"));
                                        if (quantity >= ItemObj.getStack()) {
                                            world.db.getJdbc().rollbackTransaction();
                                            sell.put("strMessage", "You cannot have more than " + ItemObj.getStack() + " of that item!");
                                            world.send(sell, user);
                                            auctionResult.close();
                                            UserItem.close();
                                            return;
                                        }

                                        world.db.getJdbc().run("INSERT INTO users_markets_logs (OwnerID, BuyerID, Coins, Gold, ItemID, EnhID, Quantity, Market, Type) VALUES (?, NULL, ?, ?, ?, ?, ?, 'Auction', 'Retrieve')", (Integer)user.properties.get(Users.DATABASE_ID), auctionResult.getInt("Coins") , auctionResult.getInt("Gold") , ItemObj.getId(),  auctionResult.getInt("EnhID"), auctionResult.getInt("Quantity"));
                                        world.db.getJdbc().run("UPDATE users_items SET Quantity = ? WHERE id = ?", quantity + auctionResult.getInt("Quantity"), UserItem.getInt("id"));
                                    } else if (ItemObj.getStack() == 1) {
                                        world.db.getJdbc().rollbackTransaction();
                                        sell.put("strMessage", "You cannot have more than " + ItemObj.getStack() + " of that item!");
                                        world.send(sell, user);
                                        auctionResult.close();
                                        UserItem.close();
                                        return;
                                    }
                                } else {
                                    world.db.getJdbc().run("INSERT INTO users_markets_logs (OwnerID, BuyerID, Coins, Gold, ItemID, EnhID, Quantity, Market, Type) VALUES (?, NULL, ?, ?, ?, ?, ?, 'Auction', 'Retrieve')", (Integer)user.properties.get(Users.DATABASE_ID), auctionResult.getInt("Coins") , auctionResult.getInt("Gold") , ItemObj.getId(),  auctionResult.getInt("EnhID"), auctionResult.getInt("Quantity"));
                                    world.db.getJdbc().run("INSERT INTO users_items (UserID, ItemID, EnhID, Equipped, Quantity, Bank) VALUES (?, ?, ?, 0, ?, 0)", (Integer)user.properties.get(Users.DATABASE_ID), ItemObj.getId(), auctionResult.getInt("EnhID"), auctionResult.getInt("Quantity"));
                                    sell.put("CharItemID", Long.valueOf(world.db.getJdbc().getLastInsertId()).intValue());
                                }

                                sell.put("item", tr);
                                sell.put("bitSuccess", 1);
                                auctionResult.close();
                                UserItem.close();
                                world.db.getJdbc().run("UPDATE users_markets SET Status = 1 WHERE id = ? AND Type = 'Auction'", auctionId);
                            }
                        } else {
                            sell.put("strMessage", "You have already claimed this auction item or reward.");
                        }
                    } else {
                        sell.put("strMessage", "Error[2]: Invalid Auction ID!");
                    }
                } else {
                    sell.put("strMessage", "Inventory Full!");
                }
            } else {
                sell.put("strMessage", "Error[1]: Invalid Auction ID!");
            }

            auctionResult.close();
        } catch (JdbcException var18) {
            if (world.db.getJdbc().isInTransaction()) {
                world.db.getJdbc().rollbackTransaction();
            }

            SmartFoxServer.log.severe("Error in retrieve item transaction: " + var18.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction()) {
                world.db.getJdbc().commitTransaction();
            }

        }

        world.send(sell, user);
        SmartFoxServer.log.fine(sell.toString());
    }
}