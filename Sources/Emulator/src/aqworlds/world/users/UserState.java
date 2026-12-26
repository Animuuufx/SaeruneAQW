/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */

package aqworlds.world.users;

import aqworlds.db.model.Aura;
import aqworlds.tasks.RemoveAura;
import aqworlds.world.avatars.State;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.User;

import java.util.concurrent.TimeUnit;

/**
 *
 * @author Mystical
 */
public class UserState extends State {

    private World world;
    private User user;

    public UserState(World world, User user, int maxHealth, int maxMana) {
        super(maxHealth, maxMana);
        this.world = world;
        this.user = user;
    }

    @Override
    public void die() {
        super.die();
        super.clearAuras();
        user.properties.put(Users.RESPAWN_TIME, System.currentTimeMillis());
        getDeathFeature();
    }

    private void getDeathFeature(){
        /** SET TO DEAD FOR RESPAWN **/
        world.db.getJdbc().run("UPDATE users SET DeathCount = 1 WHERE id = ?", user.properties.get(Users.DATABASE_ID));
    }

    @Override
    public RemoveAura applyAura(Aura aura) {
        RemoveAura ra = new RemoveAura(this.world, aura, this.user);

        ra.setRunning(this.world.scheduleTask(ra, aura.getDuration(), TimeUnit.SECONDS));
        addAura(ra);

        return ra;
    }

}
