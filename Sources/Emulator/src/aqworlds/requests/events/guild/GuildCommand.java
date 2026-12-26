//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.guild;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;

public class GuildCommand implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        switch (params[0]) {
            case "gc":
                (new GuildCreate()).process(params, user, world, room);
                break;
            case "gi":
                (new GuildInvite()).process(params, user, world, room);
                break;
            case "ga":
                (new GuildAccept()).process(params, user, world, room);
                break;
            case "gr":
                (new GuildRemove()).process(params, user, world, room);
                break;
            case "gdi":
                (new GuildDeclineInvite()).process(params, user, world, room);
                break;
            case "gp":
                (new GuildPromote()).process(params, user, world, room);
                break;
            case "gd":
                (new GuildDemote()).process(params, user, world, room);
                break;
            case "motd":
                (new GuildMOTD()).process(params, user, world, room);
                break;
            case "slots":
                (new GuildSlots()).process(params, user, world, room);
                break;
        }
    }
}
