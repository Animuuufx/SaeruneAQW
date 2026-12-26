package aqworlds.requests.events.wear;

import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.requests.events.player.ChangeArmorColor;
import aqworlds.requests.events.player.ChangeColor;
import aqworlds.world.World;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;

public class WearLoadOut implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String name = params[1];
        int keepColor = Integer.parseInt(params[2]);

        JSONObject wearObj = new JSONObject();
        JSONObject costumeObj = new JSONObject();

        wearObj.put("cmd", "wearLoadout");
        wearObj.put("uid", user.getUserId());
        wearObj.put("success", true);

        QueryResult outfit = world.db.getJdbc().query("SELECT * FROM users_outfits WHERE Name = ? AND UserID = ?", name, user.properties.get(Users.DATABASE_ID));

        if (!outfit.next()) {
            wearObj.put("success", false);
            wearObj.put("msg", "Error wear loadout!");
            world.send(wearObj, user);
            return;
        }

        String[] equipments = outfit.getString("Equipments").split(",");
        String colorAccessory = outfit.getString("ColorAccessory");
        String colorBase = outfit.getString("ColorAccessory");
        String colorTrim = outfit.getString("ColorTrim");
        String colorHair = outfit.getString("ColorHair");
        String colorSkin = outfit.getString("ColorSkin");
        String colorEye = outfit.getString("ColorEye");

        outfit.close();

        for (String equipment : equipments) {
            int itemId = Integer.parseInt(equipment);
            Item item = world.items.getOrDefault(itemId, null);

            if (item == null || item.getEquipment().equals("ar")) continue;

            JSONObject itemObj = new JSONObject();

            itemObj.put("ItemID", itemId);
            itemObj.put("sFile", item.getFile());
            itemObj.put("sLink", item.getLink());
            itemObj.put("iRty", item.getRarity());
            itemObj.put("sType", item.getType());

            costumeObj.put(item.getEquipment(), itemObj);
        }

        wearObj.put("costume", costumeObj);

        world.sendToRoom(wearObj, user, room);

        if (keepColor == 1) {
            new ChangeColor().process(new String[] { colorSkin, colorHair, colorEye, String.valueOf(user.properties.get(Users.HAIR_ID)) }, user, world, room);
            new ChangeArmorColor().process(new String[] { colorBase, colorTrim, colorAccessory }, user, world, room);
        }
    }

}
