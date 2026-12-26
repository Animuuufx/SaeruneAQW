package aqworlds.requests.events.titles;

import aqworlds.db.model.Title;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.requests.RequestExceptionModal;
import aqworlds.world.World;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import net.sf.json.JSONObject;

public class UpdateTitle implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage, RequestExceptionModal {
        int titleId = Integer.parseInt(params[0]);
        String type = params[1];

        Title title = world.titles.get(titleId);
        if (title == null) throw new RequestExceptionMessage("Invalid Title.");

        int titleCount = world.db.getJdbc().queryForInt("SELECT COUNT(*) AS rowcount FROM users_titles WHERE TitleID = ? AND UserID = ?", titleId, user.properties.get(Users.DATABASE_ID));
        if (titleCount < 1) throw new RequestExceptionMessage("Selected title is currently locked.");

        JSONObject utl = new JSONObject();
        utl.put("cmd", "updateTitle");
        utl.put("uid", user.getUserId());
        utl.put("type", type.toLowerCase());
        utl.put("title", new JSONObject()
                .accumulate("id", title.getId())
                .accumulate("Name", title.getName())
                .accumulate("Description", title.getDescription())
                .accumulate("Color", title.getColor())
                .accumulate("Strength", title.getStrength())
                .accumulate("Intellect", title.getIntellect())
                .accumulate("Endurance", title.getEndurance())
                .accumulate("Dexterity", title.getDexterity())
                .accumulate("Wisdom", title.getWisdom())
                .accumulate("Luck", title.getLuck())
        );
        utl.put("success", true);

        world.db.getJdbc().beginTransaction();
        try {
            switch (type.toLowerCase()) {
                case "equip":
                    world.db.getJdbc().run("UPDATE users SET TitleID = ? WHERE id = ?", titleId, user.properties.get(Users.DATABASE_ID));
                    user.properties.put(Users.TITLE_ID, titleId);
                    break;
                case "unequip":
                    world.db.getJdbc().run("UPDATE users SET TitleID = NULL WHERE id = ?", user.properties.get(Users.DATABASE_ID));
                    user.properties.put(Users.TITLE_ID, -1);
                    break;
                default:
                    world.users.kick(user);
                    break;
            }

            world.db.getJdbc().commitTransaction();
        } catch (JdbcException jdbcException) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();

            throw new RequestExceptionModal("Error update title!");
        }

        world.sendToRoom(utl, user, room);

        world.users.sendUotls(user, true, true, true, true, true, false, false);
        world.users.sendStats(user);
    }

}