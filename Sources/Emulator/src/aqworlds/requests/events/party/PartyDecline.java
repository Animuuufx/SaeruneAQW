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

public class PartyDecline implements IRequest {
    public PartyDecline() {
    }

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int partyId = Integer.parseInt(params[1]);
        PartyInfo pi = world.parties.getPartyInfo(partyId);
        JSONObject pd = new JSONObject();
        pd.put("unm", user.properties.get(Users.USERNAME));
        pd.put("cmd", "pd");
        if (pi.getMemberCount() <= 0) {
            world.parties.removeParty(partyId);
            pi.getOwnerObject().properties.put(Users.PARTY_ID, -1);
        }

        world.send(pd, pi.getOwnerObject());
        world.send(new String[]{"server", "You have declined the invitation."}, user);
    }
}
