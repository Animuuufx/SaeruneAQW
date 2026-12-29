//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.world.rooms;

import aqworlds.world.World;
import aqworlds.world.monsters.MonsterAttack;
import aqworlds.world.avatars.State;
import aqworlds.config.ConfigData;
import aqworlds.db.model.*;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import it.gotoandplay.smartfoxserver.data.Zone;
import it.gotoandplay.smartfoxserver.exceptions.ExtensionHelperException;
import it.gotoandplay.smartfoxserver.extensions.ExtensionHelper;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;

import jdbchelper.QueryResult;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;
import org.apache.commons.lang3.StringUtils;
import aqworlds.tasks.WarpUser;

public class Rooms {

    public static final String PVP_FACTIONS = "pvpfactions";
    public static final String PVP_DONE = "done";
    public static final String RED_TEAM_SCORE = "rscore";
    public static final String BLUE_TEAM_SCORE = "bscore";
    public static final String BLUE_TEAM_NAME = "bteamname";
    public static final String RED_TEAM_NAME = "rteamname";
    public static final String MONSTERS = "monsters";

    public static final int ROOM_LOCKED = 6;
    public static final int ROOM_STAFF_ONLY = 5;
    public static final int ROOM_REQUIRE_UPGRADE = 4;
    public static final int ROOM_LEVEL_LIMIT = 3;
    public static final int ROOM_USER_INSIDE = 2;
    public static final int ROOM_FULL = 1;
    public static final int ROOM_OK = 0;

    private final Zone zone;
    private final World world;
    private final ExtensionHelper helper;
    private final Random privKeyGenerator;

    public Rooms(Zone zone, World world) {
        this.world = world;
        this.zone = zone;
        this.helper = ExtensionHelper.instance();
        this.privKeyGenerator = new Random();
    }

    public void exit(Room room, User user) {
        String[] exit = {"exitArea", String.valueOf(user.getUserId()), user.getName()};
        world.sendToRoomButOne(exit, user, room);

        if (world.areas.get(room.getName().split("-")[0]) != null && world.areas.get(room.getName().split("-")[0]).isPvP()) {
            world.sendToRoomButOne(new String[]{"server", user.getName() + " has left the match."}, user, room);

            User[] arrUsers = room.getAllUsers();
            int BlueCount = 0;
            int RedCount = 0;

            for (User playerInRoom : arrUsers) {
                if (((Integer) playerInRoom.properties.get(Users.PVP_TEAM)) == 0) BlueCount++;
                if (((Integer) playerInRoom.properties.get(Users.PVP_TEAM)) == 1) RedCount++;
            }

            if (BlueCount <= 0)
                addPvPScore(room, 1000, 1);
            else if (RedCount <= 0)
                addPvPScore(room, 1000, 0);

            JSONObject ct = new JSONObject();
            ct.put("cmd", "ct");
            ct.put("pvp", getPvPResult(room));
            this.world.send(ct, room.getChannellList());
        }
    }

    private void moveToArea(Room room, User user) {
        JSONObject mta = new JSONObject();
		String roomName = room.getName().split("-")[0];
        String mapName = roomName.equals("house") ? room.getName() : room.getName().split("-")[0];
        Area area = world.areas.get(mapName);

        JSONArray uoBranch = new JSONArray();

        User[] users = room.getAllUsers();
        for (User userInRoom : users) {
            JSONObject userObj = world.users.getProperties(userInRoom, room);
            uoBranch.add(userObj);
        }

        mta.put("cmd", "moveToArea");
        mta.put("areaId", room.getId());
        mta.put("areaName", room.getName());
        mta.put("sExtra", "");
        mta.put("strMapFileName", area.getFile());
        mta.put("strMapName", roomName);
        mta.put("uoBranch", uoBranch);
        mta.put("monBranch", getMonBranch(room, area));
        mta.put("intType", 2);

        if (area instanceof House) {
            JSONObject house = ((House) area).getData();
            house.put("sData", getHouseData((Integer) user.properties.get(Users.DATABASE_ID)));
            mta.put("houseData", house);
        }

        if (area.isPvP()) {
            mta.put("pvpTeam", user.properties.get(Users.PVP_TEAM));
            mta.put("PVPFactions", room.properties.get(Rooms.PVP_FACTIONS));

            JSONObject bs = new JSONObject();
            bs.put("v", room.properties.get(Rooms.BLUE_TEAM_SCORE));
            JSONObject rs = new JSONObject();
            rs.put("v", room.properties.get(Rooms.RED_TEAM_SCORE));
            JSONArray pvpScore = new JSONArray();
            pvpScore.add(bs);
            pvpScore.add(rs);

            mta.put("pvpScore", pvpScore);
        }

        if (!area.monsters.isEmpty()) {
            mta.put("mondef", getMonsterDefinition(area));
            mta.put("monmap", getMonMap(area));
        }

        world.send(mta, user);
    }

    public void basicRoomJoin(User user, String roomName, String roomFrame, String roomPad) {
        String mapName = roomName.split("-")[0];
        if (!this.world.areas.containsKey(mapName)) {
            world.send(new String[]{"warning", "\"" + mapName + "\" is not a recognized map name."}, user);
            return;
        }

        Room roomToJoin = lookForRoom(roomName, user);

        if (roomToJoin == null)
            roomToJoin = generateRoom(roomName, user);

        if (checkLimits(roomToJoin, user) == Rooms.ROOM_OK)
            joinRoom(roomToJoin, user, roomFrame, roomPad);
    }

    public void basicRoomJoin(User user, String roomName) {
        basicRoomJoin(user, roomName, "Enter", "Spawn");
    }

    public void joinRoom(Room room, User user) {
        joinRoom(room, user, "Enter", "Spawn");
    }

    public void joinRoom(Room room, User user, String frame, String pad) {
        if (room == null || user == null) return;

        try {
            user.properties.put(Users.FRAME, frame);
            user.properties.put(Users.PAD, pad);
            user.properties.put(Users.TX, 0);
            user.properties.put(Users.TY, 0);
            user.properties.put(Users.PVP_KILLS, 0);
            user.properties.put(Users.PVP_DEATHS, 0);

            this.helper.joinRoom(user, user.getRoom(), room.getId(), true, "", false, true);
            moveToArea(room, user);
            this.world.send(new String[]{"server", "You joined \"" + room.getName() + "\"!"}, user);

        } catch (ExtensionHelperException ex) {
            this.world.send(new String[]{"warning", "Uh-oh, an error occured! Unable to join room. Please try again and contact staff members if this keeps happening."}, user);
            SmartFoxServer.log.warning("Error joining room: " + ex.getMessage());
        }
    }

    public Room lookForRoom(String name, User user) {
        Room room = zone.getRoomByName(name);

        if (room != null)
            return room;
        else {
            String[] arr = name.split("-");
            String areaName = arr[0];

            if (arr.length > 1)
                try {
                    int roomKey = Integer.parseInt(arr[1]);

                    if (roomKey > 999)
                        return generateRoom(name, user);
                } catch (NumberFormatException nre) {
                }

            //Search for keys ranging from 1 to 1000
            for (int i = 1; i < 1000; i++) {
                String search = areaName + "-" + i;
                Room test = zone.getRoomByName(search);

                //Don't return a full room.
                if (test != null)
                    if (test.getMaxUsers() > test.howManyUsers())
                        return test;
            }
        }

        return null;
    }

    public int checkLimits(Room room, User user) {
        if (room == null) throw new NullPointerException("room is null");

        String areaName = room.getName().split("-")[0].equals("house") ? room.getName() : room.getName().split("-")[0];
        Area area = world.areas.get(areaName);

        if (area.getReqLevel() > (Integer) user.properties.get(Users.LEVEL)) {
            world.send(new String[]{"warning", "\"" + areaName + "\" requires level " + area.getReqLevel() + " and above to enter."}, user);
            return Rooms.ROOM_LEVEL_LIMIT;
        } else if (area.isPvP()) {
            world.send(new String[]{"warning", "\"" + areaName + "\" is locked zone."}, user);
            return Rooms.ROOM_LOCKED;
        } else if (area.isStaff() && !world.staffManager.hasPermission(user, "content.staff")) {
            world.send(new String[]{"warning", "\"" + areaName + "\" is not a recognized map name."}, user);
            return Rooms.ROOM_STAFF_ONLY;
        } else if (area.isUpgrade() && (Integer) user.properties.get(Users.UPGRADE_DAYS) <= 0) {
            world.send(new String[]{"warning", "\"" + areaName + "\" is vip only."}, user);
            return Rooms.ROOM_REQUIRE_UPGRADE;
        } else if (room.contains(user.getName())) {
            world.send(new String[]{"warning", "Cannot join a room you are currently in!"}, user);
            return Rooms.ROOM_USER_INSIDE;
        } else if (room.howManyUsers() >= room.getMaxUsers()) {
            world.send(new String[]{"warning", "Room join failed, destination room is full."}, user);
            return Rooms.ROOM_FULL;
        }

        return Rooms.ROOM_OK;
    }

    public Room generateRoom(String name, User user) {
        if (name.contains("-"))
            try {
                if (StringUtils.isNumeric(name.split("-")[1])) {
                    int roomKey = Integer.parseInt(name.split("-")[1]);
                    if (roomKey > 9999) {
                        String generatedName = name.split("-")[0] + "-" + (this.privKeyGenerator.nextInt(9999));
                        return createRoom(generatedName);
                    } else if (roomKey >= 999) {
                        String generatedName = name.split("-")[0] + "-" + roomKey;
                        return createRoom(generatedName);
                    }
                }
            } catch (NumberFormatException nre) {

            }

        String areaName = name.split("-")[0];
        for (int i = 1; i < 1000; i++) {
            String search = areaName + "-" + i;
            Room test = zone.getRoomByName(search);
            //room exists test if full
            if (test == null)
                return createRoom(search);
        }

        return null;
    }

    public Room createRoom(String name) {
        Map<String, String> map = new HashMap<String, String>();

        String mapName = name.split("-")[0].equals("house") ? name : name.split("-")[0];

        Area area = world.areas.get(mapName);

        map.put("isGame", "false");
        map.put("maxU", String.valueOf(area.getMaxPlayers()));
        map.put("name", name);
        map.put("uCount", "false");

        try {
            Room room = helper.createRoom(zone, map, null, false, true);

            //Create monsters
            Map<Integer, MonsterAttack> monsters = new ConcurrentHashMap<Integer, MonsterAttack>();

            if (!area.monsters.isEmpty())
                for (MapMonster mapMonster : area.monsters) {
                    MonsterAttack monster = new MonsterAttack(mapMonster, this.world, room);
                    monsters.put(mapMonster.getMonMapId(), monster);
                }

            if (area.isPvP()) {
                room.properties.put(Rooms.PVP_DONE, false);
                room.properties.put(Rooms.BLUE_TEAM_SCORE, 0);
                room.properties.put(Rooms.RED_TEAM_SCORE, 0);

                JSONObject b = new JSONObject();
                JSONObject r = new JSONObject();

                b.put("id", 8);
                b.put("sName", "Team B");
                room.properties.put(Rooms.BLUE_TEAM_NAME, "Team Blue");

                r.put("id", 7);
                r.put("sName", "Team A");
                room.properties.put(Rooms.RED_TEAM_NAME, "Team Red");

                JSONArray PVPFactions = new JSONArray();
                PVPFactions.add(b);
                PVPFactions.add(r);

                room.properties.put(Rooms.PVP_FACTIONS, PVPFactions);
            }

            room.properties.put(Rooms.MONSTERS, monsters);

            return room;
        } catch (ExtensionHelperException ex) {
            //SmartFoxServer.log.severe("Error creating room: " + ex.getMessage());
            return null;
        }
    }

    private JSONArray getMonMap(Area area) {
        JSONArray monMap = new JSONArray();
        for (MapMonster mapMonster : area.monsters) {
            JSONObject monInfo = new JSONObject();

            monInfo.put("MonID", mapMonster.getMonsterId());
            monInfo.put("MonMapID", mapMonster.getMonMapId());
            monInfo.put("bRed", mapMonster.isAggresive());
            monInfo.put("intRSS", String.valueOf(-1));
            monInfo.put("strFrame", mapMonster.getFrame());

            monMap.add(monInfo);
        }
        return monMap;
    }

    private JSONArray getMonsterDefinition(Area area) {
        JSONArray monDef = new JSONArray();
        for (MapMonster mapMonster : area.monsters) {
            JSONObject monInfo = new JSONObject();

            Monster monster = world.monsters.get(mapMonster.getMonsterId());

            monInfo.put("MonID", mapMonster.getMonsterId());
            monInfo.put("intHP", monster.getHealth());
            monInfo.put("intHPMax", monster.getHealth());
            monInfo.put("intLevel", monster.getLevel());
            monInfo.put("intMP", monster.getMana());
            monInfo.put("intMPMax", monster.getMana());
            monInfo.put("strBehave", "walk");
            monInfo.put("strLinkage", monster.getLinkage());
            monInfo.put("strMonFileName", monster.getFile());
            monInfo.put("strMonName", monster.getName());
            // The current monster schema has no Race column. The Flash client
            // expects sRace to exist when opening a target portrait; "None"
            // tells it to display the generic "Monster" label instead of null.
            monInfo.put("sRace", "None");

            monDef.add(monInfo);
        }

        return monDef;
    }

    private JSONArray getMonBranch(Room room, Area area) {
        JSONArray monBranch = new JSONArray();
        Map<Integer, MonsterAttack> monsters = (ConcurrentHashMap<Integer, MonsterAttack>) room.properties.get(Rooms.MONSTERS);

        for (MonsterAttack actMon : monsters.values()) {
            JSONObject mon = new JSONObject();

            State state = actMon.getState();
            Monster monster = actMon.getMonster();

            mon.put("MonID", monster.getId());
            mon.put("MonMapID", actMon.getMapMonster().getMonMapId());
            mon.put("bRed", actMon.getMapMonster().isAggresive());
            mon.put("iLvl", monster.getLevel());
            mon.put("intHP", state.getHealth());
            mon.put("intHPMax", monster.getHealth());
            mon.put("intMP", state.getMana());
            mon.put("intMPMax", monster.getMana());
            mon.put("intState", state.getState());
            mon.put("wDPS", monster.getDPS());

            monBranch.add(mon);
        }

        return monBranch;
    }

    private JSONObject getHouseData(int userId) {
        JSONObject data = new JSONObject();

        QueryResult houseDataResult = this.world.db.getJdbc().query("SELECT * FROM users_houses WHERE UserID = ?", userId);

        while (houseDataResult.next()) {
            String frame = houseDataResult.getString("Frame");
            int itemId = houseDataResult.getInt("ItemID");
            int x = houseDataResult.getInt("X");
            int y = houseDataResult.getInt("Y");

            if (!data.has(frame)) {
                JSONObject frameObject = new JSONObject();
                frameObject.put("xi", new JSONArray());
                data.put(frame, frameObject);
            }

            JSONArray xiArray = data.getJSONObject(frame).getJSONArray("xi");
            xiArray.add(new JSONObject().accumulate("ID", itemId).accumulate("x", x).accumulate("y", y));

            data.getJSONObject(frame).put("xi", xiArray);
        }

        houseDataResult.close();

        return data;
    }

    public void addPvPScore(Room room, int score, int teamId) {
        if ((Boolean) room.properties.get(Rooms.PVP_DONE)) return;

        int rScore = (Integer) room.properties.get(Rooms.RED_TEAM_SCORE);
        int bScore = (Integer) room.properties.get(Rooms.BLUE_TEAM_SCORE);
        switch (teamId) {
            case 0:
                room.properties.put(Rooms.BLUE_TEAM_SCORE, Math.min((score + bScore), 1000));
                break;
            case 1:
                room.properties.put(Rooms.RED_TEAM_SCORE, Math.min((score + rScore), 1000));
                break;
            default:
                break;
        }
    }

    public void relayPvPEvent(MonsterAttack ai, int teamId) {
        Monster monster = ai.getMonster();
        String monName = monster.getName();
        Room room = ai.getRoom();
        JSONObject pvpe = new JSONObject();

        pvpe.put("cmd", "PVPE");
        pvpe.put("typ", "kill");
        pvpe.put("team", teamId);

        if (monName.contains("Restorer")) {
            pvpe.put("val", "Restorer");
            addPvPScore(room, 50, teamId);
        } else if (monName.contains("Brawler")) {
            pvpe.put("val", "Brawler");
            addPvPScore(room, 25, teamId);
        } else if (monName.contains("Captain")) {
            pvpe.put("val", "Captain");
            addPvPScore(room, 1000, teamId);
        } else if (monName.contains("General")) {
            pvpe.put("val", "General");
            addPvPScore(room, 100, teamId);
        } else if (monName.contains("Knight")) {
            pvpe.put("val", "Knight");
            addPvPScore(room, 100, teamId);
        } else
            addPvPScore(room, monster.getLevel(), teamId);

        if (pvpe.containsKey("val"))
            this.world.send(pvpe, room.getChannellList());
    }

    public void processScore(Area area, Room room, String win, String lose) {
        switch (room.getName().toLowerCase().split("-")[0]) {
            case "deadlock":
                this.world.sendServerMessage("<font color='#ffffff'>" + win + "</font> won the match against <font color='#ffffff'>" + lose + "</font>.");
                break;
        }

        Set<User> users = new HashSet<User>();

        for (User user : room.getAllUsers()) {
            if ((Integer) user.properties.get(Users.PVP_TEAM) == 1) {
                users.add(user);
                for (int itemId : area.items)
                    world.users.dropItem(user, itemId);
            }
        }

        this.world.scheduleTask(new WarpUser(this.world, users), 0, TimeUnit.SECONDS);
    }

    public JSONObject getPvPResult(Room room) {
        JSONObject pvpcmd = new JSONObject();
        pvpcmd.put("cmd", "PVPS");
        JSONArray pvpScore = new JSONArray();
        JSONObject bs = new JSONObject();
        JSONObject rs = new JSONObject();

        int redScore = (Integer) room.properties.get(Rooms.RED_TEAM_SCORE);
        int blueScore = (Integer) room.properties.get(Rooms.BLUE_TEAM_SCORE);

        Area area = world.areas.get(room.getName().split("-")[0]);

        rs.put("v", redScore);
        bs.put("v", blueScore);

        if (!(Boolean) room.properties.get(Rooms.PVP_DONE) && (redScore >= 1000 || blueScore >= 1000)) {
            room.properties.put(Rooms.PVP_DONE, true);
            pvpcmd.put("cmd", "PVPC");

            String rName = (String) room.properties.get(Rooms.RED_TEAM_NAME);
            String bName = (String) room.properties.get(Rooms.BLUE_TEAM_NAME);

            if (redScore >= 1000) {
                pvpcmd.put("team", 1);
                processScore(area, room, rName, bName);
            } else if (blueScore >= 1000) {
                pvpcmd.put("team", 0);
                processScore(area, room, bName, rName);
            }
        }
        pvpScore.add(bs);
        pvpScore.add(rs);

        pvpcmd.put("pvpScore", pvpScore);
        return pvpcmd;
    }
}