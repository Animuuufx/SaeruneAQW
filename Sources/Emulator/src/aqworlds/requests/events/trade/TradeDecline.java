//
package aqworlds.requests.events.trade;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Set;

public class TradeDecline implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        User client = world.zone.getUserByName(params[0].toLowerCase());
        if (client != null) {
            Set<Integer> requestedTrade = (Set)user.properties.get(Users.REQUESTED_TRADE);
            requestedTrade.remove(client.getUserId());
            world.send(new String[]{"server", user.getName() + " declined your trade request."}, client);
        }
    }
}
