package aqworlds.requests.events.loadouts;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;

import java.util.ArrayList;

public class AddLoadOut implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String name = params[0];
        JSONObject data = JSONObject.fromObject(params[1]);
        JSONObject colors = (JSONObject) data.get("colors");

        System.out.println(colors);

        JSONObject o = new JSONObject();
        o.put("cmd", "addLoadout");
        o.put("success", true);

        world.db.getJdbc().beginTransaction();
        try {
            String equipment = getEquipment(data);
            String colorAccessory = colors.getString("accessory");
            String colorBase = colors.getString("base");
            String colorTrim = colors.getString("trim");
            String colorHair = colors.getString("hair");
            String colorSkin = colors.getString("skin");
            String colorEye = colors.getString("eye");

            if (params.length == 2) {
                world.db.getJdbc().execute("INSERT INTO users_outfits (Name, UserID, Equipments, ColorAccessory, ColorBase, ColorTrim, ColorHair, ColorSkin, ColorEye) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)", name, user.properties.get(Users.DATABASE_ID), equipment, colorAccessory, colorBase, colorTrim, colorHair, colorSkin, colorEye);
            } else if (params.length == 3) {
                String originalName = params[2];
                world.db.getJdbc().execute("UPDATE users_outfits SET Name = ?, Equipments = ?, ColorAccessory = ?, ColorBase = ?, ColorTrim = ?, ColorHair = ?, ColorSkin = ?, ColorEye = ? WHERE Name = ? AND UserID = ?", name, equipment, colorAccessory, colorBase, colorTrim, colorHair, colorSkin, colorEye, originalName, user.properties.get(Users.DATABASE_ID));
            } else {
                world.users.kick(user);
            }

            world.db.getJdbc().commitTransaction();
        } catch (JdbcException jdbcException) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();

            o.put("success" , false);
        }

        world.send(o, user);
    }

    private String getEquipment(JSONObject data) {
        ArrayList<String> equipments = new ArrayList<>();

        for (String equipment : new String[] { "ar", "co", "he", "ba", "Weapon" }) {
            if (!data.has(equipment)) continue;

            equipments.add(String.valueOf(data.get(equipment)));
        }

        return String.join(",", equipments);
    }

}
