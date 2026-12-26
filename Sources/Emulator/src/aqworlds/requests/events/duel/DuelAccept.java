//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.duel;

import aqworlds.db.model.Area;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.rooms.Rooms;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import it.gotoandplay.smartfoxserver.extensions.ExtensionHelper;
import java.util.Set;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

public class DuelAccept implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        User client = world.zone.getUserByName(params[0].toLowerCase());

        if (client == null) throw new RequestExceptionMessage("Player \"" + params[0].toLowerCase() + "\" could not be found.");

		Set<Integer> userRequestedDuel = (Set<Integer>) user.properties.get(Users.REQUESTED_DUEL);

        Area area = world.areas.get(room.getName().split("-")[0]);
        if (area.isPvP()) throw new RequestExceptionMessage("Unable to accept PvP on a PvP battlefield area.");
        Room clientRoom = world.zone.getRoom(client.getRoom());
        Area clientArea = world.areas.get(clientRoom.getName().split("-")[0]);
        if (clientArea.isPvP()) throw new RequestExceptionMessage("Unable to start PvP, " + client.properties.get(Users.USERNAME) + " is busy.");

        if (userRequestedDuel.contains(client.getUserId())) {
			
            userRequestedDuel.remove(client.getUserId());
			
            String roomNumber = "deadlock-" + (World.RANDOM).nextInt(99999);
            Room newRoom = world.rooms.createRoom(roomNumber);
			
            JSONObject b = new JSONObject();
            b.put("id", user.getUserId());
            b.put("sName", user.properties.get(Users.USERNAME));
            newRoom.properties.put(Rooms.BLUE_TEAM_NAME, user.properties.get(Users.USERNAME));
			
            JSONObject r = new JSONObject();
            r.put("id", client.getUserId());
            r.put("sName", client.properties.get(Users.USERNAME));
            newRoom.properties.put(Rooms.RED_TEAM_NAME, client.properties.get(Users.USERNAME));
			
            JSONArray PVPFactions = new JSONArray();
            PVPFactions.add(b);
            PVPFactions.add(r);
            newRoom.properties.put(Rooms.PVP_FACTIONS, PVPFactions);
			
            user.properties.put(Users.PVP_TEAM, 0);
            client.properties.put(Users.PVP_TEAM, 1);
            world.rooms.joinRoom(newRoom, user, "Enter0", "Spawn");
            world.rooms.joinRoom(newRoom, client, "Enter1", "Spawn");
			
            JSONObject duelEx = new JSONObject();
            duelEx.put("cmd", "DuelEX");
            for (int userId : userRequestedDuel) {
                User challenger = ExtensionHelper.instance().getUserById(userId);
                world.send(duelEx, challenger);
            }
        } else {
            world.users.kick(user);
            world.users.log(user, "Packet Edit [DuelAccept]", "Force duel accept.");
        }
    }
	
}