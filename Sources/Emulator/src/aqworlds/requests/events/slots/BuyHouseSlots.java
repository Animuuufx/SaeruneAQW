//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.slots;

import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class BuyHouseSlots implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int slotsToPurchase = Integer.parseInt(params[0]);
        int houseSlots = (Integer) user.properties.get(Users.SLOTS_HOUSE) + slotsToPurchase;
        int totalCost = (slotsToPurchase * world.coreValues.get("intHouseSpacePrice").intValue());
        
		if (houseSlots > world.coreValues.get("intHouseSpaceCap").intValue())
            throw new RequestExceptionMessage("You have already purchased the maximum amount!");

        world.db.getJdbc().beginTransaction();
        try {
            int coins = world.db.getJdbc().queryForInt("SELECT Coins FROM users WHERE id = ? FOR UPDATE", user.properties.get(Users.DATABASE_ID));
            int coinsLeft = (coins - totalCost);
            if (coinsLeft >= 0) {
                
				world.db.getJdbc().run("UPDATE users SET SlotsHouse = ?, Coins = ? WHERE id = ?", houseSlots, coinsLeft, user.properties.get(Users.DATABASE_ID));
                
				user.properties.put(Users.SLOTS_HOUSE, houseSlots);
                
				JSONObject object = new JSONObject();
                object.put("cmd", "buyHouseSlots");
                object.put("iSlots", slotsToPurchase);
                object.put("bitSuccess", "1");
				
                world.send(object, user);   
            } else
				throw new RequestExceptionMessage("You don't have enough coins!");
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
            SmartFoxServer.log.severe("Error in buy bag slots transaction: " + je.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();
        }
    }
}
