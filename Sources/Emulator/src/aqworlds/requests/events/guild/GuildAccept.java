//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.guild;

import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Set;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class GuildAccept implements IRequest {
    
	@Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        User client = world.zone.getUserByName(params[2].toLowerCase());
		
        if (client == null) return;
		
        int guildId = Integer.parseInt(params[1]);
        int clientGuildID = (Integer) client.properties.get(Users.GUILD_ID);
		
        if (clientGuildID != guildId) {
            world.users.kick(user);
            world.users.log(user, "Packet Edit [GuildAccept]", "Guild id does not match with requesting client");
			return;
        }

		Set<Integer> requestedGuild = (Set<Integer>) user.properties.get(Users.REQUESTED_GUILD);
		
        if (requestedGuild.contains(clientGuildID)) {
            requestedGuild.remove(clientGuildID);
            world.db.getJdbc().beginTransaction();
            try {
                QueryResult result = world.db.getJdbc().query("SELECT * FROM users_guilds WHERE UserID = ? FOR UPDATE", user.properties.get(Users.DATABASE_ID));
                if (result.next())
                    world.db.getJdbc().run("UPDATE users_guilds SET GuildID = ?, Rank = 0 WHERE UserID = ?", guildId, user.properties.get(Users.DATABASE_ID));
                else 
                    world.db.getJdbc().run("INSERT INTO users_guilds (`GuildID`, `UserID`, `Rank`) VALUES (?, ?, 0)", guildId, user.properties.get(Users.DATABASE_ID));
                result.close();
            } catch (JdbcException je) {
                if (world.db.getJdbc().isInTransaction())
                    world.db.getJdbc().rollbackTransaction();
                SmartFoxServer.log.severe("Error in guild accept transaction: " + je.getMessage());
            } finally {
                if (world.db.getJdbc().isInTransaction())
                    world.db.getJdbc().commitTransaction();
            }

            user.properties.put(Users.GUILD_ID, guildId);
            user.properties.put(Users.GUILD_RANK, 0);
            user.properties.put(Users.GUILD, world.users.getGuildObject(guildId));
            client.properties.put(Users.GUILD, user.properties.get(Users.GUILD));
					
            JSONObject object = new JSONObject();
            object.put("cmd", params[0]);
            object.put("unm", user.properties.get(Users.USERNAME));
            object.put("guild", user.properties.get(Users.GUILD));
            world.sendToRoom(object, user, room);
            world.sendGuildUpdate((JSONObject) user.properties.get(Users.GUILD));
        } else {
			SmartFoxServer.log.warning("Kicking for forcing guild accept: " + user.properties.get(Users.USERNAME));
            world.users.kick(user);
            world.users.log(user, "Packet Edit [GuildAccept]", "Forcing guild accept");
        }
    }
	
}
