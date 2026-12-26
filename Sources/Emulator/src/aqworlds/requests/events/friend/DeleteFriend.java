//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.friend;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class DeleteFriend implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String friendName = params[1].toLowerCase();
        int friendId = world.db.getJdbc().queryForInt("SELECT id FROM users WHERE Name = ?", friendName);

        try {
            deleteFriend((Integer) user.properties.get(Users.DATABASE_ID), friendId, world);
            deleteFriend(friendId, (Integer) user.properties.get(Users.DATABASE_ID), world);

            JSONObject deleteFriend = new JSONObject();
            deleteFriend.put("cmd", "deleteFriend");
            deleteFriend.put("ID", friendId);

            world.send(deleteFriend, user);

            User friend = world.zone.getUserByName(friendName);
            if (friend == null) return;

            deleteFriend.put("ID", user.properties.get(Users.DATABASE_ID));
            world.send(deleteFriend, friend);
        } catch (JdbcException e) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();

            throw new RequestExceptionMessage("Error delete friend!");
        }
    }

    private void deleteFriend(int fromUser, int deleteId, World world) {
        world.db.getJdbc().run("DELETE FROM users_friends WHERE UserID = ? AND FriendID = ?", fromUser, deleteId);
    }
}






























