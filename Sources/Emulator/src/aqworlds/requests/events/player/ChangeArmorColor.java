//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.player;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;
import aqworlds.world.World;

public class ChangeArmorColor implements IRequest {

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int base = Integer.parseInt(params[0]);
        int trim = Integer.parseInt(params[1]);
        int accessory = Integer.parseInt(params[2]);

        try {
            world.db.getJdbc().run("UPDATE users SET ColorBase = ?, ColorAccessory = ?, ColorTrim = ? WHERE id = ?", Integer.toHexString(base & 16777215).toUpperCase(), Integer.toHexString(accessory & 16777215).toUpperCase(), Integer.toHexString(trim & 16777215).toUpperCase(), user.properties.get("dbId"));

            JSONObject cac = new JSONObject();
            cac.put("uid", user.getUserId());
            cac.put("cmd", "changeArmorColor");
            cac.put("intColorBase", base);
            cac.put("intColorTrim", trim);
            cac.put("intColorAccessory", accessory);
            world.sendToRoomButOne(cac, user, room);

            user.properties.put(Users.COLOR_TRIM, trim);
            user.properties.put(Users.COLOR_BASE, base);
            user.properties.put(Users.COLOR_ACCESSORY, accessory);
        } catch (JdbcException jdbcException) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();

            throw new RequestExceptionMessage("Error Change armor color!");
        }
    }

}
