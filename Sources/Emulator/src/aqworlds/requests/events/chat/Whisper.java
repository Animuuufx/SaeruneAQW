//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.chat;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import org.apache.commons.lang3.StringUtils;
import aqworlds.utils.Settings;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class Whisper implements IRequest {
    
    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        if ((Integer) user.properties.get(Users.PERMAMUTE_FLAG) > 0) {
            throw new RequestExceptionMessage("You are muted! Chat privileges have been permanently revoked.");
        } else if (world.users.isMute(user)) {
            int time = world.users.getMuteTimeInSeconds(user);
            throw new RequestExceptionMessage(world.users.getMuteMessage(time));
        } else {
            String access = params[0];
            String toUser = params[1].toLowerCase();
			
            User client = world.zone.getUserByName(toUser);
            if (client == null) {
                throw new RequestExceptionMessage("Player \"" + toUser + "\" could not be found.");
            } else if (!Settings.isAllowed(Settings.WHISPER, user, client)) {
                throw new RequestExceptionMessage("Player " + client.getName() + " is not accepting PMs at this time.");
            } else if (client == user) {
                throw new RequestExceptionMessage("The fuck are you? Lonely?");
            } else {
                access = StringUtils.replaceEach(access, new String[]{"#038:", "&", "\"", "<", ">"}, new String[]{"&", "&amp;", "&quot;", "&lt;", "&gt;"});
                String[] msg = new String[]{"whisper", access, user.getName(), toUser, "0"};
                world.send(msg, user);
                world.send(msg, client);
                world.applyFloodFilter(user, access);
            }
        }
    }
}
























