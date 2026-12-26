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

public class BankFromInventory implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionModal {
        int userDbId = (Integer)user.properties.get(Users.DATABASE_ID);
        int itemId = Integer.parseInt(params[0]);
        int charItemId = Integer.parseInt(params[1]);
        int bankCount = 0;
        boolean isNormalItem = !world.items.get(itemId).isCoins();
		
		JSONObject bfi = new JSONObject();
        bfi.put("cmd", "bankFromInv");
        bfi.put("bSuccess", 0);
		
        if (isNormalItem) {
            QueryResult bankResult = world.db.getJdbc().query("SELECT ItemID FROM users_items WHERE Bank = 1 AND UserID = ? AND ItemID != ?", user.properties.get(Users.DATABASE_ID), itemId);
            while (bankResult.next()) {
                int checkBankItem= bankResult.getInt("ItemID");
                if (world.items.get(checkBankItem).isCoins()) continue;
                ++bankCount;
            }
            bankResult.close();
        }

        world.db.getJdbc().beginTransaction();

        QueryResult itemInInventory = world.db.getJdbc().query("SELECT ItemID, UserID, Quantity FROM users_items WHERE id = ? AND Bank = 0 AND UserID = ?", charItemId, userDbId);
        QueryResult itemInIBank = world.db.getJdbc().query("SELECT id, ItemID, UserID, Quantity FROM users_items WHERE ItemID = ? AND Bank = 1 AND UserID = ?", itemId, userDbId);

        try {
            if (world.items.get(itemId).isTemporary()) throw new RequestExceptionModal("Item is temporary, unable to transfer to bank!");
            if (bankCount >= (Integer) user.properties.get(Users.SLOTS_BANK) && isNormalItem) throw new RequestExceptionModal("Bank Inventory Full!");
            if (!itemInInventory.next()) throw new RequestExceptionModal("You do not own this item!");

            if (userDbId == itemInInventory.getInt("UserID") && itemId == itemInInventory.getInt("ItemID")) {
                //check if item exists in bank already
                if (itemInIBank.next()) {
                    int bankCharItemId = itemInIBank.getInt("id");
                    int bankQuantity = itemInIBank.getInt("Quantity");
                    int invQuantity = itemInInventory.getInt("Quantity");

                    if ((bankQuantity + invQuantity) > world.items.get(itemId).getStack()) throw new RequestExceptionModal("Item stack cannot be more than " + world.items.get(itemId).getStack() + "!");
                    else if (world.items.get(itemId).getEquipment().equals("ar"))  throw new RequestExceptionModal("Cannot put same class in your bank!");

                    //updates existing bank item quantity
                    world.db.getJdbc().execute("UPDATE users_items SET Quantity = ? WHERE id = ?", bankQuantity + invQuantity, bankCharItemId);

                    //delete existing inventory item
                    world.db.getJdbc().execute("DELETE FROM users_items WHERE id = ?", charItemId);
                    bfi.put("bSuccess", 1);
                } else {
                    world.db.getJdbc().execute("UPDATE users_items SET Bank = 1 WHERE id = ?", charItemId);
                    bfi.put("bSuccess", 1);
                }

                bfi.put("ItemID", itemId);
            }
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();

            SmartFoxServer.log.severe("Error in bank from inventory transaction: " + je.getMessage());
        } finally {
            itemInInventory.close();
            itemInIBank.close();

            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();

            world.send(bfi, user);
        }
    }
}






