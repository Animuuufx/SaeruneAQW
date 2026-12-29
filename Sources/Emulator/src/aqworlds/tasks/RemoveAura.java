/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.tasks;

import aqworlds.world.monsters.MonsterAttack;
import aqworlds.db.model.Aura;
import aqworlds.db.model.AuraEffects;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import aqworlds.world.users.Stats;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.HashSet;
import java.util.Set;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;

import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

/**
 *
 * @author Mystical
 */
public class RemoveAura implements Runnable, CancellableTask {

    private World world;
    private Aura aura;
    private DamageOverTime dot;
    private ScheduledFuture<?> running;
    private User user;
    private MonsterAttack ai;
    private int charges = -1;
    private boolean doubleDamage;

    public RemoveAura(World world, Aura aura, MonsterAttack ai) {
        this.world = world;
        this.aura = aura;
        this.ai = ai;
    }

    public RemoveAura(World world, Aura aura, User user) {
        this.world = world;
        this.aura = aura;
        this.user = user;
    }

    @Override
    public void run() {
        System.out.println("RemoveAura > " + aura.getName());

        JSONObject ct = new JSONObject();
        JSONArray a = new JSONArray();
        JSONObject o = new JSONObject();
        JSONObject auraInfo = new JSONObject();

        if (!this.aura.getCategory().isEmpty() && !this.aura.getCategory().equals("d")) {
            auraInfo.put("cat", this.aura.getCategory());
            if (this.aura.getCategory().equals("stun"))
                auraInfo.put("s", "s");
        }

        auraInfo.put("nam", aura.getName());

        o.put("cmd", "aura-");
        o.put("aura", auraInfo);

        if (this.user != null)
            o.put("tInf", "p:" + this.user.getUserId());
        else if (this.ai != null)
            o.put("tInf", "m:" + this.ai.getMapMonster().getMonMapId());

        a.add(o);

        ct.put("cmd", "ct");
        ct.put("a", a);

        //Process depending on type
        if (this.user != null) {
            Set<RemoveAura> auras = (Set<RemoveAura>) user.properties.get(Users.AURAS);
            if (auras != null) auras.remove(this);
            aqworlds.world.users.UserState userState = (aqworlds.world.users.UserState) user.properties.get(Users.USER_STATE);
            if (userState != null) userState.removeAura(this);
            if (this.aura.effects != null && !this.aura.effects.isEmpty()) {
                Stats stats = (Stats) user.properties.get(Users.STATS);
                Set<AuraEffects> changedEffects = new HashSet<AuraEffects>();

                for (int effectId : this.aura.effects) {
                    AuraEffects effect = world.effects.get(effectId);
                    if (effect != null) changedEffects.add(effect);
                }

                stats.effects.clear();
                if (auras != null) {
                    for (RemoveAura activeAura : auras) {
                        Aura active = activeAura.getAura();
                        if (active == null || active.effects == null) continue;
                        for (int effectId : active.effects) {
                            AuraEffects effect = world.effects.get(effectId);
                            if (effect != null) {
                                stats.effects.add(effect);
                                changedEffects.add(effect);
                            }
                        }
                    }
                }

                stats.update();
                stats.sendStatChanges(stats, changedEffects);
            }

            this.world.send(ct, this.world.zone.getRoom(this.user.getRoom()).getChannellList());

        } else if (this.ai != null) {
            this.ai.getState().removeAura(this);
            this.world.send(ct, this.ai.getRoom().getChannellList());
        }

        if (this.dot != null)
            this.dot.cancel();
    }

    @Override
    public void cancel() {
        if (this.dot != null)
            this.dot.cancel();
		
        if (this.running != null)
            this.running.cancel(false);
    }

    @Override
    public void setRunning(ScheduledFuture<?> running) {
        this.running = running;
    }

    public Aura getAura() {
        return aura;
    }

    public void setCharges(int charges) { this.charges = charges; }

    public boolean consumeCharge() {
        if (this.charges < 0) return false;
        if (this.charges > 0) this.charges--;
        return this.charges == 0;
    }

    public void setDoubleDamage(boolean doubleDamage) { this.doubleDamage = doubleDamage; }

    public boolean isDoubleDamage() { return this.doubleDamage; }

    public void setDot(DamageOverTime dot) {
        this.dot = dot;
    }

    public DamageOverTime getDot() { return this.dot; }

    @Override
    public int hashCode() {
        return this.aura.getId();
    }

    @Override
    public boolean equals(Object obj) {
        if (obj == null) return false;
        if (getClass() != obj.getClass()) return false;
        final RemoveAura other = (RemoveAura) obj;
        return this.aura.getId() == other.aura.getId();
    }

    public long extendDelay() {
        long remaining = running.getDelay(TimeUnit.SECONDS);

        if (aura == null) return remaining;

        long newDelay = remaining + aura.getDuration();

        System.out.println("Duration : " + aura.getDuration());
        System.out.println("Remaining: " + remaining);
        System.out.println("New Delay: " + newDelay);

        running.cancel(false);

        running = this.world.scheduleTask(this, newDelay, TimeUnit.SECONDS);

        return newDelay;
    }

}
