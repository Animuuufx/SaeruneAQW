//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.party;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.party.PartyInfo;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class PartyLeave implements IRequest {
    public PartyLeave() {
    }

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int partyId = (Integer)user.properties.get(Users.PARTY_ID);
        if (partyId <= 0) {
            throw new RequestExceptionMessage("You are not in a party.");
        } else {
            PartyInfo pi = world.parties.getPartyInfo(partyId);
            if (pi.getOwner().equals(user.properties.get(Users.USERNAME))) {
                pi.setOwner(pi.getNextOwner());
            }

            pi.removeMember(user);
            JSONObject pr = new JSONObject();
            pr.put("cmd", "pr");
            pr.put("owner", pi.getOwner());
            pr.put("typ", "l");
            pr.put("unm", user.properties.get(Users.USERNAME));
            world.send(pr, pi.getChannelListButOne(user));
            world.send(pr, user);
            if (pi.getMemberCount() <= 0) {
                JSONObject pc = new JSONObject();
                pc.put("cmd", "pc");
                world.send(pc, pi.getOwnerObject());
                world.parties.removeParty(partyId);
                pi.getOwnerObject().properties.put(Users.PARTY_ID, -1);
            }

        }
    }
}
