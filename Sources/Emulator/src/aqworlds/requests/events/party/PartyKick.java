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

public class PartyKick implements IRequest {
    public PartyKick() {
    }

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String username = params[1].toLowerCase();
        User client = world.zone.getUserByName(username);
        if (client == null) {
            throw new RequestExceptionMessage("Player \"" + username + "\" could not be found.");
        } else {
            int partyId = (Integer)user.properties.get(Users.PARTY_ID);
            PartyInfo pi = world.parties.getPartyInfo(partyId);
            if (!pi.isMember(client)) {
                throw new RequestExceptionMessage("That player is not in your party.");
            } else {
                JSONObject pr = new JSONObject();
                pr.put("cmd", "pr");
                pr.put("owner", pi.getOwner());
                pr.put("typ", "k");
                pr.put("unm", user.properties.get(Users.USERNAME));
                world.send(pr, pi.getChannelList());
                pi.removeMember(client);
                if (pi.getMemberCount() <= 0 && pi.getOwner().equals(user.getName())) {
                    JSONObject pc = new JSONObject();
                    pc.put("cmd", "pc");
                    world.send(pc, pi.getOwnerObject());
                    world.parties.removeParty(partyId);
                    pi.getOwnerObject().properties.put(Users.PARTY_ID, -1);
                }

            }
        }
    }
}
