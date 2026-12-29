package aqworlds.world;

import aqworlds.config.ConfigData;
import aqworlds.db.Database;
import aqworlds.db.model.*;
import aqworlds.db.model.Class;
import aqworlds.tasks.*;
import aqworlds.world.rooms.Rooms;
import aqworlds.world.party.Parties;
import aqworlds.world.users.Users;
import aqworlds.world.users.Stats;
import com.google.common.collect.ArrayListMultimap;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import it.gotoandplay.smartfoxserver.data.Zone;
import it.gotoandplay.smartfoxserver.extensions.AbstractExtension;

import java.nio.channels.SocketChannel;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.DecimalFormat;
import java.util.*;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.ScheduledFuture;
import java.util.concurrent.TimeUnit;
import jdbchelper.BeanCreator;
import jdbchelper.QueryResult;
import jdbchelper.ResultSetMapper;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

public class World {

    //<editor-fold defaultstate="collapsed" desc="Result Set Mappers">
    private static final ResultSetMapper<String, Double> coreValuesMapper = new ResultSetMapper<String, Double>() {

        @Override
        public AbstractMap.SimpleEntry<String, Double> mapRow(ResultSet rs) throws SQLException {
            return new AbstractMap.SimpleEntry<>(rs.getString("name"), rs.getDouble("value"));
        }
    };

    private static final ResultSetMapper<Integer, Map.Entry<String, Integer>> serverMessagesMapper = new ResultSetMapper<Integer, Map.Entry<String, Integer>>() {

        @Override
        public AbstractMap.SimpleEntry<Integer, Map.Entry<String, Integer>> mapRow(ResultSet rs) throws SQLException {
            return new AbstractMap.SimpleEntry<Integer, Map.Entry<String, Integer>>(rs.getInt("id"), new AbstractMap.SimpleEntry(rs.getString("message"), rs.getInt("interval")));
        }
    };

    private static final ResultSetMapper<String, Integer> chatFiltersMapper = new ResultSetMapper<String, Integer>() {

        @Override
        public AbstractMap.SimpleEntry<String, Integer> mapRow(ResultSet rs) throws SQLException {
            return new AbstractMap.SimpleEntry<>(rs.getString("Word"), rs.getInt("Mutetime"));
        }
    };

    private static final ResultSetMapper<Integer, Double> wheelsMapper = new ResultSetMapper<Integer, Double>() {

        @Override
        public AbstractMap.SimpleEntry<Integer, Double> mapRow(ResultSet rs) throws SQLException {
            return new AbstractMap.SimpleEntry<>(rs.getInt("ItemID"), rs.getDouble("Chance"));
        }
    };

    private static final ResultSetMapper<Integer, String> factionsMapper = new ResultSetMapper<Integer, String>() {

        @Override
        public AbstractMap.SimpleEntry<Integer, String> mapRow(ResultSet rs) throws SQLException {
            return new AbstractMap.SimpleEntry<>(rs.getInt("id"), rs.getString("Name"));
        }
    };

	private static final ResultSetMapper<Integer, Integer> skillsMapper = new ResultSetMapper<Integer, Integer>() {
		
		@Override
		public AbstractMap.SimpleEntry<Integer, Integer> mapRow(ResultSet rs) throws SQLException {
            return new AbstractMap.SimpleEntry(rs.getInt("ItemID"), rs.getInt("SkillID"));
        }
    };
	
	private static final BeanCreator<String> newsCreator = new BeanCreator<String>() {
		
		@Override
        public String createBean(ResultSet rs) throws SQLException {
            StringBuilder sb = new StringBuilder();
			
            sb.append(rs.getString("name"));
            sb.append("=");
            sb.append(rs.getString("value"));

            while(rs.next()) {
                sb.append(",");
                sb.append(rs.getString("name"));
                sb.append("=");
                sb.append(rs.getString("value"));
            }

            return sb.toString();
        }
    };
	//</editor-fold>
	
    public HashMap<String, Area> areas;
    public HashMap<Integer, Item> items;
    public HashMap<Integer, Shop> shops;
    public HashMap<Integer, Hair> hairs;
    public HashMap<Integer, Skill> skills;
    public ArrayListMultimap<Object, Object> skillsAura;
    public HashMap<Integer, Enhancement> enhancements;
    public HashMap<Integer, EnhancementPattern> patterns;
    public HashMap<Integer, Monster> monsters;
	public HashMap<Integer, Wheel> wheels;
    public HashMap<Integer, Aura> auras;
    public HashMap<Integer, AuraEffects> effects;
    public HashMap<Integer, Hairshop> hairshops;
    public HashMap<Integer, Quest> quests;
    public HashMap<Integer, String> factions;
	public HashMap<Integer, Achievement> achievements;
    public HashMap<Integer, Double> wheelsItems;
    public HashMap<String, Double> coreValues;
    public HashMap<String, Integer> chatFilters;
    public HashMap<Integer, GlobalDrop> globalDrops;
    public HashMap<Integer, ShopSeasonal> shopSeasonal;
    public HashMap<Integer, Title> titles;
    public HashMap<Integer, Integer> specialskills;
	public HashMap<Integer, Map.Entry<String, Integer>> servermessages;
    public Database db;
    public StaffManager staffManager;
    public Users users;
    public Rooms rooms;
    public Parties parties;
    public WarzoneQueue warzoneQueue;
    public Zone zone;
    public Calendar now;

    public static final Random RANDOM = new Random();
	
    public String messageOfTheDay;
    public String newsString;
	
    public int EXP_RATE = 1;
    public int CP_RATE = 1;
    public int GOLD_RATE = 1;
    public int COINS_RATE = 1;
    public int REP_RATE = 1;
    public int DROP_RATE = 0;
	
    private final AbstractExtension ext;
    private final ScheduledExecutorService tasks;
    public Shutdown shutdown = null;
    public Restart restart = null;

    public World(AbstractExtension ext, Zone zone) {
        this.ext = ext;
        this.zone = zone;
        this.db = new Database();
        this.rooms = new Rooms(zone, this);
        this.users = new Users(zone, this);
        this.parties = new Parties();
        this.staffManager = new StaffManager(this);
        this.staffManager.reload();

		retrieveDatabaseObject("all");

        this.tasks = Executors.newScheduledThreadPool(Runtime.getRuntime().availableProcessors());
		
        this.tasks.scheduleAtFixedRate(warzoneQueue = new WarzoneQueue(this), 5, 5, TimeUnit.SECONDS);
		this.tasks.scheduleAtFixedRate(new ServerMessages(this), 30, 30, TimeUnit.MINUTES);

        SmartFoxServer.log.info("World initialized.");
    }

    public void shutdown() {
        this.db.getJdbc().run("UPDATE users SET CurrentServer = 'Offline'");
    }

    public void destroy() {
        this.tasks.shutdown();
        this.db.destroy();
        SmartFoxServer.log.info("World destroyed.");
    }

    public final boolean retrieveDatabaseObject(String type) {
        switch(type) {
			case "achievement":
                this.achievements = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM achievements", Achievement.resultSetMapper));
            	SmartFoxServer.log.info("Achievement objects retrieved.");
			    break;
			case "item":
        		HashMap<Integer, Item> itemsData = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM items WHERE id > 0", Item.resultSetMapper));

        		for (Item item : itemsData.values()) {
                    item.requirements = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM items_requirements WHERE ItemID = ?", Item.requirementMapper, item.getId()));

            		if (item.getEquipment().equals(Item.EQUIPMENT_CLASS) && !item.getType().equals("Enhancement")) {
					
                		Class reward = this.db.getJdbc().queryForObject("SELECT * FROM classes WHERE ItemID = ?", Class.beanCreator, item.getId());
                		if (reward == null) throw new NullPointerException("An item with the equipment type 'Class' does not have a matching id in the classes table. ItemID: " + item.getId());

                		reward.skills = this.db.getJdbc().queryForObject("SELECT SkillID FROM skills_assign WHERE ItemID = ?", Class.beanSkills, item.getId());
                		if (reward.skills == null) throw new NullPointerException("A class contains an empty skill set, please delete this item first. ItemID: " + item.getId());

                		item.classObj = reward;
            		}
        		}

        		this.items = itemsData;

                this.wheels = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM Wheels", Wheel.resultSetMapper));

                this.skills = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM skills", Skill.resultSetMapper));

                skillsAura = ArrayListMultimap.create();

                QueryResult skillsAurasResult = db.getJdbc().query("SELECT SkillID, AuraID FROM skills_auras");
                while (skillsAurasResult.next()) {
                    int skillId = skillsAurasResult.getInt("SkillID");
                    int auraId = skillsAurasResult.getInt("AuraID");
                    skillsAura.put(skillId, auraId);

                }
                skillsAurasResult.close();
			
        		HashMap<Integer, Aura> aurasData = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM auras WHERE id > 0", Aura.resultSetMapper));
        		this.auras = aurasData;

        		for (Aura aura : aurasData.values()) {
            		aura.effects = this.db.getJdbc().queryForObject("SELECT * FROM auras_effects WHERE AuraID = ?", Aura.beanEffects, aura.getId());

            		if (aura.effects == null) aura.effects = new HashSet<>();
        		}

                this.effects = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM auras_effects", AuraEffects.resultSetMapper));
                this.hairs = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM hairs", Hair.resultSetMapper));
                this.enhancements = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM enhancements", Enhancement.resultSetMapper));
                this.patterns = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM enhancements_patterns WHERE id > 0", EnhancementPattern.resultSetMapper));
                this.factions = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM factions", factionsMapper));
                this.specialskills = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM items_skills", skillsMapper));
                this.titles = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM titles WHERE id > 0", Title.resultSetMapper));

        		SmartFoxServer.log.info("Item objects retrieved.");
			    break;
			case "map":
        		HashMap<String, Area> areasData = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM maps", Area.resultSetMapper));

        		for (Area area : areasData.values()) {
            		area.monsters = this.db.getJdbc().queryForObject("SELECT * FROM maps_monsters WHERE MapID = ?", MapMonster.setCreator, area.getId());
            		if (area.monsters == null) area.monsters = new HashSet<>();
					
            		area.items = this.db.getJdbc().queryForObject("SELECT * FROM maps_items WHERE MapID = ?", Area.beanItems, area.getId());
            		if (area.items == null) area.items = new HashSet<>();
        		}

        		if (this.areas != null) {
            		HashMap<String, Area> oldAreas = new HashMap<>(this.areas);

            		for (Iterator<Map.Entry<String, Area>> it = oldAreas.entrySet().iterator(); it.hasNext(); ) {
                		Map.Entry<String, Area> entry = it.next();
                		if (!entry.getKey().contains("house-")) it.remove();
            		}

                    areasData.putAll(oldAreas);
        		}

        		this.areas = areasData;

                globalDrops = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM global_drops", GlobalDrop.resultSetMapper));

        		HashMap<Integer, Monster> monstersData = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM monsters", Monster.resultSetMapper));

        		for (Monster monster : monstersData.values()) {
            		monster.drops = this.db.getJdbc().queryForObject("SELECT * FROM monsters_drops WHERE MonsterID = ?", Monster.beanDrops, monster.getId());

            		if (monster.drops == null) monster.drops = new HashSet<>();

            		monster.skills = this.db.getJdbc().queryForObject("SELECT * FROM monsters_skills WHERE MonsterID = ?", Monster.beanSkills, monster.getId());

            		if (monster.skills == null) monster.skills = new HashSet<>();
        		}
			
        		this.monsters = monstersData;

        		SmartFoxServer.log.info("Map objects retrieved.");
			    break;
			case "quest":
        		HashMap<Integer, Quest> questsData = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM quests", Quest.resultSetMapper));

        		for (Quest quest : questsData.values()) {
                    quest.reqd = this.db.getJdbc().queryForMap("SELECT * FROM quests_required_items WHERE QuestID = ?", Quest.requiredItem, quest.getId());

            		quest.rewards = ArrayListMultimap.create();
            		QueryResult rewards = this.db.getJdbc().query("SELECT * FROM quests_rewards WHERE QuestID = ?", quest.getId());
            		while (rewards.next()) {
                		QuestReward questReward = new QuestReward();
                		questReward.itemId = rewards.getInt("ItemID");
                		questReward.quantity = rewards.getInt("Quantity");
                		questReward.type = rewards.getString("RewardType");
                		quest.rewards.put(rewards.getInt("ItemID"), questReward);
            		}
            		rewards.close();
					
                	quest.requirements = ArrayListMultimap.create();
                	QueryResult requirement = this.db.getJdbc().query("SELECT * FROM quests_requirements WHERE QuestID = ?", quest.getId());
                	while (requirement.next()) {
                    	QuestRequirement questRequirement = new QuestRequirement();
                    	questRequirement.questId = requirement.getInt("QuestID");
                    	questRequirement.itemId = requirement.getInt("ItemID");
                    	questRequirement.quantity = requirement.getInt("Quantity");
                    	quest.requirements.put(requirement.getInt("ItemID"), questRequirement);
                	}
                	requirement.close();
        		}

        		this.quests = questsData;

        		SmartFoxServer.log.info("Quest objects retrieved.");
			    break;
			case "shop":
        		HashMap<Integer, Shop> shopsData = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM shops", Shop.resultSetMapper));

        		for (Shop shop : shopsData.values()) {
            		shop.items = this.db.getJdbc().queryForMap("SELECT id, ItemID FROM shops_items WHERE ShopID = ?", Shop.shopItemsMapper, shop.getId());
        		}

        		this.shops = shopsData;

                shopSeasonal = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM shops_seasonal", ShopSeasonal.resultSetMapper));

        		HashMap<Integer, Hairshop> hairshopsData = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM hairs_shops", Hairshop.resultSetMapper));

        		for (Hairshop hairshop : hairshopsData.values()) {
            		hairshop.male = this.db.getJdbc().queryForObject("SELECT * FROM hairs_shops_items WHERE Gender = ? AND ShopID = ?", Hairshop.beanHairshopItems, "M", hairshop.getId());
            		hairshop.female = this.db.getJdbc().queryForObject("SELECT * FROM hairs_shops_items WHERE Gender = ? AND ShopID = ?", Hairshop.beanHairshopItems, "F", hairshop.getId());
        		}

        		this.hairshops = hairshopsData;
				
        		SmartFoxServer.log.info("Shop objects retrieved.");
			    break;
			case "enhshop":
                this.enhancements = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM enhancements", Enhancement.resultSetMapper));
                this.patterns = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM enhancements_patterns WHERE id > 0", EnhancementPattern.resultSetMapper));
				
        		SmartFoxServer.log.info("Enhancements objects retrieved.");
			    break;
			case "staff":
                this.staffManager.reload();
                SmartFoxServer.log.info("Staff rank and permission data refreshed.");
                break;
			case "setting":
        		this.messageOfTheDay = this.db.getJdbc().queryForString("SELECT MOTD FROM servers WHERE Name = ?", ConfigData.SERVER_NAME);
        		this.newsString = this.db.getJdbc().queryForObject("SELECT * FROM settings_login", newsCreator);
                this.coreValues = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM settings_rates", coreValuesMapper));
                this.chatFilters = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM settings_filters", chatFiltersMapper));
                this.servermessages = new HashMap<>(this.db.getJdbc().queryForMap("SELECT * FROM settings_messages", serverMessagesMapper));

        		SmartFoxServer.log.info("Server settings retrieved.");
			    break;
			case "all":
        		retrieveDatabaseObject("achievement");
        		retrieveDatabaseObject("item");
        		retrieveDatabaseObject("map");
        		retrieveDatabaseObject("quest");
        		retrieveDatabaseObject("shop");
        		retrieveDatabaseObject("enhshop");
        		retrieveDatabaseObject("setting");
                retrieveDatabaseObject("staff");
			    break;
		    default:
			    throw new IllegalArgumentException("Type " + type + " not found");
		}
        
        return true;
    }
	
    public ScheduledFuture<?> scheduleTask(Runnable task, long delay, TimeUnit tu) {
        return scheduleTask(task, delay, tu, false);
    }

    public ScheduledFuture<?> scheduleTask(Runnable task, long delay, TimeUnit tu, boolean repeat) {
        if (repeat)
            return this.tasks.scheduleAtFixedRate(task, delay, delay, tu);
        else
            return this.tasks.schedule(task, delay, tu);
    }

    public int roundTens(int val) {
        int x = val;
        for (int i = 0; (i < 9) && (x % 10 != 0); i++)
            x++;
        return x;
    }

    public int getExpToLevel(int playerLevel) {
        if (playerLevel < this.coreValues.get("intLevelMax").intValue())
            return roundTens(getBaseValueByLevel(1000, 850000, 1.66, playerLevel).intValue());
        return 200000000;
    }

    public int getManaByLevel(int level) {
        int base = this.coreValues.get("PCmpBase1").intValue();
        int delta = this.coreValues.get("PCmpBase100").intValue();
        double curve = this.coreValues.get("curveExponent") + ((double) base / delta);

        return getBaseValueByLevel(base, delta, curve, level).intValue();
    }


    public int getHealthByLevel(int level) {
        int base = this.coreValues.get("PChpGoal1").intValue();
        int delta = this.coreValues.get("PChpGoal100").intValue();
        double curve = 1.5 + ((double) base / delta);

        return getBaseValueByLevel(base, delta, curve, level).intValue();
    }

    public int getBaseHPByLevel(int level) {
        int base = this.coreValues.get("PChpBase1").intValue();
        double curve = this.coreValues.get("curveExponent");
        int delta = this.coreValues.get("PChpDelta").intValue();

        return getBaseValueByLevel(base, delta, curve, level).intValue();
    }

    public int getIBudget(int itemLevel, int iRty) {
        int GstBase = this.coreValues.get("GstBase").intValue();
        int GstGoal = this.coreValues.get("GstGoal").intValue();
        int levelCap = coreValues.get("intLevelCap").intValue();
        double statsExponent = this.coreValues.get("statsExponent");
        int rarity = iRty < 1 ? 1 : iRty;
        int level = itemLevel + rarity - 1;
        double x = ((level - 1d) / (levelCap - 1d));

        return (int) Math.round(GstBase + (Math.pow(x, statsExponent) * (GstGoal - GstBase)));
    }

    public int getInnateStats(int userLevel) {
        int PCstBase = this.coreValues.get("PCstBase").intValue();
        int PCstGoal = this.coreValues.get("PCstGoal").intValue();
        double statsExponent = this.coreValues.get("statsExponent");
        int delta = (PCstGoal - PCstBase);
        return getBaseValueByLevel(PCstBase, delta, statsExponent, userLevel).intValue();
    }

    public Double getBaseValueByLevel(double base, double delta, double curve, int userLevel) {
        double levelCap = this.coreValues.get("intLevelCap").intValue();
        double level = userLevel < 1 ? 1 : userLevel > levelCap ? levelCap : userLevel;

        double x = ((double) (level - 1) / (levelCap - 1));
        return base + Math.pow(x, curve) * delta;
    }

    public Map<String, Double> getItemStats(Enhancement enhancement, String equipment) {
        Map<String, Double> itemStats = new LinkedHashMap<>();
		
        itemStats.put("END", 0.0);
        itemStats.put("STR", 0.0);
        itemStats.put("INT", 0.0);
        itemStats.put("DEX", 0.0);
        itemStats.put("WIS", 0.0);
        itemStats.put("LCK", 0.0);
		
        if (enhancement != null) {
			
            int patternId = enhancement.getPatternId();
            int rarity = enhancement.getRarity();
            int level = enhancement.getLevel();
            int iBudget = (int) Math.round(getIBudget(level, rarity) * Stats.ratioByEquipment.get(equipment));

			Map<String, Integer> statPattern = patterns.get(patternId).getStats();
			
            Set<String> keyEntry = itemStats.keySet();
			
            double valTotal = 0;

            for (String key : keyEntry) {
                double stat = ((iBudget * statPattern.get(key)) / 100);
                itemStats.put(key, stat);
                valTotal = (valTotal + stat);
            }

            Object[] keyArray = keyEntry.toArray();

            int i = 0;
            while (valTotal < iBudget) {
                String key = (String) keyArray[i];
                double statVal = (itemStats.get(key) + 1.0D);
                itemStats.put(key, statVal);

                valTotal += 1.0D;

                i++;
                if (i > (keyArray.length - 1))
                    i = 0;
            }
        }
        return itemStats;
    }

    public void applyFloodFilter(User user, String message) {
        long lastMsgTime = ((Long) user.properties.get(Users.LAST_MESSAGE_TIME) + ConfigData.ANTI_MESSAGEFLOOD_MIN_MSG_TIME);
		
        if (lastMsgTime >= System.currentTimeMillis()) {
            user.floodCounter++;
            if (user.floodCounter >= ConfigData.ANTI_MESSAGEFLOOD_TOLERANCE) {
                user.floodWarningsCounter++;
                user.floodCounter = 0;

                this.send(new String[]{"warning", "Please do not flood the server with messages."}, user);
            }
        } else
            user.floodCounter = 0;
        if (message.equals(user.lastMessage)) {
            user.repeatedMsgCounter++;
            if (user.repeatedMsgCounter >= ConfigData.ANTI_MESSAGEFLOOD_MAX_REPEATED) {
                user.floodWarningsCounter++;
                user.repeatedMsgCounter = 0;

                this.send(new String[]{"warning", "Please do not flood the server with messages."}, user);
            }
        } else {
            user.repeatedMsgCounter = 0;
            user.lastMessage = message;
        }
        if (user.floodWarningsCounter >= ConfigData.ANTI_MESSAGEFLOOD_WARNINGS) {
            this.users.mute(user, 2, Calendar.MINUTE);

            user.floodWarningsCounter = 0;
        }
        user.properties.put(Users.LAST_MESSAGE_TIME, System.currentTimeMillis());
    }

    public void sendServerMessage(String message) {
        JSONObject umsg = new JSONObject();
        umsg.put("cmd", "umsg");
        umsg.put("s", message);
		
        send(umsg, this.zone.getChannelList());
    }

    public void sendModal(String message, String glow, User user) {
        JSONObject umsg = new JSONObject();
        umsg.put("cmd", "popupmsg");
        umsg.put("strMsg", message);
        umsg.put("strGlow", glow);
        send(umsg, user);
    }

    public void sendToUsers(JSONObject params) {
        ext.sendResponse(params, -1, null, zone.getChannelList());
    }

    public void sendToUsers(String[] params) {
        ext.sendResponse(params, -1, null, zone.getChannelList());
    }

    public void send(JSONObject params, LinkedList<SocketChannel> channels) {
        ext.sendResponse(params, -1, null, channels);
    }

    public void send(JSONObject params, User user) {
        if (user == null || params == null)
            return;
        LinkedList<SocketChannel> channels = new LinkedList<>();
        channels.add(user.getChannel());

//        SmartFoxServer.log.info("SEND: " + channels.toString());

        ext.sendResponse(params, -1, user, channels);
    }

    public void send(String[] params, SocketChannel chan) {
        if (chan == null || params == null)
            return;
        LinkedList<SocketChannel> channels = new LinkedList<>();
        channels.add(chan);
        ext.sendResponse(params, -1, null, channels);
    }

    public void send(String[] params, User user) {
        if (user == null || params == null)
            return;
        LinkedList<SocketChannel> channels = new LinkedList<>();
        channels.add(user.getChannel());
        ext.sendResponse(params, -1, user, channels);
    }

    public void send(String[] params, LinkedList<SocketChannel> channels) {
        ext.sendResponse(params, -1, null, channels);
    }

    public void sendToRoom(JSONObject params, User user, Room room) {
        if (user == null || room == null)
            return;
        if (user.getRoom() == room.getId())
            ext.sendResponse(params, -1, null, room.getChannellList());
        else
            this.users.kick(user);
    }

    public void sendToRoom(String[] params, User user, Room room) {
        if (user == null || room == null)
            return;
        if (user.getRoom() == room.getId())
        {
//            SmartFoxServer.log.info(room.getChannellList().toString());
            ext.sendResponse(params, -1, null, room.getChannellList());
        } else
            this.users.kick(user);
    }

    public void sendToRoomButOne(JSONObject o, User _user, Room room) {
        if (_user == null || room == null)
            return;
        User[] _users = room.getAllUsersButOne(_user);
        LinkedList<SocketChannel> channels = new LinkedList<>();
        for (User user : _users) {
            if (user == null)
                continue;
            SmartFoxServer.log.info("");
            SmartFoxServer.log.info("");
            SmartFoxServer.log.info("[" + _user.getName() + "] " + user.getName());
            channels.add(user.getChannel());
        }

        send(o, channels);
    }

    public void sendToRoomButOne(String[] o, User _user, Room room) {
        if (_user == null || room == null)
            return;
        User[] _users = room.getAllUsersButOne(_user);
        LinkedList<SocketChannel> channels = new LinkedList<>();
        for (User user : _users) {
            if (user == null)
                continue;
            SmartFoxServer.log.info("");
            SmartFoxServer.log.info("");
            SmartFoxServer.log.info("[" + _user.getName() + "] " + user.getName());
            channels.add(user.getChannel());
        }

        send(o, channels);
    }

    public void sendToGuild(JSONObject params, JSONObject guildObj) {
        JSONArray members = (JSONArray) guildObj.get("ul");
        if (members != null && members.size() > 0)
            for (Iterator<JSONObject> it = members.iterator(); it.hasNext();) {
                JSONObject member = it.next();
                User guildMember = this.zone.getUserByName(member.get("userName").toString().toLowerCase());
                if (guildMember != null)
                    this.send(params, guildMember);
            }
    }
	
    public String toProperNumber(int amount) {
        DecimalFormat formatter = new DecimalFormat("#,###");
        return formatter.format(amount);
    }

    public void sendToGuild(String[] params, JSONObject guildObj) {
        JSONArray members = (JSONArray) guildObj.get("ul");
        if (members != null && members.size() > 0)
            for (Iterator<JSONObject> it = members.iterator(); it.hasNext();) {
                JSONObject member = it.next();
                User guildMember = this.zone.getUserByName(member.get("userName").toString().toLowerCase());
                if (guildMember != null)
                    this.send(params, guildMember);
            }
    }

    public void sendGuildUpdate(JSONObject guildObj) {
        sendGuildUpdateButOne(null, guildObj);
    }

    public void sendGuildUpdateButOne(User user, JSONObject guildObj) {
        JSONObject updateGuild = new JSONObject();

        JSONArray members = (JSONArray) guildObj.get("ul");
        if (members != null && members.size() > 0)
            for (Iterator<JSONObject> it = members.iterator(); it.hasNext();) {
                JSONObject member = it.next();
                User guildMember = this.zone.getUserByName(member.get("userName").toString().toLowerCase());
                if (guildMember != null && !(user != null && guildMember.equals(user))) {
                    guildMember.properties.put("guildobj", guildObj);
                    updateGuild.put("cmd", "updateGuild");
                    updateGuild.put("guild", guildObj);

                    this.send(updateGuild, guildMember);
                }
            }
    }

}
