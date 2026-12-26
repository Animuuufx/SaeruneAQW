//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.item;

import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Date;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;

public class SellItem implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int userId = (Integer) user.properties.get(Users.DATABASE_ID);
        int itemId = Integer.parseInt(params[0]);
        int qty = Integer.parseInt(params[1]);
        int charItemId = Integer.parseInt(params[2]);
		
        JSONObject sell = new JSONObject();
        sell.put("cmd", "sellItem");
		
        world.db.getJdbc().beginTransaction();
        try {
            QueryResult itemResult = world.db.getJdbc().query("SELECT Quantity, DatePurchased, ItemID, UserID FROM users_items WHERE id = ?", charItemId);
            if (itemResult.next()) {
                int userItemQty = itemResult.getInt("Quantity");
                int userDbId = itemResult.getInt("UserID");
                int itemDbId = itemResult.getInt("ItemID");
                Date purchase = itemResult.getDate("DatePurchased");
                itemResult.close();
				
                Item item = world.items.get(itemId);
                if (!item.isSellable()) {
                    world.send(new String[]{"warning", "Item not sell-able."}, user);
                } else {
                    if (userDbId == userId && itemDbId == itemId) {
                        QueryResult userResult = world.db.getJdbc().query("SELECT Gold, Coins FROM users WHERE id = ? FOR UPDATE", userId);
                        
						if (userResult.next()) {
                            int coins = userResult.getInt("Coins");
                            int gold = userResult.getInt("Gold");
                            userResult.close();

                            Date endDate = new Date();
                            long diff = endDate.getTime() - purchase.getTime();
                            long diffHours = diff / (60 * 60 * 1000);

                            if (!item.isCoins()) {
                                int goldCost = (item.getCost() / 4) * qty;
                                int totalGold = gold + goldCost;
                                sell.put("intAmount", goldCost);
                                world.db.getJdbc().run("UPDATE users SET Gold = ? WHERE id = ?", totalGold, userId);
                            } else  {
                                int coinCost = (diffHours < 24 ? ((item.getCost() / 10) * 9) : (item.getCost() / 4)) * qty;
                                int totalCoins = coins + coinCost;
                                sell.put("intAmount", coinCost);
                                world.db.getJdbc().run("UPDATE users SET Coins = ? WHERE id = ?", totalCoins, userId);
                            }

                            int quantityLeft = (userItemQty - qty);

                            if (item.getStack() > 1) {
                                if (quantityLeft > 0)
                                    world.db.getJdbc().run("UPDATE users_items SET Quantity = ? WHERE id = ?", quantityLeft, charItemId);
                                else
                                    world.db.getJdbc().run("DELETE FROM users_items WHERE id = ?", charItemId);
                            } else {
                                world.db.getJdbc().run("DELETE FROM users_items WHERE id = ?", charItemId);
                            }

                            sell.put("iQty", qty);
                            sell.put("iQtyNow", quantityLeft);
                            sell.put("CharItemID", charItemId);
                            sell.put("bCoins", item.isCoins());
                            world.send(sell, user);
                        }

                        userResult.close();
                    } else
                        world.users.log(user, "Packet Edit [SellItem]", "Attempted to sell an item not in possession");
				}				
            }

            itemResult.close();
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
            SmartFoxServer.log.severe("Error in sell item transaction: " + je.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();
        }

    }
}