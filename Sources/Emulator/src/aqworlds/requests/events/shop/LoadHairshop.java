//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.shop;

import aqworlds.db.model.Hair;
import aqworlds.db.model.Hairshop;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Set;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

public class LoadHairshop implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int shopId = Integer.parseInt(params[0]);
		
        JSONObject hairshop = new JSONObject();
        JSONArray arrHairs = new JSONArray();
		
        if(!world.hairshops.containsKey(shopId)) return;
        Hairshop hairshopObj = world.hairshops.get(shopId);
        

        Set<Integer> shopItems = hairshopObj.getShopItems((String) user.properties.get(Users.GENDER));
        for (int hairId : shopItems) {
            Hair hairObj = world.hairs.get(hairId);
            if (hairObj != null) {
                JSONObject hair = new JSONObject();
                hair.put("sFile", hairObj.getFile());
                hair.put("HairID", hairId);
                hair.put("sName", hairObj.getName());
                hair.put("sGen", hairObj.getGender());
                arrHairs.add(hair);
            }
        }
		
        hairshop.put("HairShopID", shopId);
        hairshop.put("cmd", "loadHairShop");
		
        hairshop.put("hair", arrHairs);
        world.send(hairshop, user);
    }
}