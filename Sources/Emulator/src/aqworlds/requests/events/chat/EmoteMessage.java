//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.chat;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;

public class EmoteMessage implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        if (world.users.isMute(user)) {
            int seconds = world.users.getMuteTimeInSeconds(user);
            throw new RequestExceptionMessage(world.users.getMuteMessage((double)seconds));
        } else {
            world.sendToRoom(new String[]{"em", user.getName(), params[0]}, user, room);
        }
    }
}
