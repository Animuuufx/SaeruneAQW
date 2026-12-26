package aqworlds.requests.events.pvp;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import net.sf.json.JSONObject;

public class PvpInviteReply implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
		
        JSONObject PVPQ = new JSONObject();
		
        PVPQ.put("cmd", "PVPQ");
        PVPQ.put("bitSuccess", 0);
		
        if (params[0].equals("1")) {
            Room warzoneRoom = (Room) user.properties.get(Users.ROOM_QUEUED);
            world.rooms.joinRoom(warzoneRoom, user, "Enter" + user.properties.get(Users.PVP_TEAM), "Spawn");
        }

        world.send(PVPQ, user);
    }
}
