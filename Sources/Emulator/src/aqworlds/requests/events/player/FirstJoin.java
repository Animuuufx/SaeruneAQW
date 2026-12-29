package aqworlds.requests.events.player;

import aqworlds.config.ConfigData;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import net.sf.json.JSONObject;

public class FirstJoin implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        sendCoreValues(user, world);

        int level = (Integer) user.properties.get(Users.LEVEL);
        boolean isStaff = world.staffManager.isStaff(user);

        String roomName = "faroff";
        String roomFrame = "Enter";
        String roomPad = "Spawn";

        if (isStaff) {
            roomName = "limbo";
        } else if (level <= 1) {
            roomName = "newbie";
        }

        SmartFoxServer.log.info("[FirstJoin] " + user.getName()
                + " selecting initial map '" + roomName
                + "' (level=" + level + ", staff=" + isStaff + ").");

        if (!world.areas.containsKey(roomName)) {
            SmartFoxServer.log.severe("[FirstJoin] Initial map '" + roomName
                    + "' is not loaded. Check the maps/areas database records.");
        }

        world.rooms.basicRoomJoin(user, roomName, roomFrame, roomPad);

        world.db.getJdbc().run("UPDATE servers SET Count = ? WHERE Name = ?",
                world.zone.getUserCount(), ConfigData.SERVER_NAME);
    }

    private void sendCoreValues(User user, World world) {
        JSONObject cvu = new JSONObject();
        JSONObject o = new JSONObject();

        if (world.coreValues == null) {
            throw new RuntimeException("CVU is null!");
        }

        o.putAll(world.coreValues);
        cvu.put("cmd", "cvu");
        cvu.put("o", o);

        world.send(cvu, user);
    }
}
