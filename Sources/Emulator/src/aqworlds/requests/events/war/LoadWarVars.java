package aqworlds.requests.events.war;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;

/**
 * Returns the war variables requested by the Flash client.
 *
 * The current client calls loadWarVars with an empty parameter list, so an
 * empty list means "load the default/current war state" rather than an error.
 * When a specific war ID is supplied, that row is returned. If there is no
 * configured war, a neutral payload is returned so the client can cache the
 * response and avoid repeatedly requesting it on every map transition.
 */
public class LoadWarVars implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        JSONObject response = new JSONObject();
        response.put("cmd", "loadWarVars");
        response.put("id", "0");
        response.put("Name", "");
        response.put("Points", 0);
        response.put("TotalPoints", 0);

        int warId = 0;
        if (params != null && params.length > 0 && params[0] != null && !params[0].trim().isEmpty()) {
            try {
                warId = Integer.parseInt(params[0].trim());
            } catch (NumberFormatException ignored) {
                // Invalid or absent optional war IDs resolve to the neutral state.
                warId = 0;
            }
        }

        if (warId > 0) {
            QueryResult warResult = world.db.getJdbc().query("SELECT * FROM wars WHERE id = ?", warId);
            try {
                if (warResult.next()) {
                    response.put("id", warResult.getString("id"));
                    response.put("Name", warResult.getString("Name") == null ? "" : warResult.getString("Name"));
                    response.put("Points", warResult.getInt("Points"));
                    response.put("TotalPoints", warResult.getInt("MaxPoints"));
                }
            } finally {
                warResult.close();
            }
        }

        world.send(response, user);
    }
}
