/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.requests.events.player;

import aqworlds.config.ConfigData;
import aqworlds.world.monsters.MonsterAttack;
import aqworlds.world.avatars.State;
import aqworlds.world.users.UserState;
import aqworlds.world.avatars.Damage;
import aqworlds.world.avatars.DamageType;
import aqworlds.db.model.*;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.tasks.DamageOverTime;
import aqworlds.tasks.RemoveAura;
import aqworlds.world.rooms.Rooms;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import aqworlds.world.users.Stats;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import it.gotoandplay.smartfoxserver.extensions.ExtensionHelper;
import jdbchelper.NoResultException;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;

/**
 *
 * @author Mystical
 */
public class Action implements IRequest {

    private World world;
    private Room room;
    private User user;
    private State state;
    private Stats stats;
    private Set<RemoveAura> userAuras;
    private Area area;

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        this.world = world;
        this.user = user;
        this.room = room;
        this.state = (State) user.properties.get(Users.USER_STATE);
        this.stats = (Stats) user.properties.get(Users.STATS);
        this.userAuras = (Set<RemoveAura>) user.properties.get(Users.AURAS);
        this.area = world.areas.get(room.getName().split("-")[0]);

        int actId = Integer.parseInt(params[0]);
        String skillReference = getSkillReference(params[1]);

        String tInf = parseTargetInfo(params[1]);
        String[] targets = tInf.split(",");
        Skill skill = getSkill(skillReference);

        if (state.isDead()) return;
        if (hasDuplicates(targets)) return;
        if (skill == null) return;

        long now = System.currentTimeMillis();

        if (user.properties.get(Users.PERFECT_TIMINGS) != null && !skill.getReference().equals("aa")) {
            long remain = (Long) user.properties.get(Users.PERFECT_TIMINGS) + skill.getCooldown() - (skill.getCooldown() / 2) - 500L;
            int requestBotCounter = (Integer) user.properties.get(Users.REQUEST_BOTTING_COUNTER);

            if (requestBotCounter == 0 || remain > now) {
                user.properties.put(Users.REQUEST_BOTTING_COUNTER, 0);
            } else if (requestBotCounter >= ConfigData.ANTI_REQUESTFLOOD_REQUEST_COUNTER_MAX) {
                SmartFoxServer.log.warning(user.getName() + " is suspected of botting");
                world.users.kick(user);
            } else {
                user.properties.put(Users.REQUEST_BOTTING_COUNTER, requestBotCounter + 1);
            }
        }

        if (user.properties.get(skill.getReference()) != null) {
            long remain = (Long) user.properties.get(skill.getReference()) + skill.getCooldown() - (skill.getCooldown() / 2) - 500L;

            int requestWarnCounter = (Integer) user.properties.get(Users.REQUEST_WARNINGS_COUNTER);

            if (remain > now) {
                user.properties.put(Users.REQUEST_WARNINGS_COUNTER, requestWarnCounter + 1);
                throw new RequestExceptionMessage("Action taken too quickly, try again in a moment.");
            }

            user.properties.put(Users.REQUEST_WARNINGS_COUNTER, 0);
        }

        JSONObject ct = new JSONObject();
        JSONArray auras = new JSONArray();
        JSONArray a = new JSONArray();
        JSONObject p = new JSONObject();
        JSONObject m = new JSONObject();

        String fromTarget = "p:" + user.getUserId();
        boolean landedMonsterHit = false;

        // Pay the skill cost first. Mana regeneration is awarded below only
        // after at least one monster target has actually been hit.
        state.decreaseMana(skill.getMana());

        Map<Integer, MonsterAttack> monsters = (ConcurrentHashMap<Integer, MonsterAttack>) room.properties.get(Rooms.MONSTERS); //get monsters in room

        Item weapon = (Item) user.properties.get(Users.ITEM_WEAPON);

        for (String target : targets) {
            DamageType type = DamageType.NONE;
            int damage = 0;
            double effectDamage = 0.0;
            boolean supportTarget = "f".equals(skill.getTarget()) || "s".equals(skill.getTarget());
            boolean auraOnlySupport = supportTarget && world.skillsAura.containsKey(skill.getId());
            RemoveAura preparedStrikeAura = "aa".equals(skill.getReference())
                    ? findAura(this.userAuras, "Prepared Strike") : null;
            boolean preparedStrike = preparedStrikeAura != null;
            boolean targetResolved = false;

            String tgtType = target.split(":")[0];
            int tgtId = Integer.parseInt(target.split(":")[1]);

            if (tgtType.equals("m")) {
                // Friendly and self-targeted skills must never be redirected
                // to monsters by a forged client packet.
                if (supportTarget) continue;

                MonsterAttack ai = monsters.get(tgtId);

                if (ai == null) continue;

                targetResolved = true;
                type = preparedStrike ? DamageType.CRITICAL
                        : Damage.evaluateDamageType((1 - world.coreValues.get("baseMiss")) + stats.get$thi(), 0.2, stats.get$tcr());
                damage = (int) (Damage.getRandomDamage(type, stats.getMaxDmg(), stats.getMinDmg(), weapon.getDPS()) * skill.getDamage());
                damage = Damage.evaluateAuras(Damage.evaluateAuras(damage, ai.getState().getAuras()), userAuras);
                damage = Math.max(0, (int) Math.round(damage * Math.max(0.0D, stats.get$cao())));

                for (Object o : ((JSONObject) user.properties.get(Users.EQUIPMENT)).values()) {
                    Item item = world.items.get(((JSONObject) o).getInt("ItemID"));
                    if(item.getMeta() != null && item.getMeta().contains(":")) {
                        for (String sMeta : item.getMeta().split(",")) {
                            String[] param = sMeta.split(":");
                            String metaType = param[0].toLowerCase();
                            double value = Double.parseDouble(param[1]);

                            if(metaType.equals("dmgall"))
                                effectDamage += value;
                        }
                    }
                }

                if(effectDamage > 0) damage += (int) (damage * ((effectDamage * 100.D) / 100.D));

                if (ai.getMonster().getDamageReduction() > 0)
                    damage = (int) ((double) damage * (1.0D - (ai.getMonster().getDamageReduction())));

                if (preparedStrike && preparedStrikeAura.isDoubleDamage())
                    damage = Math.max(0, damage * 2);

                ai.getState().addTarget(user.getUserId());
                ai.getState().decreaseHealth(damage);

                if (damage > 0 && (type == DamageType.HIT || type == DamageType.CRITICAL)) {
                    landedMonsterHit = true;
                }

                if (ai.getState().isDead()) {

                    if (area.isPvP()) {
                        world.rooms.relayPvPEvent(ai, (Integer) user.properties.get(Users.PVP_TEAM));
                        ct.put("pvp", world.rooms.getPvPResult(room));
                    }

                    Set<Integer> monTargets = ai.getState().getTargets();

                    for (int userId : monTargets) {
                        User userTgt = ExtensionHelper.instance().getUserById(userId);
                        if (userTgt != null) {
                            state.setState(Users.STATE_NORMAL);
                            world.users.regen(user);

                            JSONObject userData = new JSONObject();
                            userData.put("intState", 1);
                            p.put(userTgt.getName(), userData);
                        }
                    }
                } else {
                    state.setState(Users.STATE_COMBAT);
                    if (!ai.getState().isDead() || !ai.getState().isDisabled())
                        ai.setAttacking(world.scheduleTask(ai, (long) ai.getMonster().getSpeed() <= 1 ? 1500 : ai.getMonster().getSpeed(), TimeUnit.MILLISECONDS, true));

                    if (world.skillsAura.containsKey(skill.getId()) && (type == DamageType.HIT || type == DamageType.CRITICAL)) {
                        for (Map.Entry<Object, Object> entry : world.skillsAura.entries()) {
                            int skillId = (Integer) entry.getKey();
                            int auraId = (Integer) entry.getValue();
                            Aura aura = world.auras.get(auraId);
                            if (skill.getId() == skillId && aura != null && rollAura(aura))
                                auras.add(applyAura(world, ai, auraId, fromTarget, damage));
                        }
                    }
                }

                m.accumulate(String.valueOf(ai.getMapMonster().getMonMapId()), ai.getState().getData()
                        .accumulate("targets", ai.getState().getTargets()));
            }

            if (tgtType.equals("p")) {
                User userTgt = ExtensionHelper.instance().getUserById(tgtId);
                if (userTgt == null) continue;

                if (!user.properties.get(Users.FRAME).equals(userTgt.properties.get(Users.FRAME))) return;

                // A self-targeted skill must remain on its caster. Friendly
                // targets in PvP must be on the caster's team.
                if ("s".equals(skill.getTarget()) && userTgt.getUserId() != user.getUserId()) continue;

                if ("f".equals(skill.getTarget()) && area.isPvP()) {
                    Integer sourceTeam = (Integer) user.properties.get(Users.PVP_TEAM);
                    Integer targetTeam = (Integer) userTgt.properties.get(Users.PVP_TEAM);
                    if (sourceTeam == null || targetTeam == null || !sourceTeam.equals(targetTeam)) continue;
                }

                Set<RemoveAura> userTgtAuras = (Set<RemoveAura>) userTgt.properties.get(Users.AURAS);
                Stats userStats = (Stats) userTgt.properties.get(Users.STATS);
                UserState userState = (UserState) userTgt.properties.get(Users.USER_STATE);

                if (supportTarget) {
                    // Mapped support skills apply their aura only. Fortune's
                    // negative Damage value is a legacy marker, not a heal.
                    type = DamageType.HIT;
                    if (!auraOnlySupport && skill.getDamage() < 0) {
                        damage = (int) (Damage.getRandomDamage(type, stats.getMaxDmg(), stats.getMinDmg(), weapon.getDPS()) * skill.getDamage());
                        damage = Damage.evaluateAuras(Damage.evaluateAuras(damage, userAuras), userTgtAuras);

                        if (world.users.itemEffect(user) > 0) {
                            damage *= (Double) world.users.itemEffect(user);
                        }

                        processUser(userTgt, damage);
                    }
                } else {
                    type = skill.getDamage() > 0
                            ? (preparedStrike ? DamageType.CRITICAL
                                : Damage.evaluateDamageType((1 - world.coreValues.get("baseMiss")) + stats.get$thi(), userStats.get$tdo(), stats.get$tcr()))
                            : DamageType.HIT;
                    damage = (int) (Damage.getRandomDamage(type, stats.getMaxDmg(), stats.getMinDmg(), weapon.getDPS()) * skill.getDamage());
                    damage = Damage.evaluateAuras(Damage.evaluateAuras(damage, userAuras), userTgtAuras);
                    damage = Math.max(0, (int) Math.round(damage * Math.max(0.0D, stats.get$cao())));

                    if (world.users.itemEffect(user) > 0) {
                        damage *= (Double) world.users.itemEffect(user);
                    }

                    if (damage > 0) {
                        double incomingMultiplier = Math.max(0.0D, userStats.get$cai());
                        damage = Math.max(0, (int) Math.round(damage * incomingMultiplier));
                    }
                    if (preparedStrike && preparedStrikeAura.isDoubleDamage())
                        damage = Math.max(0, damage * 2);

                    processUser(userTgt, damage);
                    targetResolved = true;

                    if (damage < 0) type = DamageType.HIT;
                    else if (damage == 0) type = DamageType.MISS;
                    else if (userState.getHealth() <= 0) userState.setState(Users.STATE_DEAD);
                    else if (userState.getHealth() > 0) userState.setState(Users.STATE_COMBAT);
                }

                if (area.isPvP()) ct.put("pvp", world.rooms.getPvPResult(room));

                // Aura handling is shared by hostile attacks, friendly buffs,
                // and self buffs. A buff still succeeds even though it deals
                // no direct damage.
                if (world.skillsAura.containsKey(skill.getId()) && (type == DamageType.HIT || type == DamageType.CRITICAL)) {
                    for (Map.Entry<Object, Object> entry : world.skillsAura.entries()) {
                        int skillId = (Integer) entry.getKey();
                        int auraId = (Integer) entry.getValue();

                        Aura aura = world.auras.get(auraId);
                        if (skill.getId() == skillId && aura != null && rollAura(aura))
                            auras.add(applyAura(world, userTgt, auraId, fromTarget, damage));
                    }
                }

                p.put(userTgt.getName(), userState.getData());
            }

            if (preparedStrikeAura != null && targetResolved)
                consumePreparedStrike(preparedStrikeAura);

            // Buff-only f/s skills acknowledge the action through sarsa but
            // must not create a hit/damage result for their friendly target.
            if (!supportTarget || (!auraOnlySupport && skill.getDamage() < 0)) {
                a.add(Damage.getDamageResult(fromTarget, target, damage, type));
            }
        }

        if (landedMonsterHit) {
            // Preserve the INT-based mana scaling while avoiding nextInt(0)
            // and guaranteeing that a successful hit restores at least 1 MP.
            int manaRegenMax = Math.max(1, (int) Math.ceil(stats.get$INT() + (stats.get_INT() / 2.0D)));
            int manaGain = World.RANDOM.nextInt(manaRegenMax) + 1;
            state.increaseMana(manaGain);
        }

        if (!p.containsKey(user.getName())) p.put(user.getName(), state.getData());
        if (state.isNeutral()) world.users.regen(user);

        JSONArray sarsa = new JSONArray().element(new JSONObject()
                .accumulate("cInf", fromTarget)
                .accumulate("a", a)
                .accumulate("actID", actId)
                .accumulate("iRes", 1)
        );

        if (!m.isEmpty())
            ct.put("m", m);

        if (!auras.isEmpty())
            ct.put("a", auras);

        ct.put("p", p);
        ct.put("cmd", "ct");
        ct.put("anims", getAnims(skill, tInf));

        if (area.isPvP()) {
            ct.put("sarsa", sarsa);
            world.sendToRoom(ct, user, room);
        } else {
            world.sendToRoomButOne(ct, user, room);
            ct.put("sarsa", sarsa);
            world.send(ct, user);
        }

        user.properties.put(skill.getReference(), System.currentTimeMillis());
        user.properties.put(Users.PERFECT_TIMINGS, System.currentTimeMillis());
    }

    private RemoveAura findAura(Set<RemoveAura> auras, String auraName) {
        if (auras == null) return null;
        for (RemoveAura removeAura : auras) {
            Aura aura = removeAura.getAura();
            if (aura != null && auraName.equalsIgnoreCase(aura.getName())) return removeAura;
        }
        return null;
    }

    private boolean hasAura(User target, String auraName) {
        return findAura((Set<RemoveAura>) target.properties.get(Users.AURAS), auraName) != null;
    }

    private boolean rollAura(Aura aura) {
        double chance = aura.getChance();
        if (chance > 1.0D) chance /= 100.0D;
        return World.RANDOM.nextDouble() < Math.max(0.0D, Math.min(1.0D, chance));
    }

    private void consumePreparedStrike(RemoveAura aura) {
        if (aura.consumeCharge()) {
            aura.run();
            aura.cancel();
        }
    }

    private Skill getSkill(String skillReference) {
        Map<String, Integer> skills = (Map<String, Integer>) user.properties.get(Users.SKILLS);

        Skill skill = world.skills.get(skills.get(skillReference));
        try {
            int rank = Users.getRankFromPoints((Integer) user.properties.get(Users.CLASS_POINTS));

            if ((rank < 2 && skill.getReference().equals("a2")) || (rank < 3 && skill.getReference().equals("a3")) || (rank < 5 && skill.getReference().equals("a4"))) {
                world.users.log(user, "Packet Edit [Action]", "Using a skill when designated rank is not yet achieved.");
            }

            if (skill.getReference().equals("i1")) {
                int itemId = world.db.getJdbc().queryForInt("SELECT id FROM items WHERE Meta = ?", skill.getId());
                if (!world.users.turnInItem(user, itemId, 1))
                    world.users.log(user, "Packet Edit [Action]", "TurnIn failed when using potions.");
            }

        } catch (NoResultException nre) {
            throw new UnsupportedOperationException("Unassigned skill ID: " + skillReference);
        }

        return skill;
    }

    private JSONArray getAnims(Skill skill, String tInf) {
        JSONObject anim = new JSONObject()
                .accumulate("strFrame", user.properties.get(Users.FRAME))
                .accumulate("cInf", "p:" + user.getUserId())
                .accumulate("fx", skill.getEffects())
                .accumulate("tInf", tInf)
                .accumulate("animStr", skill.getAnimation());

        if (!skill.getStrl().isEmpty())
            anim.put("strl", skill.getStrl());

        return new JSONArray().element(anim);
    }

    private void processUser(User userTgt, int damage) {
        UserState userState = (UserState) userTgt.properties.get(Users.USER_STATE);

        if(damage > 0) state.setState(Users.STATE_COMBAT);

        userState.decreaseHealth(damage);

        if (userState.isDead()) {
            state.setState(Users.STATE_NORMAL);

            world.db.getJdbc().run("UPDATE users SET DeathCount = (DeathCount + 1) WHERE id = ?", userTgt.properties.get(Users.DATABASE_ID));
            world.db.getJdbc().run("UPDATE users SET KillCount = (KillCount + 1) WHERE id = ?", user.properties.get(Users.DATABASE_ID));

            if (area.isPvP()) {
                userTgt.properties.put(Users.PVP_DEATHS, (Integer) userTgt.properties.get(Users.PVP_DEATHS) + 1);
                user.properties.put(Users.PVP_KILLS, (Integer) user.properties.get(Users.PVP_KILLS) + 1);
                switch (room.getName().split("-")[0]){
                    default:
                        world.rooms.addPvPScore(room, 1000, (Integer) user.properties.get(Users.PVP_TEAM));
                        break;
                }
            }
        }
    }

    private boolean hasDuplicates(String[] targets) {
        List inputList = Arrays.asList(targets);
        Set inputSet = new HashSet(inputList);
        if (inputSet.size() < inputList.size()) {
            world.db.getJdbc().run("UPDATE users SET Access = 0, PermamuteFlag = 1 WHERE id = ?", user.properties.get(Users.DATABASE_ID));
            world.users.kick(user);
            world.users.log(user, "Packet Edit [gar]", "Attack packet hack.");
            return true;
        }
        return false;
    }

    private JSONObject applyAura(World world, MonsterAttack ai, int auraId, String fromTarget, int damage) {
        JSONObject aInfo = new JSONObject();

        Aura aura = world.auras.get(auraId);
        if (aura == null) return aInfo;
        boolean auraExists = ai.getState().hasAura(aura.getId());

        aInfo.put("cInf", fromTarget);
        aInfo.put("cmd", "aura+");
        aInfo.put("auras", aura.getAuraArray(!auraExists));
        aInfo.put("tInf", "m:" + ai.getMapMonster().getMonMapId());

        if (ai.getMonster().isImmune()) {
            aInfo.put("cmd", "aura*");
            return aInfo;
        } else if (aura.getCategory().equals("i")){
            aInfo.put("cmd", "aura*");
            return aInfo;
        } else if (auraExists) {
            RemoveAura ra = ai.getState().getAura(auraId);

            if (ra == null) return aInfo;

            long newDelay = ra.extendDelay();

            JSONArray auras = aInfo.getJSONArray("auras");

            if (auras != null)
            {
                JSONObject auraInfo = auras.getJSONObject(0);

                if (auraInfo != null)
                {
                    auraInfo.put("dur", String.valueOf(newDelay));
                }
            }

            return aInfo;
        } else if (aura.getCategory().equals("clean")){
            ai.getState().clearAuras();
        } else {
            RemoveAura ra = ai.getState().applyAura(aura);

            if (aura.getCategory().equals("d")) {
                DamageOverTime dot = new DamageOverTime(world, ai, damage, fromTarget);

                dot.setRunning(world.scheduleTask(dot, 2, TimeUnit.SECONDS, true));
                ra.setDot(dot);
            }

        }
        return aInfo;
    }

    private Boolean validateAura (Aura aura, int damage) {
        boolean State;

        if (aura.getCategory().equals("d") && damage > 0)  //DoT
            State = true;
        else if (aura.getCategory().equals("d") && damage < 0)  // HoT
            State = false;
        else if (aura.getCategory().equals("debuff") || aura.getCategory().equals("stun") || aura.getCategory().equals("silence") || aura.getCategory().equals("stone") || aura.getCategory().equals("freeze"))
            State = true;
        else
            State = false;

        return State;
    }

    private JSONObject applyAura(World world, User userTgt, int auraId, String fromTarget, int damage) {
        JSONObject aInfo = new JSONObject();
        Aura aura = world.auras.get(auraId);
        if (aura == null) return aInfo;
        boolean auraExists = world.users.hasAura(userTgt, aura.getId());

        aInfo.put("cInf", fromTarget);
        aInfo.put("cmd", "aura+");
        aInfo.put("auras", aura.getAuraArray(!auraExists));
        aInfo.put("tInf", "p:" + userTgt.getUserId());

        Set<RemoveAura> targetAuras = (Set<RemoveAura>) userTgt.properties.get(Users.AURAS);
        for (RemoveAura ra : targetAuras) {
            Aura targetAura = ra.getAura();
            if (targetAura.getCategory().equals("i")) {
                aInfo.put("cmd", "aura*");
                return aInfo;
            }

            int targetAuraDamage = ra.getDot() == null ? 0 : ra.getDot().getDamage();
            if (aura.getCategory().equals("removedebuff") && validateAura(targetAura, targetAuraDamage))
                world.users.removeAura(userTgt, ra);
            if (aura.getCategory().equals("removebuff") && !validateAura(targetAura, targetAuraDamage))
                world.users.removeAura(userTgt, ra);

        }

        if (auraExists)
        {
            RemoveAura ra = findAura(targetAuras, aura.getName());
            if (ra == null) return aInfo;
            long newDelay = ra.extendDelay();
            if (aura.getName().equalsIgnoreCase("Prepared Strike")) {
                ra.setCharges(2);
                ra.setDoubleDamage(hasAura(userTgt, "On Guard"));
            }

            JSONArray auras = aInfo.getJSONArray("auras");

            if (auras != null)
            {
                JSONObject auraInfo = auras.getJSONObject(0);

                if (auraInfo != null)
                {
                    auraInfo.put("dur", String.valueOf(newDelay));
                }
            }

            return aInfo;
        }

        RemoveAura ra = world.users.applyAura(userTgt, aura);
        if (aura.getName().equalsIgnoreCase("Prepared Strike")) {
            ra.setCharges(2);
            ra.setDoubleDamage(hasAura(userTgt, "On Guard"));
        }
        if (!aura.effects.isEmpty()) {
            Stats userStats = (Stats) userTgt.properties.get(Users.STATS);
            Set<AuraEffects> auraEffects = new HashSet<AuraEffects>();
            for (int effectId : aura.effects) {
                AuraEffects ae = world.effects.get(effectId);
                userStats.effects.add(ae);
                auraEffects.add(ae);
            }
            userStats.update();
            userStats.sendStatChanges(userStats, auraEffects);
        }

        if (aura.getCategory().equals("d")) {
            DamageOverTime dot = new DamageOverTime(world, userTgt, damage, fromTarget);

            dot.setRunning(world.scheduleTask(dot, 2, TimeUnit.SECONDS, true));
            ra.setDot(dot);
        }

        if (aura.getCategory().equals("clean")) {
            world.users.clearTemporaryAuras(userTgt);
        }

        return aInfo;
    }

    private String getSkillReference(String str) {
        if (str.contains(","))
            return str.split(",")[0].split(">")[0];
        else
            return str.split(">")[0];
    }

    private String parseTargetInfo(String str) {
        StringBuilder tb = new StringBuilder();

        if (str.contains(",")) {
            String[] multi = str.split(",");
            for (int i = 0; i < multi.length; i++) {
                if (i != 0)
                    tb.append(",");
                tb.append(multi[i].split(">")[1]);
            }
        } else
            tb.append(str.split(">")[1]);

        return tb.toString();
    }

}
