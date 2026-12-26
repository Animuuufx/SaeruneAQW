//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.player;

import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;
import aqworlds.db.model.Hair;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class GenderSwap implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        Hair hair;
        String newGender;
		
		world.db.getJdbc().beginTransaction();
        try {
            int coins = world.db.getJdbc().queryForInt("SELECT Coins FROM users WHERE id = ? FOR UPDATE", user.properties.get(Users.DATABASE_ID));
            int deltaCoins = coins - 1000;
            if (deltaCoins > 0) {
                String gender = (String) user.properties.get(Users.GENDER);

                if (gender.equals("M")) {
                    hair = world.hairs.get(1);
                    newGender = "F";
                } else {
                    hair = world.hairs.get(2);
                    newGender = "M";
                }

                world.db.getJdbc().run("UPDATE users SET Gender = ?, Coins = ?, HairID = ? WHERE id = ?", newGender, deltaCoins, hair.getId(), user.properties.get(Users.DATABASE_ID));
                
                user.properties.put(Users.GENDER, newGender);
                user.properties.put(Users.HAIR_ID, hair.getId());
				
                JSONObject genderSwap = new JSONObject();
                genderSwap.put("uid", user.getUserId());
                genderSwap.put("strHairFilename", hair.getFile());
                genderSwap.put("cmd", "genderSwap");
                genderSwap.put("bitSuccess", 1);
                genderSwap.put("HairID", hair.getId());
                genderSwap.put("strHairName", hair.getName());
                genderSwap.put("gender", newGender);
                genderSwap.put("intCoins", 1000);
				
                world.sendToRoom(genderSwap, user, room);
			} else {
                world.db.getJdbc().rollbackTransaction();
                throw new RequestExceptionMessage("You don't have enough coins!");
			}
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
            SmartFoxServer.log.severe("Error in gender swap transaction: " + je.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();
        }

    }
}
