/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds;

import aqworlds.admin.AdminControlServer;

import aqworlds.config.ConfigData;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.requests.RequestExceptionModal;
import aqworlds.requests.RequestManage;
import aqworlds.requests.IRequest;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import it.gotoandplay.smartfoxserver.events.InternalEventObject;
import it.gotoandplay.smartfoxserver.extensions.AbstractExtension;
import it.gotoandplay.smartfoxserver.extensions.ExtensionHelper;
import it.gotoandplay.smartfoxserver.lib.ActionscriptObject;

import java.io.IOException;
import java.nio.channels.SocketChannel;
import java.util.*;
import net.sf.json.JSONObject;

/**
 *
 * @author Mystical
 */
public class Suck_MElator extends AbstractExtension {

    private final RequestManage requestManage = new RequestManage();

    private ExtensionHelper helper;
    private World world;
    private AdminControlServer adminControlServer;

    @Override
    public void init() {
        requestManage.RegisterRequests();
        helper = ExtensionHelper.instance();
        world = new World(this, helper.getZone(getOwnerZone()));
        adminControlServer = new AdminControlServer(world);
        adminControlServer.start();
        SmartFoxServer.log.info("Emulator initialized.");
        world.db.getJdbc().run("UPDATE servers SET Online = 1, Count = 0 WHERE Name = ?", ConfigData.SERVER_NAME);
    }

    @Override
    public void handleRequest(String cmd, ActionscriptObject ao, User user, int fromRoom) {
        throw new UnsupportedOperationException("ActionScriptObject requests are not supported.");
    }

    private boolean isBeingSpammed(User user, String request) {
        boolean filtered = false;

        long lastRequestTime = ((Long) user.properties.get(Users.REQUEST_LAST_MILLISECONDS) + ConfigData.ANTI_REQUESTFLOOD_MIN_MSG_TIME);
        int requestCounter = (Integer) user.properties.get(Users.REQUEST_COUNTER);
        int requestWarningsCounter = (Integer) user.properties.get(Users.REQUEST_WARNINGS_COUNTER);
        int repeatedRequestCounter = (Integer) user.properties.get(Users.REQUEST_REPEATED_COUNTER);

        String lastRequest = (String) user.properties.get(Users.REQUEST_LAST);

        if (!user.isBeingKicked) {
            if (lastRequestTime > System.currentTimeMillis() && !ConfigData.ANTI_REQUEST_FLOOD_EXCEPTION.contains(request)) {
                requestCounter++;

                user.properties.put(Users.REQUEST_COUNTER, requestCounter);
                if (requestCounter >= ConfigData.ANTI_REQUESTFLOOD_TOLERANCE) {
                    requestWarningsCounter++;
                    requestCounter = 0;

                    user.properties.put(Users.REQUEST_WARNINGS_COUNTER, requestWarningsCounter);
                    user.properties.put(Users.REQUEST_COUNTER, requestCounter);

                    filtered = true;
                }
            } else {
                requestCounter = 0;

                user.properties.put(Users.REQUEST_COUNTER, requestCounter);
            }
            if (ConfigData.ANTI_REQUESTFLOOD_REPEAT_ENABLED)
                if (request.equals(lastRequest) && !ConfigData.ANTI_REQUEST_FLOOD_EXCEPTION.contains(request)) {
                    repeatedRequestCounter++;

                    user.properties.put(Users.REQUEST_REPEATED_COUNTER, repeatedRequestCounter);
                    if (repeatedRequestCounter >= ConfigData.ANTI_REQUESTFLOOD_MAX_REPEATED) {
                        requestWarningsCounter++;
                        repeatedRequestCounter = 0;

                        user.properties.put(Users.REQUEST_WARNINGS_COUNTER, requestWarningsCounter);
                        user.properties.put(Users.REQUEST_REPEATED_COUNTER, repeatedRequestCounter);

                        filtered = true;
                    }
                } else {
                    repeatedRequestCounter = 0;

                    user.properties.put(Users.REQUEST_REPEATED_COUNTER, repeatedRequestCounter);
                    user.properties.put(Users.REQUEST_LAST, request);
                }
            if (requestWarningsCounter >= ConfigData.ANTI_REQUESTFLOOD_WARNINGS) {
                user.isBeingKicked = true;
                SmartFoxServer.getInstance().addKickedUser(user, 1);
                this.world.users.kick(user);
            }
        }

        user.properties.put(Users.REQUEST_LAST_MILLISECONDS, System.currentTimeMillis());
        return filtered;
    }

    @Override
    public void handleRequest(String cmd, String[] params, User user, int fromRoom) {
        if (user == null || isBeingSpammed(user, cmd) ||  (Integer) user.properties.get(Users.ACCESS) < 1) return;

        IRequest request = requestManage.Requests.getOrDefault(cmd, null);

        if (request != null) {
            SmartFoxServer.log.info("Processing request from: " + user.properties.get(Users.USERNAME) + " - " + cmd + " " + Arrays.toString(params));

            try {
                Room room;

                if (fromRoom != 1 && fromRoom != 32123 && fromRoom > 0) {
                    room = this.world.zone.getRoom(fromRoom);
                    if (room != null) {
                        request.process(params, user, this.world, room);
                    } else {
                        this.world.users.kick(user);
                    }
                } else {
                    room = world.zone.getRoom(user.getRoom());
                    request.process(params, user, world, room);
                }
            } catch (RequestExceptionModal e) {
                world.sendModal(e.getMessage(), e.getGlow(), user);
            } catch (RequestExceptionMessage e) {
                world.send(new String[]{ e.getType(), e.getMessage() }, user);
            } catch (Exception e) {
                world.send(new String[]{ "warning", "An unknown error occurred." }, user);
                SmartFoxServer.log.severe("Request failed: user=" + user.getName() + ", command=" + cmd + ", params=" + Arrays.toString(params) + ", room=" + fromRoom + ". Exception: " + e.getMessage() + "\nStack Trace: " + Arrays.toString(e.getStackTrace()));
            }
        } else {
            world.send(new String[]{"server", "The action you are trying to execute is not yet implemented. Please contact the development staff if you want it available."}, user);
            SmartFoxServer.log.warning("Unknown request: " + cmd);
        }

    }

    @Override
    public void handleInternalEvent(InternalEventObject ieo) {
        String event = ieo.getEventName();

        SmartFoxServer.log.fine("System event: " + ieo.getEventName());

        if (event.equals(InternalEventObject.EVENT_LOGIN)) {
            String nick = ieo.getParam("nick").split("~")[1];
            String pass = ieo.getParam("pass");
            SocketChannel chan = (SocketChannel) ieo.getObject("chan");

            User user = world.zone.getUserByName(nick.toLowerCase());

            if (user != null) {
                world.send(new String[]{"multiLoginWarning"}, chan);
                SmartFoxServer.log.fine("Multilogin detected: " + user.getName());
                world.users.kick(user);
                return;
            }

            world.users.login(nick.toLowerCase(), pass, chan);

            SmartFoxServer.log.fine("[" + nick + "] Called event: " + event);
        } else if (event.equals(InternalEventObject.EVENT_NEW_ROOM)) {
            Room room = (Room) ieo.getObject("room");
            SmartFoxServer.log.fine("New room created: " + room.getName());
        } else if (event.equals(InternalEventObject.EVENT_JOIN)) {
            Room room = (Room) ieo.getObject("room");
            User user = (User) ieo.getObject("user");

            JSONObject userObj = world.users.getProperties(user, room);

            JSONObject uJoin = new JSONObject();
            uJoin.put("cmd", "uotls");
            uJoin.put("o", userObj);
            uJoin.put("unm", user.getName());

            world.sendToRoomButOne(uJoin, user, room);

            SmartFoxServer.log.fine("[" + user.getName() + "] Called event: " + event);
        } else if (event.equals(InternalEventObject.EVENT_USER_LOST)) {
            User user = (User) ieo.getObject("user");
            Room room = world.zone.getRoom(user.getRoom());

            if (room != null) {
                room.removeUser(user, true, true);
                this.world.rooms.exit(room, user);

                if (room.getUserCount() <= 0) helper.destroyRoom(world.zone, room.getId());
            }

            world.users.lost(user);
            world.db.getJdbc().run("UPDATE servers SET Count = ? WHERE Name = ?", this.world.zone.getUserCount(), ConfigData.SERVER_NAME);

            SmartFoxServer.log.info("[" + user.getName() + "] Called event: " + event);
        } else if (event.equals(InternalEventObject.EVENT_USER_EXIT)) {
            Room room = (Room) ieo.getObject("room");
            User user = (User) ieo.getObject("user");

            room.removeUser(user, true, true);
            world.rooms.exit(room, user);

            if (room.getUserCount() <= 0)
                helper.destroyRoom(this.world.zone, room.getId());

            SmartFoxServer.log.info("[" + user.getName() + "] Called event: " + event);
        } else if (event.equals(InternalEventObject.EVENT_SERVER_READY)) {
            System.out.println("\n\n\n--- [ Suck MElator ] ------------------------------------\n");
            System.out.println("Emulator is ready!\n");
        }
    }

    @Override
    public void destroy() {
        if (adminControlServer != null) {
            adminControlServer.stop();
        }
        world.db.getJdbc().run("UPDATE servers SET Online = 0, Count = 0 WHERE Name = ?", ConfigData.SERVER_NAME);
        world.destroy();
        SmartFoxServer.log.info("Server destroyed.");
    }

}
