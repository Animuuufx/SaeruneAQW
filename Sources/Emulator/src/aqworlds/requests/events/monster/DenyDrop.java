/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.requests.events.monster;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Map;

import net.sf.json.JSONObject;

/**
 *
 * @author Mystical
 */
public class DenyDrop implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        Map<Integer, Integer> drops = (Map<Integer, Integer>) user.properties.get(Users.DROPS);

        int itemId = Integer.parseInt(params[0]);

        JSONObject gd = new JSONObject();
        gd.put("cmd", "denyDrop");
        gd.put("ItemID", itemId);
        gd.put("bSuccess", "1");
        world.send(gd, user);

        drops.remove(itemId);
    }

}
