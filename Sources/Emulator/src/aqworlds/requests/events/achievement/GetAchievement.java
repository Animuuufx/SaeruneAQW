/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.requests.events.achievement;

import aqworlds.db.model.Achievement;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;

/**
 *
 * @author Kathleen
 */
public class GetAchievement implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int achievementId = Integer.parseInt(params[0]);

        Achievement achievement = world.achievements.get(achievementId);

        if (achievement == null) return;

        world.db.getJdbc().beginTransaction();
        try {
            QueryResult result = world.db.getJdbc().query("SELECT * FROM users_achievements WHERE UserID = ? AND AchievementID = ?", user.properties.get(Users.DATABASE_ID), achievementId);
            if (!result.next()) {
                result.close();
                world.db.getJdbc().run("INSERT INTO users_achievements (UserID, AchievementID) VALUES (?, ?)", user.properties.get(Users.DATABASE_ID), achievementId);
                JSONObject achieve = new JSONObject();
                achieve.put("cmd", "getAchievement");
                achieve.put("bitSuccess", 1);
                achieve.put("id", achievement.getId());
                achieve.put("name", achievement.getName());
                world.send(achieve, user);
            }
            result.close();

            world.db.getJdbc().commitTransaction();
        } catch (JdbcException jdbcException) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().isInTransaction();
        }
    }
	
}

