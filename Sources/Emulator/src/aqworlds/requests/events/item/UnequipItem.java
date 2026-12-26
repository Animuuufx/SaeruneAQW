//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.item;

import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import aqworlds.world.users.Stats;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Map;

import net.sf.json.JSONObject;

public class UnequipItem implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int itemId = Integer.parseInt(params[0]);
		
        JSONObject uni = new JSONObject();
		
        Item item = world.items.get(itemId);
        String es = item.getEquipment();
		
        uni.put("cmd", "unequipItem");
        uni.put("ItemID", itemId);
        uni.put("uid", user.getUserId());
        uni.put("strES", es);
        uni.put("bUnload", true);

        if (item.getEquipment().equals("ar")) {
            throw new RequestExceptionMessage("Armors cannot be unequipped!");
        } else {
            if (item.getEquipment().equals(Item.EQUIPMENT_CLASS) || item.getEquipment().equals(Item.EQUIPMENT_CAPE) || item.getEquipment().equals(Item.EQUIPMENT_HELM) || item.getEquipment().equals(Item.EQUIPMENT_WEAPON)) {
                Stats stats = (Stats) user.properties.get(Users.STATS);
                if (item.getEquipment().equals(Item.EQUIPMENT_CLASS))
                    for (Map.Entry<String, Double> entry : stats.armor.entrySet())
                        stats.armor.put(entry.getKey(), 0.0);
                if (item.getEquipment().equals(Item.EQUIPMENT_CAPE))
                    for (Map.Entry<String, Double> entry : stats.cape.entrySet())
                        stats.cape.put(entry.getKey(), 0.0);
                if (item.getEquipment().equals(Item.EQUIPMENT_HELM))
                    for (Map.Entry<String, Double> entry : stats.helm.entrySet())
                        stats.helm.put(entry.getKey(), 0.0);
                if (item.getEquipment().equals(Item.EQUIPMENT_WEAPON))
                    for (Map.Entry<String, Double> entry : stats.weapon.entrySet())
                        stats.weapon.put(entry.getKey(), 0.0);
                world.users.sendStats(user);
            }

            JSONObject eqp = (JSONObject) user.properties.get(Users.EQUIPMENT);
            eqp.remove(es);		
			
            world.sendToRoom(uni, user, room);
            if(!item.isTemporary())
			    world.db.getJdbc().run("UPDATE users_items SET Equipped = 0 WHERE ItemID = ? AND UserID = ? AND Bank = 0", itemId, user.properties.get(Users.DATABASE_ID));
        }
	}
}
