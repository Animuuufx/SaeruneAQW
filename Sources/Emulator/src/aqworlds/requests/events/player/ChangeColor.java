//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.player;

import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;
import aqworlds.db.model.Hair;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;

public class ChangeColor implements IRequest {
    public ChangeColor() {
    }

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        JSONObject cc = new JSONObject();
        int skinColor = Integer.parseInt(params[0]);
        int hairColor = Integer.parseInt(params[1]);
        int eyeColor = Integer.parseInt(params[2]);
        int hairId = Integer.parseInt(params[3]);
        Hair hair = world.hairs.get(hairId);

        world.db.getJdbc().beginTransaction();

        try {
            world.db.getJdbc().run("UPDATE users SET ColorSkin = ?, ColorHair = ?, ColorEye = ?, HairID = ? WHERE id = ?", Integer.toHexString(skinColor & 16777215).toUpperCase(), Integer.toHexString(hairColor & 16777215).toUpperCase(), Integer.toHexString(eyeColor & 16777215).toUpperCase(), hairId, user.properties.get("dbId"));
            cc.put("uid", user.getUserId());
            cc.put("cmd", "changeColor");
            cc.put("HairID", hairId);
            cc.put("strHairName", hair.getName());
            cc.put("strHairFilename", hair.getFile());
            cc.put("intColorSkin", skinColor);
            cc.put("intColorHair", hairColor);
            cc.put("intColorEye", eyeColor);
            world.sendToRoomButOne(cc, user, room);

            user.properties.put(Users.HAIR_ID, hairId);
            user.properties.put(Users.COLOR_HAIR, hairColor);
            user.properties.put(Users.COLOR_SKIN, skinColor);
            user.properties.put(Users.COLOR_EYE, eyeColor);

            world.db.getJdbc().commitTransaction();
        } catch (JdbcException e) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().beginTransaction();

            throw new RequestExceptionMessage("Error Change Color!");
        }
    }
}
