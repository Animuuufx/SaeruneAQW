package aqworlds.requests.events.player;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import it.gotoandplay.smartfoxserver.extensions.ExtensionHelper;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class RetrieveUserData implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        ExtensionHelper helper = ExtensionHelper.instance();
        int userId = Integer.parseInt(params[0]);
		
        JSONObject data = world.users.getUserData(userId, false);
        JSONObject iud = new JSONObject();
		
        User otherUser = helper.getUserById(userId);
		
        if (otherUser == null) return;
		
        iud.put("cmd", "initUserData");
        iud.put("data", data);
        iud.put("strFrame", otherUser.properties.get(Users.FRAME));
        iud.put("strPad", otherUser.properties.get(Users.PAD));
        iud.put("uid", userId);
        world.send(iud, user);
    }
	
}
