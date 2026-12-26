//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.player;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class IsModerator implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        User target = world.zone.getUserByName(params[0].toLowerCase());
        if (target != null) {
            JSONObject isModerator = new JSONObject();
            isModerator.put("cmd", "isModerator");
            isModerator.put("val", target.isAdmin() || target.isModerator());
            isModerator.put("unm", target.properties.get(Users.USERNAME));
            world.send(isModerator, user);
        }

    }
}
