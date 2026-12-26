//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.duel;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Set;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class DuelDecline implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
		
        User client = world.zone.getUserByName(params[0].toLowerCase());
        if(client == null) return;
		
        Set<Integer> requestedDuel = (Set<Integer>) user.properties.get(Users.REQUESTED_DUEL);
        requestedDuel.remove(client.getUserId());
        world.send(new String[]{"server", user.getName() + " declined your duel challenge."}, client);
    }
}
