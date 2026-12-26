//
package aqworlds.requests.events.trade;

import aqworlds.db.model.Enhancement;
import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Set;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

public class TradeSwapInventory implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int userDbId = (Integer)user.properties.get(Users.DATABASE_ID);
        int itemId = Integer.parseInt(params[0]);
        int charItemId = Integer.parseInt(params[1]);
        int itemId2 = Integer.parseInt(params[2]);
        int charItemId2 = Integer.parseInt(params[3]);
        User client = SmartFoxServer.getInstance().getUserById(Integer.parseInt(params[4]));
        if (client == null) {
            throw new RequestExceptionMessage("Trade canceled. Other player could not be found.");
        } else {
            if (((Item)world.items.get(itemId)).isTemporary() || ((Item)world.items.get(itemId2)).isTemporary()) {
                SmartFoxServer.log.info("Kicking for attempting to transfer temporary items: " + user.properties.get(Users.USERNAME));
                world.users.kick(user);
                world.users.log(user, "Packet Edit [BankToInventory]", "Attempting to transfer temporary items.");
            }

            world.db.getJdbc().beginTransaction();

            try {
                QueryResult result = world.db.getJdbc().query("SELECT * FROM users_items WHERE id IN (?, ?) FOR UPDATE", charItemId, charItemId2);
                boolean item1 = false;
                boolean item2 = false;
                int dbItemId = 0;
                int EnhId = 0;
                int ItemQty = 0;

                while(true) {
                    while(result.next()) {
                        if (charItemId == result.getInt("id")) {
                            dbItemId = result.getInt("ItemID");
                            EnhId = result.getInt("EnhID");
                            ItemQty = result.getInt("Quantity");
                        }

                        if (userDbId == result.getInt("UserID") && itemId == result.getInt("ItemID")) {
                            item1 = true;
                        } else if (userDbId == result.getInt("UserID") && itemId2 == result.getInt("ItemID")) {
                            item2 = true;
                        }
                    }

                    result.close();
                    if (item1 && item2) {
                        Set<Integer> offers = (Set)user.properties.get(Users.ITEM_OFFER);
                        offers.remove(itemId2);
                        offers.add(itemId);
                        JSONObject bsi = new JSONObject();
                        bsi.put("cmd", "tradeSwapInv");
                        bsi.put("invItemID", itemId);
                        bsi.put("tradeItemID", itemId2);
                        world.send(bsi, user);
                        JSONObject bfi = new JSONObject();
                        bfi.put("cmd", "tradeToInv");
                        bfi.put("ItemID", itemId2);
                        bfi.put("Type", 2);
                        world.send(bfi, client);
                        JSONObject lb = new JSONObject();
                        JSONArray items = new JSONArray();
                        Enhancement enhancement = world.enhancements.get(EnhId);
                        Item item = world.items.get(dbItemId);
                        JSONObject itemObj = Item.getItemJSON(item, enhancement);
                        itemObj.put("CharItemID", charItemId2);
                        itemObj.put("iQty", ItemQty);
                        items.add(itemObj);
                        lb.put("cmd", "loadOffer");
                        lb.put("itemsB", items);
                        lb.put("bitSuccess", 1);
                        world.send(lb, client);
                    } else {
                        SmartFoxServer.log.info("Kicking for attempting to swap items not in possession: " + user.properties.get(Users.USERNAME));
                        world.users.kick(user);
                        world.users.log(user, "Packet Edit [TradeSwapInventory]", "Attemping to swap items not in possession.");
                    }
                    break;
                }
            } catch (JdbcException var29) {
                if (world.db.getJdbc().isInTransaction()) {
                    world.db.getJdbc().rollbackTransaction();
                }

                SmartFoxServer.log.severe("Error bank swap inventory transaction: " + var29.getMessage());
            } finally {
                if (world.db.getJdbc().isInTransaction()) {
                    world.db.getJdbc().commitTransaction();
                }

            }

        }
    }
}
