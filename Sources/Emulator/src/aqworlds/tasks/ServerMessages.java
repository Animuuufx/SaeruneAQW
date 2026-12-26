//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by Fernflower decompiler)
//

package aqworlds.tasks;

import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.List;
import java.util.Random;

public class ServerMessages implements Runnable {
    private World world;
    private Random rand;

    public ServerMessages(World world) {
        this.world = world;
        this.rand = new Random(System.currentTimeMillis());
        SmartFoxServer.log.info("Server messages event initialized.");
    }

    private User getRandomUser() {
        List users = this.world.zone.getUserList();
        User user = (User)users.get(this.rand.nextInt(users.size()));
        return !user.isAdmin() && !user.isModerator() ? user : this.getRandomUser();
    }

    public void run() {
        String Message = world.db.getJdbc().queryForString("SELECT message from settings_messages order by rand() limit 1");
        this.world.sendToUsers(new String[]{"moderator", Message});
    }
}
