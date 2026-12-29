/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.requests.events.chat;

import aqworlds.db.model.Enhancement;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.party.PartyInfo;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import aqworlds.db.model.Item;

import java.nio.channels.SocketChannel;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import it.gotoandplay.smartfoxserver.extensions.ExtensionHelper;
import jdbchelper.QueryResult;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

/**
 *
 * @author Mystical
 */
public class Message implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
	    if ((Integer) user.properties.get(Users.PERMAMUTE_FLAG) > 0)
            throw new RequestExceptionMessage("You are muted! Chat privileges have been permanently revoked.");
        else if (world.users.isMute(user)) {
            int seconds = world.users.getMuteTimeInSeconds(user);
			throw new RequestExceptionMessage(world.users.getMuteMessage(seconds));
        } else {
            String channel = params[1].trim();
            String message = params[0].trim();

            for (String word : world.chatFilters.keySet()) {
                if (message.toLowerCase().contains(word.toLowerCase())) {
                    world.users.mute(user, world.chatFilters.get(word), 13);
                    int seconds = world.users.getMuteTimeInSeconds(user);
                    throw new RequestExceptionMessage(world.users.getMuteMessage(seconds));
                }
            }

            Pattern pattern = Pattern.compile("\\b(((ht|f)tp(s?)\\:\\/\\/|~\\/|\\/)|www.)(\\w+:\\w+@)?(([-\\w]+\\.)+(com|org|net|gov|mil|biz|info|mobi|name|aero|jobs|museum|travel|[a-z]{2}))(:[\\d]{1,5})?(((\\/([-\\w~!$+|.,=]|%[a-f\\d]{2})+)+|\\/)+|\\?|#)?((\\?([-\\w~!$+|.,*:]|%[a-f\\d{2}])+=?([-\\w~!$+|.,*:=]|%[a-f\\d]{2})*)(&(?:[-\\w~!$+|.,*:]|%[a-f\\d{2}])+=?([-\\w~!$+|.,*:=]|%[a-f\\d]{2})*)*)*(#([-\\w~!$+|.,*:=]|%[a-f\\d]{2})*)?\\b");
            String[] parts = message.split("\\s");
            String[] var34 = parts;
			int var10 = parts.length;
			
            String url;
			int Megaphone;
            for (int var11 = 0; var11 < var10; ++var11) {
                url = var34[var11];
                Matcher matcher = pattern.matcher(url.toLowerCase());
                if (matcher.matches()) {
                    int muteTimeInMinutes = 5;
                    world.users.mute(user, muteTimeInMinutes, 12);
                    Megaphone = world.users.getMuteTimeInSeconds(user);
                    world.send(new String[]{"warning", world.users.getMuteMessage(Megaphone)}, user);
                    throw new RequestExceptionMessage("Please refrain from posting this kind of message.", "warning");
                }
            }
			
			if (message.replaceAll("\\<[^>]*>", "").length() > 150) throw new RequestExceptionMessage("Unable to send. Your message is too long.", "warning");

            switch (channel) {
                case "world":
                    if ((Integer) user.properties.get(Users.ACCESS) <= 0)
                        throw new RequestExceptionMessage("Your account is currently disabled. Actions in-game are limited.", "warning");

                    for (Object temp : world.zone.getAllUsersInZone()) {
                        User tgt = ExtensionHelper.instance().getUserByChannel((SocketChannel) temp);
                        if (tgt == null) return;
                        world.send(new String[]{"chatm", "world~" + message, user.getName(), String.valueOf(1)}, tgt);
                    }
                    break;
                case "party":
                    int partyId = (Integer) user.properties.get(Users.PARTY_ID);
                    if (partyId < 0) throw new RequestExceptionMessage("You are not in a party.", "server");

                    PartyInfo pi = world.parties.getPartyInfo(partyId);
                    world.send(new String[]{"chatm", "party~" + message, user.getName(), String.valueOf(1)}, pi.getChannelList());
                    break;
                case "guild":
                    if ((Integer) user.properties.get(Users.GUILD_ID) <= 0) {
                        throw new RequestExceptionMessage("You are not in a guild.", "server");
                    }

                    JSONObject guildData = (JSONObject) user.properties.get(Users.GUILD);
                    JSONArray members = (JSONArray) guildData.get("ul");
                    if (members != null && members.size() > 0) {
                        for (Object o : members) {
                            JSONObject member = (JSONObject) o;
                            User client = world.zone.getUserByName(member.get("userName").toString().toLowerCase());
                            if (client != null) {

                                world.send(new String[]{"chatm", "guild~" + message, user.getName(), String.valueOf(1)}, client);
                            }
                        }
                    }
                    break;
                default:
                    int access = (Integer) user.properties.get(Users.ACCESS);
                    switch (access) {
                        case 40:
                            channel = "moderator";
                            break;
                        case 60:
                            channel = "administrator";
                            break;
                        case 100:
                            channel = "gm";
                            break;
                        default:
                            channel = "zone";
                    }

                    if (room == null) {
                        throw new RequestExceptionMessage("Unable to send chat message because the current room is unavailable.");
                    }

                    if (user.getRoom() != room.getId()) {
                        world.users.kick(user);
                        return;
                    }

                    String[] chatResponse = {
                        "chatm",
                        channel + "~" + message,
                        user.getName(),
                        String.valueOf(room.getId())
                    };

                    int delivered = 0;
                    boolean senderIncluded = false;

                    // Send through the same per-user response path used by world chat.
                    // This avoids relying on the room's raw channel list for chat delivery.
                    for (User recipient : room.getAllUsers()) {
                        if (recipient == null) {
                            continue;
                        }

                        if (recipient.getUserId() == user.getUserId()) {
                            senderIncluded = true;
                        }

                        world.send(chatResponse, recipient);
                        delivered++;
                    }

                    // Always echo the message to the sender, even if the room user
                    // snapshot did not include the current session.
                    if (!senderIncluded) {
                        world.send(chatResponse, user);
                        delivered++;
                    }

                    SmartFoxServer.log.info("[CHAT] Delivered room message to " + delivered
                        + " player(s) in room " + room.getName() + " (" + room.getId() + ").");
                    break;
            }

            world.applyFloodFilter(user, message);
        }
    }
	
}
