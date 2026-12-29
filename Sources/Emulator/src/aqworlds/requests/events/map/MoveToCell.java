//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.map;

import aqworlds.world.avatars.State;
import aqworlds.db.model.Area;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import net.sf.json.JSONObject;

public class MoveToCell implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String frame = params[0];
        String pad = params[1];
		
        user.properties.put(Users.FRAME, frame);
        user.properties.put(Users.PAD, pad);
        user.properties.put(Users.TX, 0);
        user.properties.put(Users.TY, 0);
		
		State state = (State) user.properties.get(Users.USER_STATE);
		
        if (!state.isNeutral()) {
            world.users.regen(user);
			
            JSONObject ct = new JSONObject();
            JSONObject p = new JSONObject();
            JSONObject pInfo = new JSONObject();

            p.put(user.getName(), state.getData());

            ct.put("cmd", "ct");
            ct.put("p", p);

            world.sendToRoom(ct, user, room);
        }

        StringBuilder sb = new StringBuilder();

        sb.append("strPad:");
        sb.append(user.properties.get(Users.PAD));
        sb.append(",tx:");
        sb.append(user.properties.get(Users.TX));
        sb.append(",strFrame:");
        sb.append(user.properties.get(Users.FRAME));
        sb.append(",ty:");
        sb.append(user.properties.get(Users.TX));
        world.sendToRoomButOne(new String[]{"uotls", user.getName(), sb.toString()}, user, room);

        Area area = world.areas.get(room.getName().split("-")[0]);
        if (world.staffManager.hasPermission(user, "staff.debug.room_frame")) world.send(new String[]{"server", "Room Frame: " + user.properties.put("frame", frame)}, user);
        if (area != null) user.properties.put(Users.LAST_AREA, room.getName().split("-")[0] + "|" + frame + "|" + pad);
    }
}