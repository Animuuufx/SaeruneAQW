//
package aqworlds.requests.events.trade;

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
import net.sf.json.JSONObject;

public class TradeToInventory implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int userDbId = (Integer)user.properties.get(Users.DATABASE_ID);
        int itemId = Integer.parseInt(params[0]);
        int charItemId = Integer.parseInt(params[1]);
        User client = SmartFoxServer.getInstance().getUserById(Integer.parseInt(params[2]));
        if (client == null) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage("Trade canceled. Other player could not be found.");
        } else if (client.getUserId() != (Integer)user.properties.get(Users.TRADE_TARGET)) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage(client.getName() + " has canceled the trade.");
        } else if (user.getUserId() != (Integer)client.properties.get(Users.TRADE_TARGET)) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage(client.getName() + " has canceled the trade.");
        } else if (user.getName().equals(client.getName())) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage(client.getName() + " has canceled the trade.");
        } else {
            world.db.getJdbc().beginTransaction();

            try {
                QueryResult result = world.db.getJdbc().query("SELECT ItemID, EnhID, UserID, Quantity FROM users_items WHERE id = ? FOR UPDATE", charItemId);
                if (result.next() && userDbId == result.getInt("UserID") && itemId == result.getInt("ItemID")) {
                    result.close();
                    Map<Integer, Integer> offers = (Map)user.properties.get(Users.ITEM_OFFER);
                    if (offers.get(itemId) != null) {
                        world.users.removeOfferItem(user, itemId, (Integer)offers.get(itemId));
                    }

                    JSONObject bfi = new JSONObject();
                    bfi.put("cmd", "tradeToInv");
                    bfi.put("ItemID", itemId);
                    bfi.put("Type", 1);
                    world.send(bfi, user);
                    bfi.put("Type", 2);
                    world.send(bfi, client);
                    JSONObject tr;
                    if ((Boolean)user.properties.get(Users.TRADE_LOCK)) {
                        user.properties.put(Users.TRADE_LOCK, false);
                        user.properties.put(Users.TRADE_DEAL, false);
                        tr = new JSONObject();
                        tr.put("cmd", "tradeUnlock");
                        tr.put("bitSuccess", 1);
                        world.send(tr, user);
                    }

                    if ((Boolean)client.properties.get(Users.TRADE_LOCK)) {
                        client.properties.put(Users.TRADE_LOCK, false);
                        client.properties.put(Users.TRADE_DEAL, false);
                        tr = new JSONObject();
                        tr.put("cmd", "tradeUnlock");
                        tr.put("bitSuccess", 1);
                        world.send(tr, client);
                    }
                }

                result.close();
            } catch (JdbcException var16) {
                if (world.db.getJdbc().isInTransaction()) {
                    world.db.getJdbc().rollbackTransaction();
                }

                SmartFoxServer.log.severe("Error in trade to inventory transaction: " + var16.getMessage());
            } finally {
                if (world.db.getJdbc().isInTransaction()) {
                    world.db.getJdbc().commitTransaction();
                }

            }

        }
    }
}
