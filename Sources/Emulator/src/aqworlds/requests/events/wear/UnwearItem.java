package aqworlds.requests.events.wear;

import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.requests.RequestExceptionModal;
import aqworlds.world.World;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;

public class UnwearItem implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String equipment = params[0];

        JSONObject wearEquipment = (JSONObject) user.properties.get(Users.WEAR_EQUIPMENT);
        JSONObject unwearObj = new JSONObject();

        unwearObj.put("cmd", "unwearItem");
        unwearObj.put("uid", user.getUserId());

        if(wearEquipment == null || !wearEquipment.has(equipment))
        {
            unwearObj.put("success", false);
            unwearObj.put("msg", "This item is not worn.");
            world.send(unwearObj, user);
            return;
        }

        JSONObject itemO = wearEquipment.getJSONObject(equipment);
        Item item = world.items.get(itemO.getInt("ItemID"));

        if (item == null)
        {
            unwearObj.put("success", false);
            unwearObj.put("msg", "Item does not exist!");
            world.send(unwearObj, user);
            return;
        }

        String sEs = item.getEquipment();
        String type = item.getType();
        String file = item.getFile();
        String link = item.getLink();

        JSONObject eqp = (JSONObject) user.properties.get(Users.EQUIPMENT);

        if (eqp.has(equipment))
        {
            JSONObject oldItem = eqp.getJSONObject(equipment);
            Item itemO2 = world.items.get(oldItem.getInt("ItemID"));
            sEs = itemO2.getEquipment();
            type = itemO2.getType();
            file = itemO2.getFile();
            link = itemO2.getLink();
        }

        unwearObj.put("ItemID", itemO.getInt("ItemID"));
        unwearObj.put("sES", sEs);
        unwearObj.put("sFile", file);
        unwearObj.put("sLink", link);
        unwearObj.put("sType", type);
        unwearObj.put("success", true);

        if (!eqp.has(equipment))
        {
            unwearObj.put("bRemove", false);
        }

        world.db.getJdbc().beginTransaction();
        try {
            wearEquipment.remove(equipment);
            world.db.getJdbc().run("UPDATE users_items SET Wear = 0 WHERE ItemID = ? AND UserID = ?", item.getId(), user.properties.get(Users.DATABASE_ID));

            JSONObject itemObj = Item.getItemJSON(item, null);
            itemObj.put("bWear", 0);
            world.sendToRoom(unwearObj, user, room);

            world.db.getJdbc().commitTransaction();
        } catch (JdbcException jdbcException) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
        }
    }

}
