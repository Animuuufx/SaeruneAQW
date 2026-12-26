//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.bank;

import aqworlds.requests.RequestExceptionModal;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class BankToInventory implements IRequest {
    
    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionModal {
        int userDbId = (Integer) user.properties.get(Users.DATABASE_ID);
        int itemId = Integer.parseInt(params[0]);
        int charItemId = Integer.parseInt(params[1]);

        JSONObject bfi = new JSONObject();
        bfi.put("cmd", "bankToInv");
        bfi.put("bSuccess", 0);

        int inventoryCount = world.db.getJdbc().queryForInt("SELECT COUNT(*) FROM users_items LEFT JOIN items ON items.id = users_items.ItemID WHERE Equipment NOT IN ('ho','hi') AND Bank = 0 AND UserID = ? AND ItemID != ?", userDbId, itemId);

        world.db.getJdbc().beginTransaction();
        QueryResult itemInIBank = world.db.getJdbc().query("SELECT ItemID, UserID, Quantity FROM users_items WHERE id = ? AND Bank = 1 AND UserID = ?", charItemId, userDbId);
        QueryResult itemInInventory = world.db.getJdbc().query("SELECT id, ItemID, UserID, Quantity FROM users_items WHERE ItemID = ? AND Bank = 0 AND UserID = ?", itemId, userDbId);

        try {
            if (world.items.get(itemId).isTemporary()) throw new RequestExceptionModal("Item is temporary, unable to transfer to bank!");
            if (inventoryCount >= (Integer) user.properties.get(Users.SLOTS_BAG)) throw new RequestExceptionModal("Inventory Full!");
            if (!itemInIBank.next()) throw new RequestExceptionModal("Item does not exist in your bank!");

            if (itemInInventory.next()) {
                int invCharItemId = itemInInventory.getInt("id");
                int invQuantity = itemInInventory.getInt("Quantity");
                int bankQuantity = itemInIBank.getInt("Quantity");

                if ((bankQuantity + invQuantity) > world.items.get(itemId).getStack()) {
                    bfi.put("msg", "Item stack cannot be more than " + world.items.get(itemId).getStack() + "!");
                } else if (world.items.get(itemId).getEquipment().equals("ar")) {
                    bfi.put("msg", "Cannot put same class in your bank!");
                } else {
                    //updates existing inv item quantity
                    world.db.getJdbc().execute("UPDATE users_items SET Quantity = ? WHERE id = ?", bankQuantity + invQuantity, invCharItemId);

                    //delete existing bank item
                    world.db.getJdbc().execute("DELETE FROM users_items WHERE id = ?", charItemId);
                    bfi.put("bSuccess", 1);
                }
            } else {
                world.db.getJdbc().execute("UPDATE users_items SET Bank = 0 WHERE id = ?", charItemId);
                bfi.put("bSuccess", 1);
            }

            bfi.put("ItemID", itemId);
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction()) {
                world.db.getJdbc().rollbackTransaction();
            }

            world.sendModal("Error data!", "red,medium", user);

            SmartFoxServer.log.severe("Error in bank to inventory transaction: " + je.getMessage());
        } finally {
            itemInInventory.close();
            itemInIBank.close();

            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();

            world.send(bfi, user);
        }
    }
}
