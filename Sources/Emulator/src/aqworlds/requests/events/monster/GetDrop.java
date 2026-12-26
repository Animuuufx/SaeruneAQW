//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.monster;

import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Map;

import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import aqworlds.db.model.Enhancement;
import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class GetDrop implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
		Map<Integer, Integer> drops = (Map<Integer, Integer>) user.properties.get(Users.DROPS);
		
        int itemId = Integer.parseInt(params[0]);
        Item item = world.items.get(itemId);
		
        if (!drops.containsKey(itemId)) {
            world.users.log(user, "Packet Edit [GetDrop]", "Attempted get undropped item: " + item.getName());
			return;
		}
		
		int bankResult = world.db.getJdbc().queryForInt("SELECT COUNT(*) FROM users_items WHERE ItemID = ? AND UserID = ? AND Bank = 1", itemId, user.properties.get(Users.DATABASE_ID));
		if(bankResult > 0) {
            world.sendModal("This item is already in your bank!", "red,medium", user);
            return;
		}

		int quantityToDrop = drops.get(itemId);

        JSONObject gd = new JSONObject();
        gd.put("cmd", "getDrop");
        gd.put("ItemID", itemId);
        gd.put("bSuccess", "0");
		
        world.db.getJdbc().beginTransaction();
        try {
            QueryResult itemResult = world.db.getJdbc().query("SELECT id FROM users_items WHERE ItemID = ? AND UserID = ? AND Bank = 0", itemId, user.properties.get(Users.DATABASE_ID));
            int charItemId;
            if (itemResult.next()) {
                charItemId = itemResult.getInt("id");
                itemResult.close();
                if (item.getStack() > 1) {
                    int quantity = world.db.getJdbc().queryForInt("SELECT Quantity FROM users_items WHERE id = ? FOR UPDATE", charItemId);
                    if (quantity < item.getStack())
                        world.db.getJdbc().run("UPDATE users_items SET Quantity = ? WHERE id = ?", (quantity + quantityToDrop), charItemId);
					else {
                        world.db.getJdbc().rollbackTransaction();
                        world.send(gd, user);
						return;
					}
                } else if (item.getStack() == 1) {
                    world.db.getJdbc().rollbackTransaction();
                    world.send(gd, user);
                    return;
                }
            } else {
                world.db.getJdbc().run("INSERT INTO users_items (UserID, ItemID, EnhID, Equipped, Quantity, Bank, DatePurchased) VALUES (?, ?, ?, '0', ?, '0', NOW())", user.properties.get(Users.DATABASE_ID), itemId, item.getEnhId(), quantityToDrop);
                charItemId = Long.valueOf(world.db.getJdbc().getLastInsertId()).intValue();
            }
            itemResult.close();
			
            if (charItemId > 0) {

                gd.put("CharItemID", charItemId);
                gd.put("bBank", false);
                gd.put("iQty", quantityToDrop);
				gd.put("bSuccess", "1");

				Enhancement enhancement = world.enhancements.get(item.getEnhId());
				if (enhancement != null) {
                    gd.put("EnhID", item.getEnhId());
                    gd.put("EnhLvl", enhancement.getLevel());
                    gd.put("EnhPatternID", enhancement.getPatternId());
                    gd.put("EnhRty", enhancement.getRarity());
                }
				
                if (!item.getReqQuests().isEmpty())
                    gd.put("showDrop", "1");

                world.send(gd, user);

                drops.remove(itemId);
            } else
				world.db.getJdbc().rollbackTransaction();
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
            SmartFoxServer.log.severe("Error in get drop transaction: " + je.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();
        }
    }
	
}