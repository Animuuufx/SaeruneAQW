package aqworlds.requests.events.trade;

import aqworlds.db.model.Enhancement;
import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Arrays;
import java.util.Iterator;
import java.util.List;
import java.util.Map;
import java.util.Map.Entry;
import jdbchelper.QueryResult;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

public class LoadOffer implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        List<String> types = Arrays.asList(params);
        JSONObject lb = new JSONObject();
        JSONArray items = new JSONArray();
        Map<Integer, Integer> offers = (Map) user.properties.get(Users.TRADE_OFFERS);
        Iterator i$ = offers.entrySet().iterator();

        while(i$.hasNext()) {
            Entry<Integer, Integer> entry = (Entry)i$.next();
            int itemId = (Integer) entry.getKey();
            int quantity = (Integer) entry.getValue();
            Item item = world.items.get(itemId);
            if (item != null) {
                QueryResult result = world.db.getJdbc().query("SELECT id, EnhID FROM users_items WHERE UserID = ? AND ItemID = ?", user.properties.get(Users.DATABASE_ID), item.getId());
                if (result.next()) {
                    int enhId = result.getInt("EnhID");
                    Enhancement enhancement = world.enhancements.get(enhId);
                    if (types.contains(item.getType())) {
                        JSONObject itemObj = Item.getItemJSON(item, enhancement);
                        itemObj.put("bBank", "1");
                        itemObj.put("CharItemID", result.getString("id"));
                        itemObj.put("iQty", quantity);
                        itemObj.put("iReqCP", item.getReqClassPoints());
                        itemObj.put("iReqRep", item.getReqReputation());
                        itemObj.put("FactionID", item.getFactionId());
                        itemObj.put("sFaction", world.factions.get(item.getFactionId()));
                        items.add(itemObj);
                    }
                }
                result.close();
            }
        }

        lb.put("cmd", "loadOffer");
        lb.put("itemsA", items);
        lb.put("bitSuccess", 1);
        world.send(lb, user);
    }
}
