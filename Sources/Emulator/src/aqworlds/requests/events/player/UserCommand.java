/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.requests.events.player;

import aqworlds.config.ConfigData;
import aqworlds.world.monsters.MonsterAttack;
import aqworlds.utils.Settings;
import aqworlds.db.model.*;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.tasks.Restart;
import aqworlds.tasks.Shutdown;
import aqworlds.requests.events.achievement.GetAchievement;
import aqworlds.world.rooms.Rooms;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import aqworlds.world.StaffManager;
import aqworlds.world.users.Stats;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import it.gotoandplay.smartfoxserver.data.Zone;
import it.gotoandplay.smartfoxserver.extensions.ExtensionHelper;
import it.gotoandplay.smartfoxserver.extensions.ExtensionManager;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import net.sf.json.JSONArray;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;

/**
 * This thing is really a mess at the moment. Really how did this thing become a god class ?
 * @author Mystical
 */
public class UserCommand implements IRequest {

    //<editor-fold defaultstate="collapsed" desc="Player">
    public static final String LOGOUT = "logout";
    public static final String JOIN_ROOM = "tfer";
    public static final String LIST_USERS = "who";
    public static final String IGNORE_LIST = "ignoreList";
    public static final String CHANGE_PREFERENCES = "uopref";
    public static final String GOTO = "goto";
    public static final String QUEUE_COUNT = "queuecount";
    //</editor-fold>

    //<editor-fold defaultstate="collapsed" desc="Moderator">
    public static final String MUTE = "mute";
    public static final String UNMUTE = "unmute";
    public static final String HELP = "help";
    public static final String KICK = "kick";
    public static final String ITEM = "item";
    public static final String CLEAR = "clear";
    public static final String PULL = "pull";
    public static final String LEVEL = "level";
    public static final String ADD_GOLD = "addgold";
    public static final String ADD_CLASSPOINTS = "addcp";
    public static final String ADD_XP = "addxp";
    public static final String ADD_COIN = "addcoins";
    public static final String ADD_REPS = "addreps";
    public static final String YELL = "iay";
    public static final String EMOTE_ALL = "emoteall";
    public static final String COUNT = "count";
    public static final String SERVER_RATES = "srates";
    public static final String CHANGE_GENDER = "changegender";
    public static final String RELOAD_EXT = "reloadext";
    //</editor-fold>

    //<editor-fold defaultstate="collapsed" desc="Admin">
    public static final String SHUTDOWN = "shutdown";
    public static final String RESTART = "restart";
    public static final String SHUTDOWN_NOW = "shutdownnow";
    public static final String RESTART_NOW = "restartnow";
    public static final String SHUTDOWN_CANCEL = "shutdowncancel";
    public static final String RESTART_CANCEL = "restartcancel";
    public static final String BAN = "ban";
    public static final String RATES = "rates";
    public static final String ADD_ACHIEVEMENT = "addachievement";
    public static final String SEND_MAIL = "mail";
    public static final String SEND_MAIL_ALL = "mailall";
    //</editor-fold>

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String cmd = params[0];

        System.out.println(String.join(",", params));

        if (cmd.equals(UserCommand.JOIN_ROOM)) {
            String roomName = params[2].toLowerCase().replaceAll("battleon", "faroff");
            if (params[1].equalsIgnoreCase(user.getName())) {
                if (world.areas.containsKey(roomName.split("-")[0])) {
                    world.rooms.basicRoomJoin(user, roomName);
                }
            }
        } else if (cmd.equals(UserCommand.LIST_USERS)) {
            JSONObject who = new JSONObject();
            JSONObject usersObj = new JSONObject();

            for (User userInRoom : room.getAllUsers()) {
                JSONObject uObj = new JSONObject();
                uObj.put("iLvl", userInRoom.properties.get(Users.LEVEL));
                uObj.put("ID", userInRoom.properties.get(Users.DATABASE_ID));
                uObj.put("sName", userInRoom.properties.get(Users.USERNAME));
                uObj.put("sClass", userInRoom.properties.get(Users.CLASS_NAME));
                usersObj.put(String.valueOf(userInRoom.getUserId()), uObj);
            }

            who.put("cmd", "who");
            who.put("users", usersObj);
            world.send(who, user);
        } else if (cmd.equals(UserCommand.GOTO)) {
            String username = params[1].toLowerCase();
            User client = world.zone.getUserByName(username);

            if ((Integer) user.properties.get(Users.ACCESS) <= 0)
                throw new RequestExceptionMessage("Your account is currently disabled. Actions in-game are limited.", "warning");

            if (client == null) throw new RequestExceptionMessage("Player \"" + username + "\" could not be found.");

            if (!Settings.isAllowed(Settings.GOTO, user, client) && !world.staffManager.hasPermission(user, "staff.players.goto_bypass"))
                throw new RequestExceptionMessage(client.getName() + " is ignoring goto requests.", "server");
            Room roomToJoin = world.zone.getRoom(client.getRoom());

            if (roomToJoin == null) return;
            if (world.rooms.checkLimits(roomToJoin, user) != Rooms.ROOM_OK) return;

            String userFrame = (String) client.properties.get(Users.FRAME);
            String userPad = (String) client.properties.get(Users.PAD);

            Area area = world.areas.get(roomToJoin.getName().split("-")[0]);
            if (area == null) throw new RequestExceptionMessage("Unable to locate " + client.getName() + "'s location.");

            world.rooms.joinRoom(roomToJoin, user, userFrame, userPad);
        } else if (cmd.equals(UserCommand.QUEUE_COUNT)) {
            for (Map.Entry<String, LinkedBlockingQueue<User>> e : world.warzoneQueue.warzoneQueues.entrySet()) {
                LinkedBlockingQueue<User> pq = e.getValue();
                String warzone = e.getKey();
                Area area = world.areas.get(warzone);
                if (area == null) continue;
                world.send(new String[]{"server", warzone + " queue: " + pq.size() + "/" + area.getMaxPlayers()}, user);
            }
        } else if (cmd.equals(UserCommand.LOGOUT)) {
            ExtensionHelper helper = ExtensionHelper.instance();

            if (room != null) {
                room.removeUser(user, true, true);
                world.rooms.exit(room, user);

                if (room.getUserCount() <= 0) helper.destroyRoom(world.zone, room.getId());
            }

            world.users.lost(user);
            helper.logoutUser(user, true, true);
            world.db.getJdbc().run("UPDATE servers SET Count = ? WHERE Name = ?", world.zone.getUserCount(), ConfigData.SERVER_NAME);
        } else if (!cmd.equals(UserCommand.IGNORE_LIST)) {
            if (cmd.equals(UserCommand.CHANGE_PREFERENCES)) {
                world.users.changePreferences(user, params[1], Boolean.parseBoolean(params[2]));
            } else {
                String permission = getRequiredPermission(cmd, params);
                if (permission != null) {
                    if (!world.staffManager.hasPermission(user, permission)) {
                        throw new RequestExceptionMessage("You do not have permission to use /" + cmd + ".", "warning");
                    }
                    adminCommand(params, user, world, room);
                    moderatorCommand(params, user, world, room);
                } else if (cmd.equals(UserCommand.MUTE) && params.length > 1) {
                    // Preserve the legacy self-mute action. Staff mute requests
                    // include a target and are checked against staff.moderation.mute.
                    if (!world.users.isMute(user)) {
                        int muteTimeInMinutes = Integer.parseInt(params[1]);
                        world.users.mute(user, muteTimeInMinutes, Calendar.MINUTE);
                        int seconds = world.users.getMuteTimeInSeconds(user);
                        world.send(new String[]{"warning", world.users.getMuteMessage(seconds)}, user);
                    }
                }
            }
        }
    }

    private String getRequiredPermission(String command, String[] params) {
        if (command == null) return null;

        if (command.equals(UserCommand.MUTE)) return params != null && params.length >= 3 ? "staff.moderation.mute" : null;
        if (command.equals(UserCommand.UNMUTE)) return "staff.moderation.unmute";
        if (command.equals(UserCommand.KICK)) return "staff.moderation.kick";
        if (command.equals(UserCommand.BAN)) return "staff.moderation.ban";
        if (command.equals(UserCommand.CLEAR)) return "staff.moderation.clear_cache";
        if (command.equals(UserCommand.PULL)) return "staff.moderation.pull";
        if (command.equals(UserCommand.YELL)) return "staff.chat.broadcast";
        if (command.equals(UserCommand.EMOTE_ALL)) return "staff.chat.emote_all";
        if (command.equals(UserCommand.SERVER_RATES)) return "staff.command.srates";
        if (command.equals(UserCommand.COUNT)) return "staff.command.count";
        if (command.equals(UserCommand.HELP)) return "staff.command.help";
        if (command.equals(UserCommand.CHANGE_GENDER)) return "staff.players.change_gender";
        if (command.equals(UserCommand.ADD_GOLD)) return "staff.players.grant_gold";
        if (command.equals(UserCommand.ADD_COIN)) return "staff.players.grant_coins";
        if (command.equals(UserCommand.ADD_CLASSPOINTS)) return "staff.players.grant_cp";
        if (command.equals(UserCommand.ADD_XP)) return "staff.players.grant_xp";
        if (command.equals(UserCommand.ADD_REPS)) return "staff.players.grant_reputation";
        if (command.equals(UserCommand.LEVEL)) return "staff.players.set_level";
        if (command.equals(UserCommand.ITEM)) return "staff.players.grant_item";
        if (command.equals(UserCommand.ADD_ACHIEVEMENT)) return "staff.players.grant_achievement";
        if (command.equals(UserCommand.SHUTDOWN) || command.equals(UserCommand.SHUTDOWN_CANCEL)
                || command.equals(UserCommand.SHUTDOWN_NOW)) return "staff.server.shutdown";
        if (command.equals(UserCommand.RESTART) || command.equals(UserCommand.RESTART_CANCEL)
                || command.equals(UserCommand.RESTART_NOW)) return "staff.server.restart";
        if (command.equals(UserCommand.RATES)) return "staff.server.rates";
        if (command.equals(UserCommand.RELOAD_EXT)) return "staff.server.reload";
        if (command.equals(UserCommand.SEND_MAIL)) return "staff.mail.send";
        if (command.equals(UserCommand.SEND_MAIL_ALL)) return "staff.mail.broadcast";

        return null;
    }

    private void adminCommand(String[] params, final User user, final World world, final Room room) throws RequestExceptionMessage {
        String cmd = params[0];

        if (cmd.equals(UserCommand.SHUTDOWN)) {
            world.shutdown = new Shutdown(world, user);
            world.shutdown.setRunning(world.scheduleTask(world.shutdown, 0, TimeUnit.SECONDS));
        } else if (cmd.equals(UserCommand.SHUTDOWN_CANCEL)) {
            if (world.shutdown != null) {
                world.shutdown.cancel();
                world.send(new String[]{"server", "Server shutdown cancelled. You may continue playing."}, world.zone.getChannelList());
            } else {
                throw new RequestExceptionMessage("There is no shutdown task going-on!");
            }
        } else if (cmd.equals(UserCommand.SHUTDOWN_NOW)) {
            try {
                world.send(new String[]{"logoutWarning", "", "60"}, world.zone.getChannelList());
                world.shutdown();
                Thread.sleep(TimeUnit.SECONDS.toMillis(2));
                SmartFoxServer.getInstance().halt(user);
                Thread.sleep(TimeUnit.SECONDS.toMillis(5));
                System.exit(0);
            } catch (InterruptedException ex) {
            }
        } else if (cmd.equals(UserCommand.RESTART)) {
            world.restart = new Restart(world, user);
            world.restart.setRunning(world.scheduleTask(world.restart, 0, TimeUnit.SECONDS));
        } else if (cmd.equals(UserCommand.RESTART_CANCEL)) {
            if (world.restart != null) {
                world.restart.cancel();
                world.restart = null;
                world.send(new String[]{"server", "Server restart cancelled. You may continue playing."}, world.zone.getChannelList());
            } else {
                throw new RequestExceptionMessage("There is no restart task going-on!");
            }
        } else if (cmd.equals(UserCommand.RESTART_NOW)) {
            try {
                world.send(new String[]{"logoutWarning", "", "60"}, world.zone.getChannelList());
                world.shutdown();
                Thread.sleep(TimeUnit.SECONDS.toMillis(2));
            } catch (InterruptedException ex) {
            }
        } else if (cmd.equals(UserCommand.RATES)) {
            int input = Integer.parseInt(params[2]);

            if (input > 20 || input < -20)
                throw new RequestExceptionMessage("Rates cannot be higher than 20% or less than -20%.");

            try {
                if (params[1].equals("gold")) {
                    world.GOLD_RATE = input;
                    if (input == 1)
                        world.sendServerMessage("Gold rate has been set to normal.");
                    else
                        world.sendServerMessage("Gold rate has been " + (input > 0 ? "<font color=\"#00FF00\">increased</font>" : "<font color=\"#FF0000\">reduced</font>") + " by " + input + "%.");
                    Thread.sleep(TimeUnit.SECONDS.toMillis(1));
                } else if (params[1].equals("coins")) {
                    world.COINS_RATE = input;
                    if (input == 1)
                        world.sendServerMessage("Coins rate has been set to normal.");
                    else
                        world.sendServerMessage("Coins rate has been " + (input > 0 ? "<font color=\"#00FF00\">increased</font>" : "<font color=\"#FF0000\">reduced</font>") + " by " + input + "%.");
                    Thread.sleep(TimeUnit.SECONDS.toMillis(1));
                } else if (params[1].equals("drop")) {
                    world.DROP_RATE = input;
                    if (input == 1)
                        world.sendServerMessage("Drop rate has been set to normal.");
                    else
                        world.sendServerMessage("Drop rate has been " + (input > 0 ? "<font color=\"#00FF00\">increased</font>" : "<font color=\"#FF0000\">reduced</font>") + " by " + input + "%.");
                    Thread.sleep(TimeUnit.SECONDS.toMillis(1));
                } else if (params[1].equals("exp")) {
                    world.EXP_RATE = input;
                    if (input == 1)
                        world.sendServerMessage("Experience rate has been set to normal.");
                    else
                        world.sendServerMessage("Experience rate has been " + (input > 0 ? "<font color=\"#00FF00\">increased</font>" : "<font color=\"#FF0000\">reduced</font>") + " by " + input + "%.");
                    Thread.sleep(TimeUnit.SECONDS.toMillis(1));
                } else if (params[1].equals("rep")) {
                    world.REP_RATE = input;
                    if (input == 1)
                        world.sendServerMessage("Reputation rate has been set to normal.");
                    else
                        world.sendServerMessage("Reputation rate has been " + (input > 0 ? "<font color=\"#00FF00\">increased</font>" : "<font color=\"#FF0000\">reduced</font>") + " by " + input + "%.");
                    Thread.sleep(TimeUnit.SECONDS.toMillis(1));
                } else if (params[1].equals("cp")) {
                    world.CP_RATE = input;
                    if (input == 1)
                        world.sendServerMessage("Class Point rate has been set to normal.");
                    else
                        world.sendServerMessage("Class Point rate has been " + (input > 0 ? "<font color=\"#00FF00\">increased</font>" : "<font color=\"#FF0000\">reduced</font>") + " by " + input + "%.");
                    Thread.sleep(TimeUnit.SECONDS.toMillis(1));
                } else if (params[1].equals("all")) {
                    adminCommand(new String[]{"rates", "gold", Integer.toString(input)}, user, world, room);
                    adminCommand(new String[]{"rates", "coins", Integer.toString(input)}, user, world, room);
                    adminCommand(new String[]{"rates", "drop", Integer.toString(input)}, user, world, room);
                    adminCommand(new String[]{"rates", "exp", Integer.toString(input)}, user, world, room);
                    adminCommand(new String[]{"rates", "rep", Integer.toString(input)}, user, world, room);
                    adminCommand(new String[]{"rates", "cp", Integer.toString(input)}, user, world, room);
                }
            } catch (InterruptedException ex) {
            }
        } else if (cmd.equals(UserCommand.BAN)) {
            QueryResult userResult = world.db.getJdbc().query("SELECT id, Access, StaffRankID FROM users WHERE Name = ? FOR UPDATE", params[1]);
            if (userResult.next()) {
                int userId = userResult.getInt("id");
                int access = userResult.getInt("Access");
                int targetRankId = userResult.getInt("StaffRankID");
                StaffManager.Rank targetRank = world.staffManager.getRank(targetRankId);
                userResult.close();

                if (access <= 0) {
                    world.db.getJdbc().run("UPDATE users SET Access = 1 WHERE id = ?", userId);
                    SmartFoxServer.log.warning(user.getName() + " initiated unban : " + params[1].toLowerCase());

                    User client = world.zone.getUserByName(params[1].toLowerCase());
                    if (client != null) client.properties.put(Users.ACCESS, 1);

                    world.users.log(user, "Modban initiated", "User " + params[1].toLowerCase() + " unbanned by " + user.properties.get(Users.USERNAME) + ".");
                    world.send(new String[]{"server", "User " + params[1].toLowerCase() + " has been unbanned."}, user);
                } else {
                    if (targetRank != null && targetRank.isStaff
                            && world.staffManager.getPriority(user) <= targetRank.priority
                            && !world.staffManager.hasPermission(user, "staff.moderation.override_rank_protection")) {
                        throw new RequestExceptionMessage("You cannot ban a player with an equal or higher staff rank.");
                    }
                    world.db.getJdbc().run("UPDATE users SET Access = 0 WHERE id = ?", userId);
                    SmartFoxServer.log.warning(user.getName() + " initiated ban : " + params[1].toLowerCase());

                    User client = world.zone.getUserByName(params[1].toLowerCase());
                    if (client != null)
                        world.users.kick(client);

                    world.users.log(user, "Modban initiated", "User " + params[1].toLowerCase() + " banned by " + user.properties.get(Users.USERNAME) + ".");
                    world.send(new String[]{"server", "User " + params[1].toLowerCase() + " has been banned."}, user);
                }
            } else {
                userResult.close();
                throw new RequestExceptionMessage("Player \"" + params[1].toLowerCase() + "\" could not be found.");
            }
            userResult.close();
        } else if (cmd.equals(UserCommand.SEND_MAIL)) {
            sendMailboxMessage(params, user, world, false);
        } else if (cmd.equals(UserCommand.SEND_MAIL_ALL)) {
            sendMailboxMessage(params, user, world, true);
        } else if (cmd.equals(UserCommand.ADD_ACHIEVEMENT)) {
            new GetAchievement().process(new String[]{String.valueOf(params[1])}, user, world, room);
        } else if (cmd.equals(UserCommand.RELOAD_EXT)) {
            world.sendToUsers(new String[]{"server", "Server refresh command has been initiated by the administrators. This process might interrupt your actions. Cease all activities thou art engaged in for the hour of the hammer is upon us."});
            Object[] allRooms = world.zone.getRooms();
            for (Object obj : allRooms) {
                Room curRoom = (Room) obj;
                Map<Integer, MonsterAttack> monsters = (ConcurrentHashMap) room.properties.get(Rooms.MONSTERS);
                if (monsters.size() > 0) {
                    User[] arrUsers = curRoom.getAllUsers();
                    for (User playerInRoom : arrUsers) {
                        world.send(new String[]{"server", "The map \"" + curRoom.getName() + "\" is being rebuilt. You may join again in a few moments."}, playerInRoom);
                        world.rooms.basicRoomJoin(playerInRoom, "faroff");
                    }
                }
            }

            world.send(new String[]{"server", "Reloading extension requests.."}, user);
            world.scheduleTask(new Runnable() {
                public void run() {
                    String zoneName = "zone_master"; //zone_master
                    String extName = "zm";
                    Zone zone = SmartFoxServer.getInstance().getZone(zoneName);
                    if (zone != null) {
                        ExtensionManager em = zone.getExtManager();
                        em.reloadExtension(extName);
                        world.send(new String[]{"server", "All extension requests successfully reloaded."}, user);
                    }
                }
            }, 3, TimeUnit.SECONDS);
        } else if (cmd.equals(UserCommand.HELP)) {
            world.send(new String[]{"server", "/shutdown /shutdowncancel"}, user);
            world.send(new String[]{"server", "/restart /restartcancel"}, user);
            world.send(new String[]{"server", "/rates (exp, drop, rep, cp, gold, all) (multiplier)"}, user);
            world.send(new String[]{"server", "/srates"}, user);
            world.send(new String[]{"server", "/ban (username)"}, user);
            world.send(new String[]{"server", "/addachievement (id)"}, user);
            world.send(new String[]{"server", "/mail Player|Subject|Body|Rewards (owner/admin)"}, user);
            world.send(new String[]{"server", "/mailall Subject|Body|Rewards (owner/admin)"}, user);
        }
    }

    private void sendMailboxMessage(String[] params, User sender, World world, boolean broadcast) throws RequestExceptionMessage {
        if (params == null || params.length < 2) {
            throw new RequestExceptionMessage(broadcast
                    ? "Use /mailall Subject|Body|Rewards (rewards are optional)."
                    : "Use /mail Player|Subject|Body|Rewards (rewards are optional).");
        }

        String raw = String.join(" ", Arrays.copyOfRange(params, 1, params.length)).trim();
        String[] fields = raw.split("\\|", broadcast ? 3 : 4);
        String targetName = null;
        String subject;
        String body;
        String rewardSpec = "";

        if (broadcast) {
            if (fields.length < 2) {
                throw new RequestExceptionMessage("Use /mailall Subject|Body|Rewards (rewards are optional).");
            }
            subject = fields[0].trim();
            body = fields[1].trim();
            if (fields.length > 2) rewardSpec = fields[2].trim();
        } else {
            if (fields.length < 3) {
                throw new RequestExceptionMessage("Use /mail Player|Subject|Body|Rewards (rewards are optional).");
            }
            targetName = fields[0].trim();
            subject = fields[1].trim();
            body = fields[2].trim();
            if (fields.length > 3) rewardSpec = fields[3].trim();
        }

        if (subject.isEmpty() || body.isEmpty() || subject.length() > 160 || body.length() > 16000) {
            throw new RequestExceptionMessage("Mail needs a subject and body. Subject limit: 160 characters; body limit: 16,000.");
        }

        JSONArray attachments = buildMailboxAttachments(rewardSpec, world);
        String senderName = "Saerune Team";
        List<String[]> recipients = new ArrayList<String[]>();

        if (broadcast) {
            QueryResult result = world.db.getJdbc().query("SELECT id, Name FROM users WHERE Access > 0 ORDER BY id");
            while (result.next()) {
                recipients.add(new String[]{String.valueOf(result.getInt("id")), result.getString("Name")});
            }
            result.close();
        } else {
            QueryResult result = world.db.getJdbc().query("SELECT id, Name FROM users WHERE Name = ? LIMIT 1", targetName);
            if (!result.next()) {
                result.close();
                throw new RequestExceptionMessage("Player \"" + targetName + "\" could not be found.");
            }
            recipients.add(new String[]{String.valueOf(result.getInt("id")), result.getString("Name")});
            result.close();
        }

        int sent = 0;
        for (String[] recipient : recipients) {
            int recipientId = Integer.parseInt(recipient[0]);
            int mailId;

            // JdbcHelper exposes generated IDs only while its connection is held.
            world.db.getJdbc().holdConnection();
            try {
                world.db.getJdbc().run(
                        "INSERT INTO users_mail (UserID, Sender, Subject, Body, SentAt, ExpiresAt, IsRead, Attachments, Claimed) " +
                        "VALUES (?, ?, ?, ?, NOW(), NULL, 0, ?, 0)",
                        recipientId, senderName, subject, body, attachments.toString()
                );
                mailId = Long.valueOf(world.db.getJdbc().getLastInsertId()).intValue();
            } finally {
                world.db.getJdbc().releaseConnection();
            }

            if (mailId <= 0) {
                throw new RequestExceptionMessage("The mailbox message could not be saved.");
            }
            sent++;

            User online = world.zone.getUserByName(recipient[1].toLowerCase());
            if (online != null) {
                JSONObject mail = new JSONObject();
                mail.put("id", mailId);
                mail.put("from", senderName);
                mail.put("subj", subject);
                mail.put("sent", (int) (System.currentTimeMillis() / 1000L));
                mail.put("read", 0);
                mail.put("att", JSONArray.fromObject(attachments.toString()));

                JSONObject itemLookup = new JSONObject();
                for (int i = 0; i < attachments.size(); i++) {
                    JSONObject attachment = attachments.getJSONObject(i);
                    if ("item".equalsIgnoreCase(String.valueOf(attachment.get("t")))) {
                        int itemId = attachment.getInt("iid");
                        Item item = world.items.get(itemId);
                        if (item != null) {
                            itemLookup.put(String.valueOf(itemId), Item.getItemJSON(item));
                        }
                    }
                }

                JSONObject packet = new JSONObject();
                packet.put("cmd", "mailNew");
                packet.put("mail", mail);
                packet.put("items", itemLookup);
                world.send(packet, online);
            }
        }

        if (broadcast) {
            world.send(new String[]{"server", "Mailbox message delivered to " + sent + " account(s)."}, sender);
        } else {
            world.send(new String[]{"server", "Mailbox message sent to " + recipients.get(0)[1] + "."}, sender);
        }
        SmartFoxServer.log.info(sender.getName() + " sent mailbox message '" + subject + "' to " + sent + " account(s).");
    }

    private JSONArray buildMailboxAttachments(String rewardSpec, World world) throws RequestExceptionMessage {
        JSONArray attachments = new JSONArray();
        if (rewardSpec == null || rewardSpec.trim().isEmpty()) {
            return attachments;
        }

        String[] entries = rewardSpec.split(",");
        for (String entry : entries) {
            String[] parts = entry.trim().split(":");
            if (parts.length < 2) {
                throw new RequestExceptionMessage("Invalid mail reward '" + entry + "'.");
            }

            String type = parts[0].trim().toLowerCase();
            JSONObject attachment = new JSONObject();
            attachment.put("t", type);

            try {
                if ("item".equals(type)) {
                    if (parts.length != 3) throw new IllegalArgumentException();
                    int itemId = Integer.parseInt(parts[1]);
                    int quantity = Integer.parseInt(parts[2]);
                    Item item = world.items.get(itemId);
                    if (item == null || item.isTemporary() || quantity < 1 || quantity > 1000) {
                        throw new IllegalArgumentException();
                    }
                    attachment.put("iid", itemId);
                    attachment.put("q", quantity);
                    attachment.put("n", item.getName());
                } else if ("rep".equals(type)) {
                    if (parts.length != 3) throw new IllegalArgumentException();
                    int factionId = Integer.parseInt(parts[1]);
                    int quantity = Integer.parseInt(parts[2]);
                    if (factionId <= 1 || !world.factions.containsKey(factionId) || quantity < 1 || quantity > 100000000) {
                        throw new IllegalArgumentException();
                    }
                    attachment.put("fid", factionId);
                    attachment.put("q", quantity);
                    attachment.put("n", "Reputation");
                } else {
                    int quantity = Integer.parseInt(parts[1]);
                    if (parts.length != 2 || quantity < 1 || quantity > 100000000) {
                        throw new IllegalArgumentException();
                    }
                    if ("gold".equals(type)) {
                        attachment.put("n", "Gold");
                    } else if ("ac".equals(type)) {
                        attachment.put("n", "AC");
                    } else if ("xp".equals(type)) {
                        attachment.put("n", "XP");
                    } else if ("cp".equals(type)) {
                        attachment.put("n", "Class Points");
                    } else {
                        throw new IllegalArgumentException();
                    }
                    attachment.put("q", quantity);
                }
            } catch (Exception invalid) {
                throw new RequestExceptionMessage("Invalid mail reward '" + entry + "'. Use item:ItemID:Qty, rep:FactionID:Qty, or gold/ac/xp/cp:Qty.");
            }

            attachments.add(attachment);
        }
        return attachments;
    }

    private void moderatorCommand(String[] params, final User user, final World world, Room room) throws RequestExceptionMessage {
        String cmd = params[0];

        if (cmd.equals(UserCommand.MUTE)) {
            User client = world.zone.getUserByName(params[2].toLowerCase());
            if (client == null) return;

            int muteTimeInMinutes = Integer.parseInt(params[1]);

            if ((Integer) (user.properties.get(Users.DATABASE_ID)) != 1 && muteTimeInMinutes > 1440)
                throw new RequestExceptionMessage("Cannot mute more than 24 hours.");

            if (world.users.isMute(client))
                throw new RequestExceptionMessage("Player \"" + params[2].toLowerCase() + "\" is already muted.");

            SmartFoxServer.log.warning(user.getName() + " initiated mute : " + client.getName());
            world.users.mute(client, muteTimeInMinutes, Calendar.MINUTE);
            int seconds = world.users.getMuteTimeInSeconds(user);
            world.send(new String[]{"warning", world.users.getMuteMessage(seconds)}, client);
        } else if (cmd.equals(UserCommand.UNMUTE)) {
            User client = world.zone.getUserByName(params[1].toLowerCase());
            if (client == null) return;
            if (world.users.isMute(client)) {
                world.send(new String[]{"unmute"}, client);
                world.users.unmute(client);
            }
        } else if (cmd.equals(UserCommand.SERVER_RATES)) {
            world.send(new String[]{"server", "Experience: " + world.EXP_RATE}, user);
            world.send(new String[]{"server", "Reputation: " + world.REP_RATE}, user);
            world.send(new String[]{"server", "Gold: " + world.GOLD_RATE}, user);
            world.send(new String[]{"server", "Coins: " + world.COINS_RATE}, user);
            world.send(new String[]{"server", "Class Points: " + world.CP_RATE}, user);
            world.send(new String[]{"server", "Drop: " + world.DROP_RATE}, user);
        } else if (cmd.equals(UserCommand.KICK)) {
            User client = world.zone.getUserByName(params[1].toLowerCase());
            if (client == null) return;
            if (world.staffManager.isStaff(client)
                    && world.staffManager.getPriority(user) <= world.staffManager.getPriority(client)
                    && !world.staffManager.hasPermission(user, "staff.moderation.override_rank_protection"))
                throw new RequestExceptionMessage("You cannot kick a player with an equal or higher staff rank.");
            world.users.kick(client);
        } else if (cmd.equals(UserCommand.CLEAR)) {
            world.scheduleTask(new Runnable() {
                public void run() {
                    params[1] = params[1].toLowerCase();
                    String[] words = {"all", "item", "title", "map", "quest", "shop", "enhshop", "setting", "staff"};
                    if ((Arrays.asList(words).contains(params[1]))) {
                        world.send(new String[]{"server", "Retrieving database objects.."}, user);
                        world.retrieveDatabaseObject(params[1]);
                        world.send(new String[]{"server", "Server data cleared."}, user);
                    } else
                        world.send(new String[]{"server", "Unknown object type '" + params[1] + "', please type /help for more info."}, user);
                }
            }, 0L, TimeUnit.SECONDS);
        } else if (cmd.equals(UserCommand.EMOTE_ALL)) {
            User[] arrUsers = room.getAllUsers();
            for (User playerInRoom : arrUsers)
                world.sendToRoom(new String[]{"emotea", params[1], Integer.toString(playerInRoom.getUserId())}, playerInRoom, room);
        } else if (cmd.equals(UserCommand.PULL)) {
            User client = world.zone.getUserByName(params[1].toLowerCase());
            if (client == null)
                throw new RequestExceptionMessage("Player \"" + params[1].toLowerCase() + "\" could not be found.");

            if (world.staffManager.isStaff(client)
                    && world.staffManager.getPriority(user) <= world.staffManager.getPriority(client)
                    && !world.staffManager.hasPermission(user, "staff.moderation.override_rank_protection"))
                throw new RequestExceptionMessage("You cannot pull a player with an equal or higher staff rank.");

            Room clientRoom = world.zone.getRoom(client.getRoom());

            String userFrame = (String) user.properties.get(Users.FRAME);
            String userPad = (String) user.properties.get(Users.PAD);

            if (clientRoom.equals(room)) {
                if (!client.properties.get(Users.FRAME).equals(user.properties.get(Users.FRAME))) {
                    JSONObject mtc = new JSONObject();
                    mtc.put("cmd", "MoveToCellTrack");
                    mtc.put("bitSuccess", 1);
                    mtc.put("Frame", userFrame);
                    mtc.put("Cell", userPad);
                    world.send(mtc, client);
                } else {
                    int clientTx = (Integer) client.properties.get(Users.TX);
                    int tx = (Integer) user.properties.get(Users.TX);
                    int ty = (Integer) user.properties.get(Users.TY);

                    if (clientTx > tx)
                        tx -= 80;
                    else
                        tx += 80;

                    new Move().process(new String[]{Integer.toString(tx), Integer.toString(ty), "32"}, user, world, room);
                }
            } else {
                world.rooms.joinRoom(room, client, userFrame, userPad);
            }
        } else if (cmd.equals(UserCommand.YELL)) {
            if (params.length < 2 || params[1].trim().isEmpty()) {
                throw new RequestExceptionMessage("Please enter a message to broadcast.");
            }

            String username = user.getName();
            String message = params[1].trim();

            if (message.startsWith("@")) {
                world.sendServerMessage(message.substring(1));
            } else {
                StaffManager.Rank staffRank = world.staffManager.getRank(user);

                // Broadcast on the client's supported zone chat channel. The client does
                // not define a "world" chat channel, so using that name silently
                // drops the message. The zone channel still reaches every player
                // when sent to the zone's full channel list.
                world.send(new String[]{
                    "chatm",
                    "zone~" + message,
                    username,
                    "1"
                }, world.zone.getChannelList());

                SmartFoxServer.log.info("[STAFF BROADCAST] " + staffRank.name + " " + username + ": " + message);
            }

        } else if (cmd.equals(UserCommand.CHANGE_GENDER)) {
            new GenderSwap().process(params, user, world, room);
        } else if (cmd.equals(UserCommand.ADD_GOLD)) {
            int amount = Integer.parseInt(params[1]);

            if ((amount) > world.coreValues.get("intGoldCap").intValue())
                throw new RequestExceptionMessage("Cannot go more beyond " + world.toProperNumber(world.coreValues.get("intGoldCap").intValue()) + " currency.");
            else
                world.users.giveRewards(user, 0, amount, 0, 0, 0, -1, user.getUserId(), "p");
        } else if (cmd.equals(UserCommand.ADD_COIN)) {
            int amount = Integer.parseInt(params[1]);

            if ((amount) > world.coreValues.get("intCoinsCap").intValue())
                throw new RequestExceptionMessage("Cannot go more beyond " + world.toProperNumber(world.coreValues.get("intCoinsCap").intValue()) + " currency.");
            else
                world.users.giveRewards(user, 0, 0, amount, 0, 0, -1, user.getUserId(), "p");
        } else if (cmd.equals(UserCommand.ADD_CLASSPOINTS)) {
            int amount = Integer.parseInt(params[1]);

            if (amount > 302500)
                throw new RequestExceptionMessage("Cannot go more beyond 302,500 class points.");
            else
                world.users.giveRewards(user, 0, 0, 0, amount, 0, -1, user.getUserId(), "p");
        } else if (cmd.equals(UserCommand.ADD_XP)) {
            int amount = Integer.parseInt(params[1]);

            world.users.giveRewards(user, amount, 0,  0, 0, 0, -1, user.getUserId(), "p");
        } else if (cmd.equals(UserCommand.ADD_REPS)) {
            world.users.giveRewards(user, 0, 0, 0, 0, Integer.parseInt(params[2]), Integer.parseInt(params[1]), user.getUserId(), "p");
        } else if (cmd.equals(UserCommand.LEVEL)) {
            world.users.levelUp(user, Integer.parseInt(params[1]));
        } else if (cmd.equals(UserCommand.ITEM)) {
            int itemId = Integer.parseInt(params[1]);
            int quantity = Integer.parseInt(params[2]);

            Item item = world.items.getOrDefault(itemId, null);

            if (item == null)
                throw new RequestExceptionMessage("Unknown Items ID.");
            else if (quantity > item.getStack())
                throw new RequestExceptionMessage("Cannot go more beyond " + item.getStack() + " quantity.");
            else
                world.users.dropItem(user, itemId, quantity);
        } else if (cmd.equals(UserCommand.COUNT)) {
            world.send(new String[]{"server", world.zone.getUserCount() + " currently online right now."}, user);
        } else if (cmd.equals(UserCommand.HELP)) {
            world.send(new String[]{"server", "/kick (username)"}, user);
            world.send(new String[]{"server", "/mute (minutes) (username)"}, user);
            world.send(new String[]{"server", "/unmute (username)"}, user);
            world.send(new String[]{"server", "/clear (map, shop, quest, item, enhshop, setting, staff, all)"}, user);
            world.send(new String[]{"server", "/pull (username)"}, user);
            world.send(new String[]{"server", "/iay (message)"}, user);
            world.send(new String[]{"server", "/emoteall"}, user);
            world.send(new String[]{"server", "/count"}, user);
            world.send(new String[]{"server", "/item (item id) (quantity)"}, user);
            world.send(new String[]{"server", "/addgold, /addcp, /addxp, /addcoins (amount)"}, user);
            world.send(new String[]{"server", "/addreps (faction id) (amount)"}, user);
            world.send(new String[]{"server", "/level (level)"}, user);
            world.send(new String[]{"server", "/shop (shop id)"}, user);
            world.send(new String[]{"server", "/changegender"}, user);
        }
    }

}
