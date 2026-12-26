//
package aqworlds.requests.events.trade;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.HashMap;
import net.sf.json.JSONObject;

public class TradeCancel implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        try {
            JSONObject tr = new JSONObject();
            tr.put("cmd", "tradeCancel");
            tr.put("bitSuccess", 1);

            user.properties.put(Users.TRADE_OFFERS, new HashMap<Integer, Integer>());
            user.properties.put(Users.TRADE_OFFERS_ENHID, new HashMap<Integer, Integer>());
            user.properties.put(Users.TRADE_TARGET, -1);
            user.properties.put(Users.TRADE_GOLD, 0);
            user.properties.put(Users.TRADE_COINS, 0);
            user.properties.put(Users.TRADE_LOCK, false);
            user.properties.put(Users.TRADE_DEAL, false);

            world.send(tr, user);

            if ((Integer) user.properties.get(Users.TRADE_TARGET) > -1)
                world.send(new String[]{"warning", "Trade session has been canceled."}, user);

            User client = SmartFoxServer.getInstance().getUserById(Integer.parseInt(params[0]));
            if (client == null) return;

            if ((Integer) client.properties.get(Users.TRADE_TARGET) == user.getUserId()) {
                client.properties.put(Users.TRADE_OFFERS, new HashMap<Integer, Integer>());
                client.properties.put(Users.TRADE_OFFERS_ENHID, new HashMap<Integer, Integer>());
                client.properties.put(Users.TRADE_TARGET, -1);
                client.properties.put(Users.TRADE_GOLD, 0);
                client.properties.put(Users.TRADE_COINS, 0);
                client.properties.put(Users.TRADE_LOCK, false);
                client.properties.put(Users.TRADE_DEAL, false);

                world.send(tr, client);
                world.send(new String[]{"warning", "Trade session has been canceled."}, client);
            }
        } catch (NumberFormatException ex) {
            world.send(new String[]{"warning", "Invalid input. If you think this message is wrong, please contact game administrators."}, user);
        }
    }

}