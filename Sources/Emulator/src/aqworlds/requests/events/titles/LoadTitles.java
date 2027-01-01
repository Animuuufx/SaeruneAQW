package aqworlds.requests.events.titles;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.QueryResult;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

public class LoadTitles implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        JSONObject titleObject = new JSONObject();
        JSONArray lists = new JSONArray();

        QueryResult titles = world.db.getJdbc().query("SELECT b.id, b.Name, b.Description, b.Color, b.Strength, b.Intellect, b.Endurance, b.Dexterity, b.Wisdom, b.Luck FROM users_titles AS a INNER JOIN titles AS b ON a.TitleID = b.id WHERE a.UserID = ?" , user.properties.get(Users.DATABASE_ID));

        while(titles.next()) {
            lists.add(new JSONObject()
                    .accumulate("id", titles.getInt("id"))
                    .accumulate("Name", titles.getString("Name"))
                    .accumulate("Description", titles.getString("Description"))
                    .accumulate("Color", titles.getString("Color"))
                    .accumulate("Strength", titles.getInt("Strength"))
                    .accumulate("Intellect", titles.getInt("Intellect"))
                    .accumulate("Endurance", titles.getInt("Endurance"))
                    .accumulate("Dexterity", titles.getInt("Dexterity"))
                    .accumulate("Wisdom", titles.getInt("Wisdom"))
                    .accumulate("Luck", titles.getInt("Luck"))
            );
        }

        titles.close();

        titleObject.put("cmd", "loadTitles");
        titleObject.put("lists", lists);
        titleObject.put("success", true);
        world.send(titleObject, user);
    }

}