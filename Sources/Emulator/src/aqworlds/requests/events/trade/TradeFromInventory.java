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
import java.util.Map;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

public class TradeFromInventory implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int userDbId = (Integer)user.properties.get(Users.DATABASE_ID);
        int itemId = Integer.parseInt(params[0]);
        int charItemId = Integer.parseInt(params[1]);
        int quantity = Integer.parseInt(params[3]);

        Item item = (Item)world.items.get(itemId);
        User client = SmartFoxServer.getInstance().getUserById(Integer.parseInt(params[2]));
        if (client == null) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage("Trade canceled. Other player could not be found.");
        } else if (user.getName().equals(client.getName())) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage(client.getName() + " has canceled the trade.");
        } else if (item == null) {
            (new TradeCancel()).process(new String[]{Integer.toString(client.getUserId())}, user, world, room);
            throw new RequestExceptionMessage("Item could not be found.");
        } else if (client.getUserId() != (Integer)user.properties.get(Users.TRADE_TARGET)) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage(client.getName() + " has canceled the trade.");
        } else if (user.getUserId() != (Integer)client.properties.get(Users.TRADE_TARGET)) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage(client.getName() + " has canceled the trade.");
        } else if (item.isTemporary()) {
            (new TradeCancel()).process(new String[]{Integer.toString(client.getUserId())}, user, world, room);
            throw new RequestExceptionMessage("Cannot transfer temporary items. Please contact Game Administrators regarding this problem.");
        } else if (quantity <= 0) {
            (new TradeCancel()).process(new String[]{Integer.toString(user.getUserId())}, client, world, world.zone.getRoom(client.getRoom()));
            SmartFoxServer.log.warning("Attempting to put negative item quantity amount: " + user.properties.get(Users.USERNAME));
            world.users.log(user, "Packet Edit [TradeFromInventory]", "Attempting to put negative item quantity amount");
            world.users.kick(user);
        } else if (!item.isTradeable()) {
            JSONObject tr = new JSONObject();
            tr.put("cmd", "tradeFromInv");
            tr.put("bitSuccess", 0);
            tr.put("msg", item.getName() + " is a non-tradable item!");
            world.send(tr, user);
        } else {
            if (item.getFactionId() > 1) {
                Map<Integer, Integer> factions = (Map)client.properties.get(Users.FACTIONS);
                JSONObject tr;
                if (!factions.containsKey(item.getFactionId())) {
                    tr = new JSONObject();
                    tr.put("cmd", "tradeFromInv"); 
                    tr.put("bitSuccess", 0);
                    tr.put("msg", "Reputation requirement not met for " + client.getName() + "! " + item.getName() + " requires " + (String)world.factions.get(item.getFactionId()) + ", Rank " + Users.getRankFromPoints(item.getReqReputation()) + ".");
                    world.send(tr, user);
                    return;
                }

                if ((Integer)factions.get(item.getFactionId()) < item.getReqReputation()) {
                    tr = new JSONObject();
                    tr.put("cmd", "tradeFromInv");
                    tr.put("bitSuccess", 0);
                    tr.put("msg", "Reputation requirement not met for " + client.getName() + "! " + item.getName() + " requires " + (String)world.factions.get(item.getFactionId()) + ", Rank " + Users.getRankFromPoints(item.getReqReputation()) + ".");
                    world.send(tr, user);
                    return;
                }
            }

            world.db.getJdbc().beginTransaction();

            try {
                QueryResult result = world.db.getJdbc().query("SELECT * FROM users_items WHERE id = ? FOR UPDATE", charItemId);
                if (result.next() && userDbId == result.getInt("UserID") && itemId == result.getInt("ItemID")) {
                    //if(result.getInt("Bind") == 0) {
                        Map<Integer, Integer> offers = (Map) user.properties.get(Users.ITEM_OFFER);
                        JSONObject bfi;
                        if (result.getInt("Quantity") < quantity) {
                            bfi = new JSONObject();
                            bfi.put("cmd", "tradeFromInv");
                            bfi.put("bitSuccess", 0);
                            bfi.put("msg", "Invalid quantity amount!");
                            world.send(bfi, user);
                        } else {
                            world.users.addOfferItem(user, itemId, quantity, result.getInt("EnhID"));
                            bfi = new JSONObject();
                            bfi.put("cmd", "tradeFromInv");
                            bfi.put("ItemID", itemId);
                            bfi.put("bSuccess", 1);
                            bfi.put("Type", 1);
                            bfi.put("Quantity", offers.get(itemId));
                            world.send(bfi, user);
                            JSONObject lb = new JSONObject();
                            JSONArray items = new JSONArray();
                            int enhId = result.getInt("EnhID");
                            Enhancement enhancement = (Enhancement) world.enhancements.get(enhId);
                            JSONObject itemObj = Item.getItemJSON(item, enhancement);
                            itemObj.put("CharItemID", result.getString("id"));
                            itemObj.put("iQty", offers.get(itemId));
                            itemObj.put("iReqCP", item.getReqClassPoints());
                            itemObj.put("iReqRep", item.getReqReputation());
                            itemObj.put("FactionID", item.getFactionId());
                            itemObj.put("sFaction", world.factions.get(item.getFactionId()));
                            items.add(itemObj);
                            lb.put("cmd", "loadOffer");
                            lb.put("itemsB", items);
                            lb.put("bitSuccess", 1);
                            world.send(lb, client);
                            if ((Boolean) user.properties.get(Users.TRADE_LOCK) || (Boolean) client.properties.get(Users.TRADE_LOCK)) {
                                user.properties.put(Users.TRADE_LOCK, false);
                                user.properties.put(Users.TRADE_DEAL, false);
                                client.properties.put(Users.TRADE_LOCK, false);
                                client.properties.put(Users.TRADE_DEAL, false);
                                JSONObject tr = new JSONObject();
                                tr.put("cmd", "tradeUnlock");
                                tr.put("bitSuccess", 1);
                                world.send(tr, user);
                                world.send(tr, client);
                            }
                        }
					/**
                    } else {
                        JSONObject bfi;
                        bfi = new JSONObject();
                        bfi.put("cmd", "tradeFromInv");
                        bfi.put("bitSuccess", 0);
                        bfi.put("msg", "You cannot trade bounded item.");
                        world.send(bfi, user);
                    }
					**/
                }

                result.close();
            } catch (JdbcException var23) {
                if (world.db.getJdbc().isInTransaction()) {
                    world.db.getJdbc().rollbackTransaction();
                }

                SmartFoxServer.log.severe("Error in trade from inventory transaction: " + var23.getMessage());
            } finally {
                if (world.db.getJdbc().isInTransaction()) {
                    world.db.getJdbc().commitTransaction();
                }

            }

        }
    }
}
