package aqworlds.requests.events.quest;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import net.sf.json.JSONObject;

import java.util.Set;

public class AcceptQuest implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
		Set<Integer> quests = (Set<Integer>) user.properties.get(Users.QUESTS);
        int questId = Integer.parseInt(params[0]);
        quests.add(questId);

        JSONObject aq = new JSONObject();
        aq.put("cmd", "acceptQuest");
        aq.put("bSuccess", 1);
        world.send(aq, user);
    }
}
