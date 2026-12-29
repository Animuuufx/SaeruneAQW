package aqworlds.requests.events.trade;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.HashMap;
import java.util.Set;
import net.sf.json.JSONObject;

public class TradeAccept implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String username = params[0].toLowerCase();
        User client = world.zone.getUserByName(username);
        if (client == null) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage("Trade canceled. Other player could not be found.");
        } else if (user.getName().equals(client.getName())) {
            throw new RequestExceptionMessage("Can't do that right now.");
        } else if ((Integer)user.properties.get(Users.TRADE_TARGET) > -1) {
            throw new RequestExceptionMessage("Can't do that right now.");
        } else if ((Integer)client.properties.get(Users.TRADE_TARGET) > -1) {
            throw new RequestExceptionMessage("Can't do that right now.");
        } else {
            Set<Integer> requestedTrade = (Set)user.properties.get(Users.REQUESTED_TRADE);
            if (requestedTrade.contains(client.getUserId())) {
                requestedTrade.remove(user.getUserId());
                if (world.staffManager.hasPermission(client, "staff.trade.protected") && !world.staffManager.hasPermission(user, "staff.trade.with_staff")) {
                    throw new RequestExceptionMessage("Cannot trade with staff member!");
                }

                if ((Integer)user.properties.get(Users.DATABASE_ID) == (Integer)client.properties.get(Users.DATABASE_ID)) {
                    throw new RequestExceptionMessage("Cannot trade with yourself!");
                }

                user.properties.put(Users.ITEM_OFFER, new HashMap());
                user.properties.put(Users.ITEM_OFFER_ENHANCEMENT, new HashMap());
                user.properties.put(Users.TRADE_TARGET, client.getUserId());
                user.properties.put(Users.TRADE_GOLD, 0);
                user.properties.put(Users.TRADE_COINS, 0);
                user.properties.put(Users.TRADE_LOCK, false);
                user.properties.put(Users.TRADE_DEAL, false);
                client.properties.put(Users.ITEM_OFFER, new HashMap());
                client.properties.put(Users.ITEM_OFFER_ENHANCEMENT, new HashMap());
                client.properties.put(Users.TRADE_TARGET, user.getUserId());
                client.properties.put(Users.TRADE_GOLD, 0);
                client.properties.put(Users.TRADE_COINS, 0);
                client.properties.put(Users.TRADE_LOCK, false);
                client.properties.put(Users.TRADE_DEAL, false);
                JSONObject di = new JSONObject();
                di.put("userid", user.getUserId());
                di.put("cmd", "startTrade");
                world.send(di, client);
                di.put("userid", client.getUserId());
                world.send(di, user);
            }

        }
    }
}
