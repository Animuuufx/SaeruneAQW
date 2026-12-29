//
package aqworlds.requests.events.trade;

import aqworlds.utils.Settings;
import aqworlds.world.avatars.State;
import aqworlds.db.model.Area;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Set;
import net.sf.json.JSONObject;

public class TradeRequest implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String username = params[0].toLowerCase();
        User client = world.zone.getUserByName(username);

        if (client == null) throw new RequestExceptionMessage("Player \"" + username + "\" could not be found.");
        if (world.staffManager.hasPermission(client, "staff.trade.protected") && !world.staffManager.hasPermission(user, "staff.trade.with_staff")) throw new RequestExceptionMessage("Cannot trade with staff member!");
        if ((Integer) user.properties.get(Users.DATABASE_ID) == (Integer) client.properties.get(Users.DATABASE_ID)) throw new RequestExceptionMessage("Cannot trade with yourself!");
        if (!Settings.isAllowed(Settings.TRADE, user, client)) throw new RequestExceptionMessage("Player \"" + username + "\" is not accepting trade invites.");
        if (((State) client.properties.get(Users.USER_STATE)).getState() == Users.STATE_COMBAT) throw new RequestExceptionMessage(client.getName() + " is currently busy.");
        if ((Integer) client.properties.get(Users.TRADE_TARGET) > -1) throw new RequestExceptionMessage(client.getName() + " is currently trading with someone else.");
        if ((Integer) client.properties.get(Users.LEVEL) < 5) throw new RequestExceptionMessage(client.getName() + " does not meet level (5) requirement.");
        if ((Integer) user.properties.get(Users.LEVEL) < 5) throw new RequestExceptionMessage("You need to be atleast level 5 to use this feature!");

        Area area = world.areas.get(room.getName().split("-")[0]);
        if (area.isPvP()) {
            throw new RequestExceptionMessage("You are not allowed to trade on PvP!");
        }
        
        Set<Integer> requestedTrade = (Set<Integer>) client.properties.get(Users.REQUESTED_TRADE);
        requestedTrade.add(user.getUserId());

        JSONObject tradeRequest = new JSONObject();
        tradeRequest.put("cmd", "ti"); 
        tradeRequest.put("owner", user.properties.get(Users.USERNAME));

        world.send(tradeRequest, client);
        world.send(new String[]{"server", "You have requested " + client.getName() + " to trade."}, user);
    }

}
