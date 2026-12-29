//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.duel;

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

import static java.lang.Integer.parseInt;

public class DuelInvite implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String username = params[0].toLowerCase();
		
        User client = world.zone.getUserByName(username);
        Room clientRoom = world.zone.getRoom(client.getRoom());
        Area area = world.areas.get(room.getName().split("-")[0]);
        Area clientArea = world.areas.get(clientRoom.getName().split("-")[0]);

        if (client == null) throw new RequestExceptionMessage("Player \"" + username + "\" could not be found.");
        if (client.equals(user)) throw new RequestExceptionMessage("You cannot challenge yourself to a duel!");
        if (!Settings.isAllowed("bDuel", user, client)) throw new RequestExceptionMessage("Player \"" + username + "\" is not accepting duel invites.");
		if (((State) client.properties.get(Users.USER_STATE)).onCombat()) throw new RequestExceptionMessage(client.getName() + " is currently busy.");
        if (area != null && area.isPvP()) throw new RequestExceptionMessage("Cannot initiate duel while in battlefield.");
        if (clientArea != null && clientArea.isPvP()) throw new RequestExceptionMessage(client.getName() + " is currently busy.");

		if ((user.getIpAddress().equals(client.getIpAddress())) && !world.staffManager.hasPermission(user, "staff.duel.same_ip_bypass")) throw new RequestExceptionMessage("You cannot challenge someone on your network to a duel.");

		Set<Integer> requestedDuel = (Set<Integer>) client.properties.get(Users.REQUESTED_DUEL);
        requestedDuel.add(user.getUserId());
				
        JSONObject di = new JSONObject();
        di.put("owner", user.getName());
        di.put("cmd", "di");		
        world.send(di, client);
        world.send(new String[]{"server", "You have challenged " + username + " to a duel."}, user);
    }
}