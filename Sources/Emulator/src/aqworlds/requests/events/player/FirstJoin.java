//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.player;

import aqworlds.config.ConfigData;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import net.sf.json.JSONObject;

public class FirstJoin implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
		
        sendCoreValues(user, world);
		
		int access = (Integer) user.properties.get(Users.ACCESS);
		int level = (Integer) user.properties.get(Users.LEVEL);
			
        String roomName = "faroff";
        String roomFrame = "Enter";
        String roomPad = "Spawn";

        if (level <= 1 && access <= 30) {
            roomName = "newbie";
            roomFrame = "Enter";
            roomPad = "Spawn";
        } else if (access >= 40) {
            roomName = "limbo";
            roomFrame = "Enter";
            roomPad = "Spawn";
        }

        world.rooms.basicRoomJoin(user, roomName, roomFrame, roomPad);
			
        world.db.getJdbc().run("UPDATE servers SET Count = ? WHERE Name = ?", world.zone.getUserCount(), ConfigData.SERVER_NAME);
    }

    private void sendCoreValues(User user, World world) {
        JSONObject cvu = new JSONObject();
        JSONObject o = new JSONObject();

        if (world.coreValues == null) throw new RuntimeException("CVU is null!");

        o.putAll(world.coreValues);

        cvu.put("cmd", "cvu");
        cvu.put("o", o);

        world.send(cvu, user);
    }
}
