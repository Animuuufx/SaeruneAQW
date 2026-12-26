package aqworlds.requests.events.loadouts;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;

public class RemoveLoadOut implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String name = params[0];

        JSONObject o = new JSONObject();
        o.put("cmd", "removeLoadout");
        o.put("success", true);
        o.put("setName", name);

        world.db.getJdbc().beginTransaction();
        try {
            world.db.getJdbc().execute("DELETE FROM users_outfits WHERE Name = ? AND UserID = ?", name, user.properties.get(Users.DATABASE_ID));
            world.db.getJdbc().commitTransaction();
        } catch (JdbcException jdbcException) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();

            o.put("success", false);
            o.put("msg", "error remove loadout!");
        }

        world.send(o, user);
    }

}
