/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.requests.events.guild;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;

/**
 *
 * @author Mystical
 */
public class GuildDeclineInvite implements IRequest {
    
	@Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        User client = world.zone.getUserByName(params[2].toLowerCase());
        if (client == null) return;
		
        JSONObject gd = new JSONObject();
        gd.put("cmd", "gd");
        gd.put("unm", user.getName());

        world.send(new String[]{"server", "You declined the invitation."}, user);
        world.send(gd, client);
    }
	
}
