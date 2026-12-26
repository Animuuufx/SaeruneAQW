//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.house;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import aqworlds.db.model.House;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class HouseSave implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        // I THINK THIS REQUEST IS USELESS LIKE YOU

        String houseInfo = params.length > 0 ? params[0] : "";

        world.db.getJdbc().run("UPDATE users SET HouseInfo = ? WHERE id = ?", houseInfo, user.properties.get(Users.DATABASE_ID));
        Room house = world.zone.getRoomByName("house-" + user.properties.get(Users.DATABASE_ID));
        
		if (house == null) return;
        House houseObj = (House) world.areas.get(house.getName());
        if (houseObj != null) houseObj.setHouseInfo(houseInfo);
    }
}
