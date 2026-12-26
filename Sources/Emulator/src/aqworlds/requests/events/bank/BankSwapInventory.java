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

public class BankSwapInventory implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionModal {

        int userDbId = (Integer) user.properties.get(Users.DATABASE_ID);
        int itemId1 = Integer.parseInt(params[0]);
        int charItemId1 = Integer.parseInt(params[1]);
        int itemId2 = Integer.parseInt(params[2]);
        int charItemId2 = Integer.parseInt(params[3]);

        if ((world.items.get(itemId1).isTemporary()) || (world.items.get(itemId2).isTemporary())) {
            world.users.log(user, "Packet Edit [BankToInventory]", "Attempting to transfer temporary items.");
            throw new RequestExceptionModal("Cannot transfer temporary items");
        }

        if (!(world.items.get(itemId1)).isCoins()) {
            int bankCount = world.users.getBankCount(user);
            int bankSlots = (Integer) user.properties.get(Users.SLOTS_BANK);
            if (bankCount >= bankSlots) throw new RequestExceptionModal("Bank Inventory Full!");
        }

        world.db.getJdbc().beginTransaction();
        try {
            QueryResult result = world.db.getJdbc().query("SELECT ItemID, UserID, EnhID, Quantity FROM users_items WHERE id IN (?, ?) FOR UPDATE", charItemId1, charItemId2);
            int existing1 = 0;
            int existing2 = 0;
            while (result.next())
                if ((userDbId == result.getInt("UserID")) && (itemId1 == result.getInt("ItemID")))
                    existing1 = 1;
                else if ((userDbId == result.getInt("UserID")) && (itemId2 == result.getInt("ItemID")))
                    existing2 = 1;
            result.close();
            if ((existing1 != 0) && (existing2 != 0)) {
                world.db.getJdbc().run("UPDATE users_items SET Bank = 1 WHERE id = ?", charItemId1);
                world.db.getJdbc().run("UPDATE users_items SET Bank = 0 WHERE id = ?", charItemId2);
                JSONObject bsi = new JSONObject();
                bsi.put("cmd", "bankSwapInv");
                bsi.put("invItemID", itemId1);
                bsi.put("bankItemID", itemId2);
                world.send(bsi, user);
            } else {
                world.users.kick(user);
                world.users.log(user, "Packet Edit [BankSwapInventory]", "Attemping to swap items not in possession.");
            }
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
            SmartFoxServer.log.severe("Error bank swap inventory transaction: " + je.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();
        }
    }
}
