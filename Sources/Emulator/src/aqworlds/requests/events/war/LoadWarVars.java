//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.war;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;

public class LoadWarVars implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int warId = Integer.parseInt(params[0]);

        QueryResult warResult = world.db.getJdbc().query("SELECT * FROM wars WHERE id = ?", warId);
        if (warResult.next()) {
            JSONObject gd = new JSONObject();
            gd.put("cmd", "loadWarVars");
            gd.put("id", warResult.getString("id"));
            gd.put("Name", warResult.getString("Name"));
            gd.put("Points", warResult.getInt("Points"));
            gd.put("TotalPoints", warResult.getInt("MaxPoints"));
            world.send(gd, user);
        }
        warResult.close();
    }
}
