/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.world.avatars;

import aqworlds.db.model.Aura;
import aqworlds.tasks.RemoveAura;

import java.util.Random;
import java.util.Set;
import net.sf.json.JSONObject;

/**
 *
 * @author Mystical
 */
public class Damage {

    private static Random rand = new Random();

    private Damage() {
        throw new UnsupportedOperationException("not allowed to have an instance of this class");
    }

    public static JSONObject getDamageResult(String fromTgt, String tgt, int damage, DamageType type) {
        JSONObject damageResult = new JSONObject();
        damageResult.put("hp", damage);
        damageResult.put("cInf", fromTgt);
        damageResult.put("tInf", tgt);

        if (type.equals(DamageType.DAMAGE_OVER_TIME))
            damageResult.put("typ", type.toString());
        else
            damageResult.put("type", type.toString());

        return damageResult;
    }

    public static JSONObject getDamageResult(String tgt, int damage, DamageType type) {
        JSONObject damageResult = new JSONObject();
        damageResult.put("hp", damage);
        damageResult.put("tInf", tgt);

        if (type.equals(DamageType.DAMAGE_OVER_TIME))
            damageResult.put("typ", type.toString());
        else
            damageResult.put("type", type.toString());

        return damageResult;
    }

    public static int getRandomDamage(DamageType type, int maxDmg, int minDmg, int weaponDmg) {
        int damage = (rand.nextInt(maxDmg - minDmg) + minDmg);
        if (weaponDmg != 0)
            damage +=  (weaponDmg / 2);

        if (type.equals(DamageType.CRITICAL)) damage = (int) (damage * 1.5);
        if (type.equals(DamageType.DODGE) || type.equals(DamageType.MISS) || type.equals(DamageType.NONE)) damage = 0;

        return damage;
    }

    public static DamageType evaluateDamageType(double hitChance, double dodgeChance, double critChance) {
        if (Math.random() < critChance) return DamageType.CRITICAL;
        if (Math.random() < dodgeChance) return DamageType.DODGE;
        if (Math.random() > (hitChance / (hitChance + dodgeChance))) return DamageType.MISS;
        return DamageType.HIT;
    }

    public static int evaluateDamageFromStats(int Dmg, int Strength, int Endurance, int Dexterity, int Intellect, int Wisdom, int Luck, String Type) {
        if (Type.equals("m"))
            if(Dmg > 0)
                return Dmg += (Intellect * 2.3);
            else
                return Dmg -= (Intellect * 2.3);
        else
            if(Dmg > 0)
                return Dmg += (Strength * 2);
            else
                return Dmg -= (Strength * 2);
    }

    public static int evaluateAuras(int damage, Set<RemoveAura> auras) {
        if(damage > 0)
            return getReducedDamage(getIncreasedDamage(damage, auras), auras);
        else
            return damage;
    }

    public static int getIncreasedDamage(int damage, Set<RemoveAura> auras) {
        for (RemoveAura ra : auras) {
            Aura aura = ra.getAura();
            if (!aura.getCategory().equals("d")) {
                damage = (int) ((double) damage * (1.0D + aura.getDamageIncrease()));
                damage = Math.max(damage, 0);
            }
        }

        return damage;
    }

    public static int getReducedDamage(int damage, Set<RemoveAura> auras) {
        for (RemoveAura ra : auras) {
            Aura aura = ra.getAura();
            if (!aura.getCategory().equals("d")) {
                damage = (int) ((double) damage * (1.0D - aura.getDamageTakenDecrease()));
                damage = Math.max(damage, 0);
            }
        }
        return damage;
    }
}
