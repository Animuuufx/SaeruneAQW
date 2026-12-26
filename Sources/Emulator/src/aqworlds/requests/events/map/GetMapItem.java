//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.map;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import aqworlds.db.model.Area;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;

public class GetMapItem implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        Area area = world.areas.get(room.getName().split("-")[0]);
        int itemId = Integer.parseInt(params[0]);
        if (!area.items.isEmpty() && area.items.contains(itemId))
            world.users.dropItem(user, itemId);
    }
}