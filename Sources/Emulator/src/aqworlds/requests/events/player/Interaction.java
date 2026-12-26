package aqworlds.requests.events.player;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Random;
import net.sf.json.JSONObject;

public class Interaction implements IRequest {
	
    private static final Random rand;
	
    static {
        rand = new Random();
    }

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        JSONObject ia = new JSONObject();
        ia.put("iAccessLevel", user.properties.get(Users.ACCESS));
        ia.put("cmd", "ia");
        ia.put("oName", params[1]);
        ia.put("typ", params[0]);
        ia.put("iUpgDays", 0);
        ia.put("unm", user.getName());
		
        if (params[0].equals("rval"))
            ia.put("val", rand.nextInt(9000));
        else if (params[0].equals("str")) {
            if (params[2].equals("aaaa")) {
                String username = params[3].toLowerCase();
                User client = world.zone.getUserByName(username);
                if (client == null) throw new RequestExceptionMessage("Player \"" + username + "\" could not be found.");

                world.rooms.basicRoomJoin(client, "battleon");
            }

            ia.put("val", params[2]);
        }

        world.sendToRoom(ia, user, room);
    }
	
}
