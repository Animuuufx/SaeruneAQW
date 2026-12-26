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
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class PartySummon implements IRequest {
    public PartySummon() {
    }

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        User client = world.zone.getUserByName(params[1].toLowerCase());
        if (client == null) {
            throw new RequestExceptionMessage("Player \"" + params[1].toLowerCase() + "\" could not be found.");
        } else {
            int partyId = (Integer)user.properties.get(Users.PARTY_ID);
            int clientPID = (Integer)client.properties.get(Users.PARTY_ID);
            if (partyId < 0) {
                throw new RequestExceptionMessage("You are not in a party!");
            } else if (partyId != clientPID) {
                throw new RequestExceptionMessage("The user you are trying to summon is not in your party.");
            } else {
                JSONObject pd = new JSONObject();
                pd.put("unm", user.properties.get(Users.USERNAME));
                pd.put("cmd", "ps");
                world.send(pd, client);
                world.send(new String[]{"server", "You attempt to summon " + client.getName() + " to you."}, user);
            }
        }
    }
}
