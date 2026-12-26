//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import aqworlds.world.World;

import java.text.ParseException;

public interface IRequest {
    void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage, RequestExceptionModal, ParseException;
}
