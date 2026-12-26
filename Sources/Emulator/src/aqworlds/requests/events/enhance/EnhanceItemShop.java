//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.enhance;

import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import aqworlds.db.model.Enhancement;
import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class EnhanceItemShop implements IRequest {
    
    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        JSONObject eis = new JSONObject();
		
        int userItemId = Integer.parseInt(params[0]);
        int enhancementItemId = Integer.parseInt(params[1]);
		
        Item item = world.items.get(enhancementItemId);
        Enhancement enhance = world.enhancements.get(item.getEnhId());
		
        if (!item.requirements.isEmpty()) {
            world.users.kick(user);
            world.users.log(user, "Packet Edit [EnhanceItemShop]", "Trying to use an enhancement that can only be use locally.");
            return;
		}
		
        world.db.getJdbc().beginTransaction();
        try {
            QueryResult result = world.db.getJdbc().query("SELECT Gold, Coins FROM users WHERE id = ? FOR UPDATE", user.properties.get(Users.DATABASE_ID));
            
			if (result.next()) {
                int userGold = result.getInt("Gold");
                int userCoins = result.getInt("Coins");
                result.close();
				
                int cost = item.getCost();

                if (item.isCoins() && (cost <= userCoins)) {
                    int deltaCoins = (userCoins - item.getCost());
                    world.db.getJdbc().run("UPDATE users SET Coins = ? WHERE id=?", deltaCoins, user.properties.get(Users.DATABASE_ID));
                } else if (cost <= userGold) {
                    int deltaGold = (userGold - item.getCost());
                    world.db.getJdbc().run("UPDATE users SET Gold = ? WHERE id=?", deltaGold, user.properties.get(Users.DATABASE_ID));
				} else {
                    world.db.getJdbc().rollbackTransaction();
                    world.users.log(user, "Packet Edit [EnhanceItemShop]", "Sent an enhancement request while lacking funds.");
                    return;
                }
            }
            result.close();
			
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
            SmartFoxServer.log.severe("Error in enhance item transaction: " + je.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();
        }

        eis.put("EnhName", enhance.getName());
        eis.put("EnhPID", enhance.getPatternId());
        eis.put("EnhRng", item.getRange());
        eis.put("EnhRty", enhance.getRarity());
        eis.put("iCost", item.getCost());
        eis.put("bSuccess", 1);
        eis.put("EnhDPS", enhance.getDPS());
        eis.put("EnhLvl", enhance.getLevel());
        eis.put("EnhID", enhancementItemId);
        eis.put("cmd", "enhanceItemShop");
        eis.put("ItemID", userItemId);
		
        world.db.getJdbc().run("UPDATE users_items SET EnhID = ? WHERE ItemID = ? AND UserID = ?", item.getEnhId(), userItemId, user.properties.get(Users.DATABASE_ID));
        world.send(eis, user);
		
        JSONObject eqp = (JSONObject) user.properties.get(Users.EQUIPMENT);
        for (Object obj : eqp.values()) {
            JSONObject equip = (JSONObject) obj;
            if (equip.getInt("ItemID") == userItemId) {
                world.users.sendStats(user);
                break;
            }
        }

        if (item.getEquipment().equals("ar") || item.getEquipment().equals("ba") || item.getEquipment().equals("he") || item.getEquipment().equals("Weapon")) {
            world.users.updateStats(user, enhance, item.getEquipment());
            world.users.sendStats(user);
        }
    }
}

