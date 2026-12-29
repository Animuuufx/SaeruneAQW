/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.world.monsters;

import aqworlds.world.avatars.State;
import aqworlds.world.avatars.Damage;
import aqworlds.world.avatars.DamageType;
import aqworlds.db.model.Item;
import aqworlds.db.model.MapMonster;
import aqworlds.db.model.Monster;
import aqworlds.db.model.Skill;
import aqworlds.tasks.RemoveAura;
import aqworlds.tasks.DamageOverTime;
import aqworlds.db.model.Aura;
import aqworlds.db.model.AuraEffects;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import aqworlds.world.users.Stats;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.nio.channels.SocketChannel;
import java.util.Iterator;
import java.util.LinkedList;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

/**
 *
 * @author Mystical
 */
public class MonsterAttack implements Runnable {

    public ScheduledFuture<?> attacking;
    private World world;
    private MonsterState state;
    private MapMonster mapMonster;
    private Monster monster;
    private MonsterSkills skills;
    private Room room;

    public MonsterAttack(MapMonster mapMon, World world, Room room) {
        this.world = world;
        this.mapMonster = mapMon;
        this.monster = world.monsters.get(mapMon.getMonsterId());
        this.room = room;
        this.state = new MonsterState(world, this, this.monster.getHealth(), this.monster.getMana());
        this.skills = new MonsterSkills();

        for (int skillId : this.monster.skills)
            this.skills.addSkill(world.skills.get(skillId));
    }

    public void cancel() {
        if (!this.state.hasTargets()) {
            this.restore();
            this.attacking.cancel(false);
        }
    }

    @Override
    public void run() {
        if (this.state.isDead()) {
            this.attacking.cancel(false);
            return;
        }

        int userId = this.state.getRandomTarget();
        User user = SmartFoxServer.getInstance().getUserById(userId);

        if (user == null || (this.room.getId() != user.getRoom()) || !this.mapMonster.getFrame().equals(user.properties.get(Users.FRAME))) {
            this.state.removeTarget(userId);
            cancel();
        }
        else
            attack(user);
    }

    private boolean isDead() {
        if (this.state.isDead()) {
            if (this.attacking != null) this.attacking.cancel(true);
            return true;
        }
        return false;
    }

    private void attack(User user) {
        if (isDead() || this.state.isDisabled()) return;

        Stats stats = (Stats) user.properties.get(Users.STATS);
        Set<RemoveAura> userAuras = (Set<RemoveAura>) user.properties.get(Users.AURAS);
        State userState = (State) user.properties.get(Users.USER_STATE);

        DamageType type = Damage.evaluateDamageType(0.2, stats.get$tdo(), 0.2);
        int damage = Damage.getReducedDamage(Damage.getRandomDamage(type, this.monster.getMaxDmg(), this.monster.getMinDmg(), 0), userAuras);
        damage = applyIncomingDamageResistance(damage, stats);

        for (Object o : ((JSONObject) user.properties.get(Users.EQUIPMENT)).values()) {
            Item item = world.items.get(((JSONObject) o).getInt("ItemID"));
            if(item.getMeta() != null && item.getMeta().contains(":")) {
                for (String sMeta : item.getMeta().split(",")) {
                    String[] param = sMeta.split(":");
                    String metaType = param[0].toLowerCase();
                    double value = Double.parseDouble(param[1]);

                    if(metaType.equals("dmgtaken")) {
                        double reduction = 1 - value;
                        damage *= reduction > 0 ? reduction : 0;
                    }
                }
            }
        }
		
        this.state.increaseManaByPercent(0.02);
        userState.decreaseHealth(damage);

        if (userState.isDead()) {
            this.state.removeTarget(user.getUserId());
            cancel();
        }

        JSONObject p = new JSONObject().accumulate(user.getName(), userState.getData());
        JSONArray sara = new JSONArray().element(new JSONObject()
                .accumulate("actionResult", getAction(type, damage, user))
                .accumulate("iRes", 1));
        JSONObject m = new JSONObject().accumulate(String.valueOf(this.mapMonster.getMonMapId()), new JSONObject()
                .accumulate("intMP", this.state.getMana()));
        JSONObject ct = new JSONObject().accumulate("anims", new JSONArray()
                .element(getAnim(user)))
                .accumulate("p", p)
                .accumulate("m", m)
                .accumulate("cmd", "ct");

        world.send(ct, getUserChannelButOne(room, user.getUserId()));
        ct.accumulate("sara", sara);
        world.send(ct, user);

        cast(this.skills.getSkill());
    }
    
    private int applyIncomingDamageResistance(int damage, Stats stats) {
        if (damage <= 0) return damage;

        double multiplier = Math.max(0.0D, stats.get$cai());
        return Math.max(0, (int) Math.round(damage * multiplier));
    }

    private LinkedList<SocketChannel> getUserChannelButOne(Room room, int userId) {
        LinkedList<SocketChannel> list = new LinkedList<SocketChannel>();
        
        User[] usersInRoom = room.getAllUsersButOne(userId);
        
        for(User user : usersInRoom) {
            list.add(user.getChannel());
        }
        
        return list;
    }

    private void cast(Skill skill) {
        if (skill == null) return;
        if (skill.getMana() > this.state.getMana()) return;

        String targets = this.state.getRandomTargets(skill.getHitTargets());

        JSONObject p = new JSONObject();
        JSONArray a = new JSONArray();
        JSONArray auras = new JSONArray();

        for (String tgt : targets.split(",")) {
            int userId = Integer.parseInt(tgt.split(":")[1]);
            User user = SmartFoxServer.getInstance().getUserById(userId);

            if (user == null || (this.room.getId() != user.getRoom())) {
                this.state.removeTarget(userId);
                continue;
            }

            Stats stats = (Stats) user.properties.get(Users.STATS);
            Set<RemoveAura> userAuras = (Set<RemoveAura>) user.properties.get(Users.AURAS);
            State userState = (State) user.properties.get(Users.USER_STATE);

            DamageType type = Damage.evaluateDamageType(0.2, stats.get$tdo(), 0.2);
            int damage = (int) (Damage.evaluateAuras(Damage.evaluateAuras(Damage.getRandomDamage(type, this.monster.getMaxDmg(), this.monster.getMinDmg(), 0), userAuras), state.getAuras()) * skill.getDamage());
            damage = applyIncomingDamageResistance(damage, stats);

            this.state.increaseManaByPercent(0.02);
            userState.decreaseHealth(damage);

            if (userState.isDead()) {
                this.state.removeTarget(user.getUserId());
                cancel();
            }

            if (type == DamageType.HIT || type == DamageType.CRITICAL)
                applySkillAuras(user, skill, damage, auras);

            a.add(Damage.getDamageResult("m:" + this.mapMonster.getMonMapId(), tgt, damage, type));
            p.put(user.getName(), userState.getData());

            JSONArray sara = new JSONArray().element(new JSONObject()
                    .accumulate("actionResult", getAction(type, damage, user))
                    .accumulate("iRes", 1));

            JSONObject ct = new JSONObject().accumulate("p", p)
                    .accumulate("m", new JSONObject().accumulate(String.valueOf(this.mapMonster.getMonMapId()), new JSONObject()
                            .accumulate("intMP", this.state.getMana())))
                    .accumulate("sarsa", new JSONArray().element(new JSONObject()
                            .accumulate("cInf", "m:" + this.mapMonster.getMonMapId())
                            .accumulate("a", a)
                            .accumulate("iRes", 1)))
                    .accumulate("cmd", "ct")
                    .accumulate("a", auras)
                    .accumulate("anims", new JSONArray().element(getAnim(this.mapMonster.getFrame(), targets, skill)))
                    .accumulate("sara", sara);
            world.send(ct, room.getChannellList());
        }

        this.state.decreaseMana(skill.getMana());
    }

    private void applySkillAuras(User target, Skill skill, int damage, JSONArray auraMessages) {
        for (Map.Entry<Object, Object> entry : world.skillsAura.entries()) {
            if ((Integer) entry.getKey() != skill.getId()) continue;
            Aura aura = world.auras.get((Integer) entry.getValue());
            if (aura == null || !rollAura(aura)) continue;
            Set<RemoveAura> targetAuras = (Set<RemoveAura>) target.properties.get(Users.AURAS);
            RemoveAura existing = null;
            boolean immune = "i".equals(aura.getCategory());
            for (RemoveAura active : targetAuras) {
                Aura activeAura = active.getAura();
                if (activeAura == null) continue;
                if ("i".equals(activeAura.getCategory())) immune = true;
                if (activeAura.getId() == aura.getId()) existing = active;
            }
            JSONObject auraInfo = new JSONObject();
            auraInfo.put("cInf", "m:" + this.mapMonster.getMonMapId());
            auraInfo.put("cmd", "aura+");
            auraInfo.put("auras", aura.getAuraArray(existing == null));
            auraInfo.put("tInf", "p:" + target.getUserId());
            if (immune) {
                auraInfo.put("cmd", "aura*");
                auraMessages.add(auraInfo);
                continue;
            }
            RemoveAura applied = existing;
            if (applied != null) {
                long newDelay = applied.extendDelay();
                auraInfo.getJSONArray("auras").getJSONObject(0).put("dur", String.valueOf(newDelay));
            } else {
                applied = world.users.applyAura(target, aura);
                if (aura.effects != null && !aura.effects.isEmpty()) {
                    Stats targetStats = (Stats) target.properties.get(Users.STATS);
                    Set<AuraEffects> changed = new java.util.HashSet<AuraEffects>();
                    for (int effectId : aura.effects) {
                        AuraEffects effect = world.effects.get(effectId);
                        if (effect != null) {
                            targetStats.effects.add(effect);
                            changed.add(effect);
                        }
                    }
                    targetStats.update();
                    targetStats.sendStatChanges(targetStats, changed);
                }
                if ("d".equals(aura.getCategory())) {
                    DamageOverTime dot = new DamageOverTime(world, target, damage, "m:" + this.mapMonster.getMonMapId());
                    dot.setRunning(world.scheduleTask(dot, 2, TimeUnit.SECONDS, true));
                    applied.setDot(dot);
                }
                if ("clean".equals(aura.getCategory()))
                    world.users.clearTemporaryAuras(target);
            }
            auraMessages.add(auraInfo);
        }
    }

    private boolean rollAura(Aura aura) {
        double chance = aura.getChance();
        if (chance > 1.0D) chance /= 100.0D;
        return World.RANDOM.nextDouble() < Math.max(0.0D, Math.min(1.0D, chance));
    }

    private JSONObject getAction(DamageType type, int damage, User user) {
        JSONObject action = new JSONObject();
        action.put("hp", damage);
        action.put("cInf", "m:" + this.mapMonster.getMonMapId());
        action.put("tInf", "p:" + Integer.toString(user.getUserId()));
        action.put("type", type.toString());
        return action;
    }

    private JSONObject getAnim(String frame, String targets, Skill skill) {
        JSONObject anim = new JSONObject();
        anim.put("strFrame", frame);
        anim.put("cInf", "m:" + this.mapMonster.getMonMapId());
        anim.put("fx", skill.getEffects());
        anim.put("tInf", targets);
        anim.put("animStr", skill.getAnimation());

        if (!skill.getStrl().isEmpty())
            anim.put("strl", skill.getStrl());

        return anim;
    }

    private JSONObject getAnim(User user) {
        JSONObject anim = new JSONObject();
        anim.put("strFrame", user.properties.get(Users.FRAME));
        anim.put("cInf", "m:" + this.mapMonster.getMonMapId());
        anim.put("fx", "m");
        anim.put("tInf", "p:" + user.getUserId());
        anim.put("animStr", "Attack1,Attack2");
        return anim;
    }

    public void restore() {
        this.state.restore();

        JSONObject mtls = new JSONObject();
        mtls.put("cmd", "mtls");
        mtls.put("id", this.mapMonster.getMonMapId());
        mtls.put("o", this.state.getData());

        this.world.send(mtls, room.getChannellList());
    }

    public Room getRoom() {
        return room;
    }

    public synchronized void setAttacking(ScheduledFuture<?> attacking) {
        if (this.attacking == null || this.attacking.isDone()) {
            this.state.setState(2);
            this.attacking = attacking;
        } else
            attacking.cancel(true);
    }

    public Monster getMonster() {
        return monster;
    }

    public MapMonster getMapMonster() {
        return mapMonster;
    }

    public MonsterState getState() {
        return state;
    }
}