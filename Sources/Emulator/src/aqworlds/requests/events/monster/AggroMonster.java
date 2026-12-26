package aqworlds.requests.events.monster;

import aqworlds.world.monsters.MonsterAttack;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.rooms.Rooms;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;

public class AggroMonster implements IRequest {
    
	@Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        if (user == null) return;

        int aggroMon = 0;

        Map<Integer, MonsterAttack> monsters = (ConcurrentHashMap<Integer, MonsterAttack>) room.properties.get(Rooms.MONSTERS);
        while(aggroMon < params.length) {
            MonsterAttack ai = monsters.get(Integer.parseInt(params[aggroMon]));

            if (ai == null) return;

            ai.getState().addTarget(user.getUserId());
            if (ai.getState().isNeutral())
                ai.setAttacking(world.scheduleTask(ai, (long) ai.getMonster().getSpeed() <= 1 ? 1500 : ai.getMonster().getSpeed(), TimeUnit.MILLISECONDS, true));

            aggroMon++;
        }
    }
}
