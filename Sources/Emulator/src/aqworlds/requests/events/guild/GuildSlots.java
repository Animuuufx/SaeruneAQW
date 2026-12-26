package aqworlds.requests.events.guild;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.requests.RequestExceptionModal;
import aqworlds.world.World;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;

import java.text.ParseException;

public class GuildSlots implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int slotsToPurchase = Integer.parseInt(params[1]);

        if ((Integer) user.properties.get(Users.GUILD_ID) > 0 && (Integer) user.properties.get(Users.GUILD_RANK) == 3) {
            world.db.getJdbc().beginTransaction();
            try {
                int guildSlots = world.db.getJdbc().queryForInt("SELECT MaxMembers FROM guilds WHERE id = ? FOR UPDATE", user.properties.get(Users.GUILD_ID)) + slotsToPurchase;
                int totalCost = slotsToPurchase * 500;

                if (guildSlots > 800) throw new RequestExceptionMessage("You have already reached the maximum amount of guild member slots.");

                int coins = world.db.getJdbc().queryForInt("SELECT Coins FROM users WHERE id = ?", user.properties.get(Users.DATABASE_ID));
                int coinsLeft = coins - totalCost;
                if (coinsLeft < 0)
                    throw new RequestExceptionMessage("You don't have enough coins!");

                world.db.getJdbc().run("UPDATE users SET Coins = ? WHERE id = ?", coinsLeft, user.properties.get(Users.DATABASE_ID));
                world.db.getJdbc().run("UPDATE guilds SET MaxMembers = ? WHERE id = ?", guildSlots, user.properties.get(Users.GUILD_ID));

                world.db.getJdbc().commitTransaction();

                user.properties.put(Users.GUILD, world.users.getGuildObject((Integer) user.properties.get(Users.GUILD_ID)));

                world.sendGuildUpdate((JSONObject)user.properties.get(Users.GUILD));
                world.send(new String[]{"buyGSlots", params[1]}, user);

            } catch (JdbcException je) {
                if (world.db.getJdbc().isInTransaction())
                    world.db.getJdbc().rollbackTransaction();
                SmartFoxServer.log.severe("Error in guild slots transaction: " + je.getMessage());
            } finally {
                if (world.db.getJdbc().isInTransaction())
                    world.db.getJdbc().commitTransaction();
            }
        }
    }

}
