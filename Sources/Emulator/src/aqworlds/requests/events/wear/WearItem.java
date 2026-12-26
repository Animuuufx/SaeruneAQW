package aqworlds.requests.events.wear;

import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionModal;
import aqworlds.world.World;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;

import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashSet;
import java.util.List;

public class WearItem implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionModal {
        int itemId = Integer.parseInt(params[0]);
        Item item = world.items.get(itemId);

        if (item == null) return;

        JSONObject wearObj = new JSONObject();

        wearObj.put("cmd", "wearItem");
        wearObj.put("uid", user.getUserId());

        List<String> wearableSlots = Arrays.asList("Weapon", "co", "he", "ba");

        if (!wearableSlots.contains(item.getEquipment()))
        {
            wearObj.put("msg", "Cannot wear this item!");
            wearObj.put("success", false);
            world.send(wearObj, user);
            return;
        }

        wearObj.put("ItemID", itemId);
        wearObj.put("sES", item.getEquipment());
        wearObj.put("sFile", item.getFile());
        wearObj.put("sLink", item.getLink());
        wearObj.put("sType", item.getType());
        wearObj.put("success", true);

        world.db.getJdbc().beginTransaction();
        try {
            JSONObject wearEquipments = (JSONObject) user.properties.get(Users.WEAR_EQUIPMENT);

            if (wearEquipments.has(item.getEquipment())) {
                JSONObject oldItem = wearEquipments.getJSONObject(item.getEquipment());
                int oldItemId = oldItem.getInt("ItemID");
                world.db.getJdbc().run("UPDATE users_items SET Wear = 0 WHERE ItemID = ? AND UserID = ?", oldItemId, user.properties.get(Users.DATABASE_ID));
            }

            world.db.getJdbc().run("UPDATE users_items SET Wear = 1 WHERE ItemID = ? AND UserID = ?", itemId, user.properties.get(Users.DATABASE_ID));

            JSONObject itemO = Item.getItemJSON(item, null);
            itemO.put("bWear", 1);

            wearEquipments.put(item.getEquipment(), new JSONObject().accumulate("ItemID", itemId).accumulate("sFile", item.getFile()).accumulate("sLink", item.getLink()).accumulate("sType", item.getType()));

            world.sendToRoom(wearObj, user, room);

            world.db.getJdbc().commitTransaction();
        } catch (JdbcException jdbcException) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
        }
    }

}
