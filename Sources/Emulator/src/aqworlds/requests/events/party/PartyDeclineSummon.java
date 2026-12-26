//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.party;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;

public class PartyDeclineSummon implements IRequest {
    public PartyDeclineSummon() {
    }

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        User client = world.zone.getUserByName(params[1].toLowerCase());
        if (client != null) {
            world.send(new String[]{"server", client.getName() + " declined your summon."}, client);
        }

    }
}
