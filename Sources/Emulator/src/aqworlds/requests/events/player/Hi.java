package aqworlds.requests.events.player;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.requests.RequestExceptionModal;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;

import java.text.ParseException;

public class Hi implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage, RequestExceptionModal, ParseException {
        world.send(new String[] { "hi" }, user.getChannel());
    }

}
