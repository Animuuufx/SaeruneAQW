//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.party;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;

public class PartyCommand implements IRequest {
    
    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        if (params[0].equals("pi"))
            (new PartyInvite()).process(params, user, world, room);
        else if (params[0].equals("pk"))
            (new PartyKick()).process(params, user, world, room);
        else if (params[0].equals("pl"))
            (new PartyLeave()).process(params, user, world, room);
        else if (params[0].equals("ps"))
            (new PartySummon()).process(params, user, world, room);
        else if (params[0].equals("psa"))
            (new PartyAcceptSummon()).process(params, user, world, room);
        else if (params[0].equals("psd"))
            (new PartyDeclineSummon()).process(params, user, world, room);
        else if (params[0].equals("pp"))
            (new PartyPromote()).process(params, user, world, room);
        else if (params[0].equals("pa"))
            (new PartyAccept()).process(params, user, world, room);
        else if (params[0].equals("pd"))
            (new PartyDecline()).process(params, user, world, room);
    }
}
