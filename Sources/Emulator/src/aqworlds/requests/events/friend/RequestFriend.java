//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.friend;

import aqworlds.utils.Settings;
import aqworlds.world.avatars.State;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Set;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

public class RequestFriend implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String username = params[0].toLowerCase();
        User client = world.zone.getUserByName(username);
        
		if (client == null) throw new RequestExceptionMessage("Player \"" + username + "\" could not be found.");
        if (!Settings.isAllowed("bFriend", user, client)) throw new RequestExceptionMessage(client.getName() + " is not accepting friend requests.");
        if (((State) client.properties.get(Users.USER_STATE)).onCombat()) throw new RequestExceptionMessage(client.getName() + " is currently busy.");

        Set<Integer> requestedFriends = (Set<Integer>) client.properties.get(Users.REQUESTED_FRIEND);
        requestedFriends.add(user.getUserId());
		
		JSONArray friends = world.users.getFriends(user);
		
        for (Object o : friends) {
            JSONObject friend = (JSONObject) o;
            if (friend.containsValue(client.properties.get(Users.USERNAME)))
                throw new RequestExceptionMessage(client.getName() + " was already added to your friends list.");
        }

        JSONObject friendRequest = new JSONObject();
        friendRequest.put("cmd", "requestFriend");
        friendRequest.put("unm", user.properties.get(Users.USERNAME));
			
        world.send(friendRequest, client);
        world.send(new String[]{"server", "You have requested " + client.getName() + " to be friends."}, user);

    }
}