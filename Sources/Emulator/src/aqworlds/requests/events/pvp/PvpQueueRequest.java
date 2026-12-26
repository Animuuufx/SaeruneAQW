package aqworlds.requests.events.pvp;

import aqworlds.db.model.Area;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import net.sf.json.JSONObject;

public class PvpQueueRequest implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String warzone = params[0];
		
		if ((Integer) user.properties.get(Users.LEVEL) < 5) throw new RequestExceptionMessage("You need to be atleast level 5 to join a PvP Brawl!");
		
        Area area = world.areas.get(warzone);
        if (area == null && !warzone.equals("none")) {
            throw new RequestExceptionMessage("Cannot queue on an invalid brawl.");
        } else {
            JSONObject PVPQ = new JSONObject();
            PVPQ.put("cmd", "PVPQ");
            PVPQ.put("bitSuccess", 0);
			
            if (warzone.equals("none")) {
                world.warzoneQueue.removeUserFromQueues(user);
                world.send(new String[]{"server", "You have been removed from the Warzone's queue"}, user);
            } else {
                world.warzoneQueue.queueUser(warzone, user);
                PVPQ.put("bitSuccess", 1);
                PVPQ.put("warzone", warzone);
                PVPQ.put("avgWait", -1);
                world.send(new String[]{"server", "You joined the Warzone queue for " + warzone + "!"}, user);
            }
			world.send(PVPQ, user);
        }
    }
	
}
