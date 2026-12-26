//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.potion;

import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;

import java.util.Iterator;
import java.util.Map;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;
import aqworlds.db.model.Aura;
import aqworlds.db.model.AuraEffects;
import aqworlds.db.model.Skill;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;

public class GetPotionEffect implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String ref = params[0];
        int skillId = Integer.parseInt(params[1]);
		
        Skill skill = world.skills.get(skillId);
		
        if (skill != null) {
            JSONObject seia = new JSONObject();
            JSONObject o = new JSONObject();

            o.put("anim", skill.getAnimation());
            o.put("cd", skill.getCooldown());
            o.put("damage", skill.getDamage());
            o.put("desc", skill.getDescription());
            o.put("dsrc", skill.getDsrc());
            o.put("fx", skill.getEffects());
            o.put("icon", skill.getIcon());
            o.put("id", skill.getId());
            o.put("isOK", true);
            o.put("mp", skill.getMana());
            o.put("nam", skill.getName());
            o.put("range", skill.getRange());
            o.put("ref", ref);
            o.put("strl", skill.getStrl());
            o.put("tgt", skill.getTarget());
            o.put("typ", skill.getType());

            if (world.skillsAura.containsKey(skill.getId())) {
                JSONArray auras = new JSONArray();

                Iterator iterator = world.skillsAura.entries().iterator();

                while(iterator.hasNext()) {
                    Map.Entry entry = (Map.Entry) iterator.next();
                    Aura aura = world.auras.get((Integer) entry.getValue());

                    if (aura != null) {
                        if (!aura.effects.isEmpty()) {

                            JSONObject auraInfo = new JSONObject();
                            JSONArray effects = new JSONArray();

                            for (int effectId : aura.effects) {
                                AuraEffects ae = world.effects.get(effectId);

                                JSONObject effect = new JSONObject();

                                effect.put("typ", ae.getType());
                                effect.put("sta", ae.getStat());
                                effect.put("id", ae.getId());
                                effect.put("val", ae.getValue());

                                effects.add(effect);
                            }

                            if (!effects.isEmpty())
                                auraInfo.put("e", effects);
                            if (aura.getDuration() > 0)
                                auraInfo.put("t", "s");

                            auraInfo.put("nam", aura.getName());

                            auras.add(auraInfo);
                        }
                        o.put("auras", auras);
                    }
                }
            }

            seia.put("cmd", "seia");
            seia.put("iRes", 1);
            seia.put("o", o);
			
            world.send(seia, user);

			Map<String, Integer> skills = (Map<String, Integer>) user.properties.get(Users.SKILLS);
            skills.put(skill.getReference(), skill.getId());
        } else 
            throw new RequestExceptionMessage("Potion Info not found!");
    }
}