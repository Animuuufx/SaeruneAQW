package aqworlds.requests.events.player;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.avatars.State;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;

public class Move implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int x = Integer.parseInt(params[0]);
        int y = Integer.parseInt(params[1]);
        int speed = Integer.parseInt(params[2]);

        State state = (State) user.properties.get(Users.USER_STATE);

        if(speed >= 25) {
            state.decreaseStamina(100);
            world.users.sendUotls(user, false, false, false, false, true, false, false);
        }

        user.properties.put(Users.TX, x);
        user.properties.put(Users.TY, y);

        StringBuilder sb = new StringBuilder();

        sb.append("tx:");
        sb.append(x);
        sb.append(",ty:");
        sb.append(y);
        sb.append(",sp:");
        sb.append(speed);
        sb.append(",strFrame:");
        sb.append(user.properties.get(Users.FRAME));

        world.sendToRoomButOne(new String[]{"uotls", user.getName(), sb.toString()}, user, room);
    }
	
}
