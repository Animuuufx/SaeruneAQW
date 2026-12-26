//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.guild;

import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class GuildCreate implements IRequest {
    
	@Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        world.db.getJdbc().beginTransaction();
        try {
            String guildName = params[1].trim();
            int rowcount = world.db.getJdbc().queryForInt("SELECT COUNT(*) AS rowcount FROM users_guilds WHERE UserID = ?", user.properties.get(Users.DATABASE_ID));
            if (rowcount <= 0) {
                int Gold = world.db.getJdbc().queryForInt("SELECT Gold FROM users WHERE id = ? FOR UPDATE", user.properties.get(Users.DATABASE_ID));
                int UpgradeDays = (Integer) user.properties.get(Users.UPGRADE_DAYS);
                int Access = (Integer) user.properties.get(Users.ACCESS);
                if (UpgradeDays < 1) {
                    world.db.getJdbc().rollbackTransaction();
                    throw new RequestExceptionMessage("Only members may create guilds.");
                } else if (guildName.length() > 25) {
                    world.db.getJdbc().rollbackTransaction();
                    throw new RequestExceptionMessage("Guild names must be 25 characters or less.");
                } else if (guildName.length() <= 0) {
                    world.db.getJdbc().rollbackTransaction();
                    throw new RequestExceptionMessage("Please specify a name for your guild.");
                } else if (Gold <= 10) {
                    world.db.getJdbc().rollbackTransaction();
                    throw new RequestExceptionMessage("You do not have enough Gold a guild creation will cost you 10 gold.");
                } else {
                    world.db.getJdbc().run("UPDATE users SET Gold = (Gold - 10) WHERE id = ?", user.properties.get(Users.DATABASE_ID));
                    
					rowcount = world.db.getJdbc().queryForInt("SELECT COUNT(*) AS rowcount FROM guilds WHERE Name = ?", guildName);
                    if (rowcount <= 0) {
						
                        world.db.getJdbc().run("INSERT INTO guilds (Name, MessageOfTheDay) VALUES (?, 'Hello World!')", guildName);
                        int guildId = Long.valueOf(world.db.getJdbc().getLastInsertId()).intValue();
                        if (guildId > 0) {
                            world.db.getJdbc().run("INSERT INTO users_guilds (`GuildID`, `UserID`, `Rank`) VALUES (?, ?, 3)", guildId, user.properties.get(Users.DATABASE_ID));
                            world.db.getJdbc().commitTransaction();
							
                            JSONObject guildData = world.users.getGuildObject(guildId);
							
                            user.properties.put(Users.GUILD_ID, guildId);
                            user.properties.put(Users.GUILD, guildData);
                            user.properties.put(Users.GUILD_RANK, 3);
							
                            JSONObject object = new JSONObject();
                            object.put("cmd", params[0]);
                            object.put("uid", user.getUserId());
                            object.put("guild", guildData);
                            world.sendToRoom(object, user, room);
							
                            world.send(new String[]{"server", "Guild " + guildName + " successfuly created."}, user);
                        } else {
                            world.db.getJdbc().rollbackTransaction();
                            throw new RequestExceptionMessage("There was an error during guild creation!");
					    }
						
                    } else {
                        world.db.getJdbc().rollbackTransaction();
                        throw new RequestExceptionMessage("Guild name is already in use.");
					}
				}				
            } else {
                world.db.getJdbc().rollbackTransaction();
                throw new RequestExceptionMessage("You already have a guild!");
			}
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
            SmartFoxServer.log.severe("Error in create guild transaction: " + je.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();
        }

    }
}
