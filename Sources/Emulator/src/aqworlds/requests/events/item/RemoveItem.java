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
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import java.util.Iterator;

public class RemoveItem implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int userId = (Integer)user.properties.get(Users.DATABASE_ID);
        int itemId = Integer.parseInt(params[0]);
        int charItemId = Integer.parseInt(params[1]);
        int quantityToRemove = params.length > 2 ? Integer.parseInt(params[2]) : 1;
		
		JSONObject eqp = (JSONObject)user.properties.get(Users.EQUIPMENT);
        Item item = (Item)world.items.get(itemId);
		
        if (quantityToRemove < 1) {
            world.users.log(user, "Packet Edit [RemoveItem]", "Quantity should not be lesser than 1");
        } else {
			
            Iterator equipments = eqp.values().iterator();
            JSONObject equip;
            do {
                if (!equipments.hasNext()) {
                    QueryResult itemResult = world.db.getJdbc().query("SELECT Quantity, UserID, ItemID FROM users_items WHERE id = ?", charItemId);
                    if (itemResult.next()) {
                        int quantity = itemResult.getInt("Quantity");
                        int userDbId = itemResult.getInt("UserID");
                        int itemDbId = itemResult.getInt("ItemID");
                        itemResult.close();
                        if (userDbId == userId && itemDbId == itemId) {
                            if (item.getStack() > 1) {
                                int quantityLeft = quantity - quantityToRemove;
                                if (quantityLeft > 0) {
                                    world.db.getJdbc().run("UPDATE users_items SET Quantity = ? WHERE id = ?", quantityLeft, charItemId);
                                } else {
                                    world.db.getJdbc().run("DELETE FROM users_items WHERE id = ?", charItemId);
                                }
                            } else {
                                world.db.getJdbc().run("DELETE FROM users_items WHERE id = ?", charItemId);
                            }

                            JSONObject delete = new JSONObject();
                            delete.put("cmd", "removeItem");
                            delete.put("bitSuccess", 1);
                            delete.put("CharItemID", charItemId);
                            if (quantityToRemove > 1) {
                                delete.put("iQty", quantityToRemove);
                            }

                            world.send(delete, user);
                        }
                    }

                    itemResult.close();
					return;
                }

                Object obj = equipments.next();
                equip = (JSONObject) obj;
            } while(equip.getInt("ItemID") != item.getId());
			
			world.users.log(user, "Packet Edit [RemoveItem]", "Attempted to remove an equipped item.");
        }

    }
}









