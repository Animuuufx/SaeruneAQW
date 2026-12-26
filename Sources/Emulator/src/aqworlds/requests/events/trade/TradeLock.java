//
package aqworlds.requests.events.trade;

import aqworlds.db.model.Area;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;

public class TradeLock implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
		int gold = 0;
        int coins = 0;

        try {
			gold = Integer.parseInt(params[1]);
            coins = Integer.parseInt(params[2]);
        } catch (NumberFormatException var12) {
            JSONObject di = new JSONObject();
            di.put("cmd", "tradeLock"); 
            di.put("bitSuccess", 0);
            di.put("msg", "Invalid coins/gold input!");
            world.send(di, user);
        }

        User client = SmartFoxServer.getInstance().getUserById(Integer.parseInt(params[0]));
        if (client == null) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage("Trade canceled. Other player could not be found.");
        } else if (user.getName().equals(client.getName())) {
            (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
            throw new RequestExceptionMessage(client.getName() + " has canceled the trade.");
        } else if (coins >= 0 && gold >= 0) {
            Area area = world.areas.get(room.getName().split("-")[0]);
            if (area.isPvP()) throw new RequestExceptionMessage("You are not allowed to trade on PvP!");

            if (client.getUserId() != (Integer)user.properties.get(Users.TRADE_TARGET)) {
                (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
                throw new RequestExceptionMessage(client.getName() + " has canceled the trade.");
            } else if (user.getUserId() != (Integer)client.properties.get(Users.TRADE_TARGET)) {
                (new TradeCancel()).process(new String[]{Integer.toString(-1)}, user, world, room);
                throw new RequestExceptionMessage(client.getName() + " has canceled the trade.");
            } else {
                QueryResult userResult = world.db.getJdbc().query("SELECT Coins, Gold FROM users WHERE id = ? FOR UPDATE", user.properties.get(Users.DATABASE_ID));
                if (userResult.next()) {
                    int ugold = userResult.getInt("Gold");
                    int ucoins = userResult.getInt("Coins");
                    userResult.close();
                    if (gold > ugold || coins > ucoins) {
                        JSONObject di = new JSONObject();
                        di.put("cmd", "tradeLock");
                        di.put("bitSuccess", 0);
                        di.put("msg", "Insufficient funds!");
                        world.send(di, user);
                        return;
                    }
                }

                if (!(Boolean)user.properties.get(Users.TRADE_LOCK) && !(Boolean)user.properties.get(Users.TRADE_DEAL)) {
                    user.properties.put(Users.TRADE_LOCK, true);
                    user.properties.put(Users.TRADE_COINS, coins);
                    user.properties.put(Users.TRADE_GOLD, gold);
                    JSONObject di = new JSONObject();
                    if ((Boolean)client.properties.get(Users.TRADE_LOCK) && (Boolean)user.properties.get(Users.TRADE_LOCK)) {
                        di.put("Deal", 1);
                    }

                    di.put("cmd", "tradeLock");
                    di.put("bitSuccess", 1);
                    di.put("coins", (Integer)user.properties.get(Users.TRADE_COINS));
                    di.put("gold", (Integer)user.properties.get(Users.TRADE_GOLD));
                    world.send(di, client);
                    di.put("coins", (Integer)client.properties.get(Users.TRADE_COINS));
                    di.put("gold", (Integer)client.properties.get(Users.TRADE_GOLD));
                    di.put("Self", 1);
                    world.send(di, user);
                }
            }
        } else {
            (new TradeCancel()).process(new String[]{Integer.toString(user.getUserId())}, client, world, world.zone.getRoom(client.getRoom()));
            SmartFoxServer.log.warning("Attempting to put negative coins/gold amount: " + user.properties.get(Users.USERNAME));
            world.users.log(user, "Packet Edit [TradeLock]", "Attempting to put negative coins/gold amount");
            world.users.kick(user);
        }
    }
}
