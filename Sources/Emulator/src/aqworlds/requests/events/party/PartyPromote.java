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

public class PartyPromote implements IRequest {
    public PartyPromote() {
    }

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String username = params[1].toLowerCase();
        User newOwner = world.zone.getUserByName(username);
        if (newOwner == null) {
            throw new RequestExceptionMessage("Player \"" + params[1].toLowerCase() + "\" could not be found.");
        } else {
            int partyId = (Integer)user.properties.get(Users.PARTY_ID);
            PartyInfo pi = world.parties.getPartyInfo(partyId);
            if (!pi.isMember(newOwner)) {
                throw new RequestExceptionMessage("That player is not in your party.");
            } else {
                pi.setOwner(newOwner);
                JSONObject pp = new JSONObject();
                pp.put("cmd", "pp");
                pp.put("owner", newOwner.getName());
                world.send(pp, pi.getChannelList());
            }
        }
    }
}
