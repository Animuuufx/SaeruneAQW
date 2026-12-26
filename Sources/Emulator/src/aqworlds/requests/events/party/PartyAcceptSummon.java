//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.party;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import aqworlds.utils.Settings;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.party.PartyInfo;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class PartyAcceptSummon implements IRequest {
    public PartyAcceptSummon() {
    }

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int partyId = (Integer)user.properties.get(Users.PARTY_ID);
        PartyInfo pi = world.parties.getPartyInfo(partyId);
        User client = pi.getOwnerObject();
        if (!Settings.isAllowed("bGoto", client, user)) {
            world.send(new String[]{"warning", user.getName() + " failed to be summoned."}, client);
            world.send(new String[]{"warning", "Summon failed. Please do not block goto requests."}, user);
        } else {
            world.send(new String[]{"server", user.getName() + " accepted your summon."}, client);
        }

    }
}
