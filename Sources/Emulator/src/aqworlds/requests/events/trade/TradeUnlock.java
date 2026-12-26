//
package aqworlds.requests.events.trade;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import net.sf.json.JSONObject;

public class TradeUnlock implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        User client = SmartFoxServer.getInstance().getUserById(Integer.parseInt(params[0]));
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
}
