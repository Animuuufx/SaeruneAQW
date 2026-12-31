package aqworlds.world.users;

import aqworlds.config.ConfigData;
import aqworlds.utils.Achievement;
import aqworlds.utils.Quests;
import aqworlds.utils.Settings;
import aqworlds.world.World;
import aqworlds.world.StaffManager;
import aqworlds.world.avatars.State;
import aqworlds.db.model.*;
import aqworlds.db.model.Class;
import aqworlds.tasks.KickUser;
import aqworlds.tasks.Regeneration;
import aqworlds.tasks.RemoveAura;
import aqworlds.world.party.PartyInfo;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import it.gotoandplay.smartfoxserver.data.Zone;
import it.gotoandplay.smartfoxserver.exceptions.LoginException;
import it.gotoandplay.smartfoxserver.extensions.ExtensionHelper;
import java.io.IOException;
import java.nio.channels.SocketChannel;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.*;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.TimeUnit;
import jdbchelper.BeanCreator;
import jdbchelper.JdbcException;
import jdbchelper.NoResultException;
import jdbchelper.QueryResult;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;
import net.sf.json.JsonConfig;

public class Users {

    public static final BeanCreator<ConcurrentHashMap> userProperties = new BeanCreator<ConcurrentHashMap>() {

        @Override
        public ConcurrentHashMap<Object, Object> createBean(ResultSet rs) throws SQLException {
            ConcurrentHashMap properties = new ConcurrentHashMap();

            properties.put(Users.DATABASE_ID, rs.getInt("id"));
            properties.put(Users.USERNAME, rs.getString("Name"));
            properties.put(Users.LEVEL, rs.getInt("Level"));
            properties.put(Users.STAT_POINTS, rs.getInt("StatPoints"));
            properties.put(Users.STAT_STRENGTH, rs.getInt("StatStrength"));
            properties.put(Users.STAT_INTELLECT, rs.getInt("StatIntellect"));
            properties.put(Users.STAT_DEXTERITY, rs.getInt("StatDexterity"));
            properties.put(Users.STAT_ENDURANCE, rs.getInt("StatEndurance"));
            properties.put(Users.STAT_WISDOM, rs.getInt("StatWisdom"));
            properties.put(Users.STAT_LUCK, rs.getInt("StatLuck"));
            properties.put(Users.ACCESS, rs.getInt("Access"));
            properties.put(Users.STAFF_RANK_ID, rs.getInt("StaffRankID"));
            properties.put(Users.PERMAMUTE_FLAG, rs.getInt("PermamuteFlag"));
            properties.put(Users.GENDER, rs.getString("Gender"));
            properties.put(Users.COLOR_HAIR, Integer.valueOf(rs.getString("ColorHair"), 16));
            properties.put(Users.COLOR_SKIN, Integer.valueOf(rs.getString("ColorSkin"), 16));
            properties.put(Users.COLOR_EYE, Integer.valueOf(rs.getString("ColorEye"), 16));
            properties.put(Users.COLOR_BASE, Integer.valueOf(rs.getString("ColorBase"), 16));
            properties.put(Users.COLOR_TRIM, Integer.valueOf(rs.getString("ColorTrim"), 16));
            properties.put(Users.COLOR_ACCESSORY, Integer.valueOf(rs.getString("ColorAccessory"), 16));
            properties.put(Users.HAIR_ID, rs.getInt("HairID"));
            properties.put(Users.GUILD_ID, rs.getInt("GuildID"));
            properties.put(Users.SLOTS_AUCTION, rs.getInt("SlotsAuction"));
            properties.put(Users.SLOTS_BAG, rs.getInt("SlotsBag"));
            properties.put(Users.SLOTS_BANK, rs.getInt("SlotsBank"));
            properties.put(Users.SLOTS_HOUSE, rs.getInt("SlotsHouse"));
            properties.put(Users.SLOTS_LOADOUT, rs.getInt("SlotsLoadout"));
            properties.put(Users.UPGRADE_DAYS, rs.getInt("UpgradeDays"));
            properties.put(Users.LAST_AREA, rs.getString("LastArea"));
            properties.put(Users.QUESTS_1, rs.getString("Quests"));
            properties.put(Users.QUESTS_2, rs.getString("Quests2"));
            properties.put(Users.QUEST_DAILY_0, rs.getInt("DailyQuests0"));
            properties.put(Users.QUEST_DAILY_1, rs.getInt("DailyQuests1"));
            properties.put(Users.QUEST_DAILY_2, rs.getInt("DailyQuests2"));
            properties.put(Users.QUEST_MONTHLY_0, rs.getInt("MonthlyQuests0"));
            properties.put(Users.SETTINGS, rs.getInt("Settings"));
            properties.put(Users.ACHIEVEMENT, rs.getInt("Achievement"));
            properties.put(Users.GUILD_RANK, rs.getInt("Rank"));
            properties.put(Users.PVP_KILLS, rs.getInt("KillCount"));
            properties.put(Users.PVP_DEATHS, rs.getInt("DeathCount"));
            properties.put(Users.TITLE_ID, rs.getInt("TitleID"));
            return properties;
        }
    };

    public static final String TITLE_ID = "titleid";
    public static final String STAT_POINTS = "statPoints";
    public static final String STAT_STRENGTH = "statStrength";
    public static final String STAT_INTELLECT = "statIntellect";
    public static final String STAT_DEXTERITY = "statDexterity";
    public static final String STAT_ENDURANCE = "statEndurance";
    public static final String STAT_WISDOM = "statWisdom";
    public static final String STAT_LUCK = "statLuck";
    public static final String TRADE_TARGET = "tradetgt";
    public static final String TRADE_OFFERS = "offer";
    public static final String TRADE_OFFERS_ENHID = "offerenh";
    public static final String TRADE_GOLD = "tradegold";
    public static final String TRADE_COINS = "tradecoins";
    public static final String TRADE_LOCK = "tradelock";
    public static final String TRADE_DEAL = "tradedeal";
    public static final String ITEM_OFFER = "offer";
    public static final String ITEM_OFFER_ENHANCEMENT = "offerenh";
    public static final String REQUESTED_TRADE = "requestedtrade";

    public static final String PERFECT_TIMINGS = "perfecttimings";
    public static final String LANGUAGE = "language";
    public static final String REQUESTED_GUILD_WAR = "requestedguildwar";
    public static final String ACCESS = "access";
    public static final String STAFF_RANK_ID = "staffRankId";
    public static final String STAFF_RANK = "staffRank";
    public static final String STAFF_PERMISSIONS = "staffPermissions";
    public static final String ACHIEVEMENT = "ia0";
    public static final String PERMAMUTE_FLAG = "permamute";
    public static final String AFK = "afk";
    public static final String FRAME = "frame";
    public static final String HP = "hp";
    public static final String HP_MAX = "hpmax";
    public static final String MP = "mp";
    public static final String MP_MAX = "mpmax";
    public static final String LEVEL = "level";
    public static final String PAD = "pad";
    public static final String USER_STATE = "state";
    public static final String TARGETS = "targets";
    public static final String TX = "tx";
    public static final String TY = "ty";
    public static final String USERNAME = "username";
    public static final String ELEMENT = "none";
    public static final String FACTIONS = "factions";
    public static final String CLASS_NAME = "classname";
    public static final String CLASS_POINTS = "cp";
    public static final String CLASS_CATEGORY = "classcat";
    public static final String COLOR_ACCESSORY = "coloraccessory";
    public static final String COLOR_BASE = "colorbase";
    public static final String COLOR_EYE = "coloreye";
    public static final String COLOR_HAIR = "colorhair";
    public static final String COLOR_SKIN = "colorskin";
    public static final String COLOR_TRIM = "colortrim";
    public static final String DATABASE_ID = "dbId";
    public static final String GENDER = "gender";
    public static final String FOUNDER = "founder";
    public static final String UPGRADE_DAYS = "upgdays";
    public static final String AURAS = "auras";
    public static final String EQUIPMENT = "equipment";
    public static final String WEAR_EQUIPMENT = "wearequipment";
    public static final String GUILD_RANK = "guildrank";
    public static final String GUILD = "guildobj";
    public static final String GUILD_ID = "guildid";
    public static final String PARTY_ID = "partyId";
    public static final String PVP_TEAM = "pvpteam";
    public static final String PVP_KILLS = "pvpkills";
    public static final String PVP_DEATHS = "pvpdeaths";
    public static final String REQUESTED_FRIEND = "requestedfriend";
    public static final String REQUESTED_PARTY = "requestedparty";
    public static final String REQUESTED_DUEL = "requestedduel";
    public static final String REQUESTED_GUILD = "requestedguild";
    public static final String HAIR_ID = "hairId";
    public static final String LAST_AREA = "lastarea";
    public static final String SETTINGS = "settings";
    public static final String DAILY = "dailyobj";
    public static final String BOOST_XP = "xpboost";
    public static final String BOOST_GOLD = "goldboost";
    public static final String BOOST_COINS = "coinsboost";
    public static final String BOOST_CP = "cpboost";
    public static final String BOOST_REP = "repboost";
    public static final String SLOTS_BAG = "bagslots";
    public static final String SLOTS_AUCTION = "auctionslots";
    public static final String SLOTS_BANK = "bankslots";
    public static final String SLOTS_HOUSE = "houseslots";
    public static final String SLOTS_LOADOUT = "loadoutslots";
    public static final String ITEM_WEAPON = "weaponitem";
    public static final String ITEM_WEAPON_ENHANCEMENT = "weaponitemenhancement";
    public static final String ITEM_HOUSE_INVENTORY = "houseitems";
    public static final String DROPS = "drops";
    public static final String TEMPORARY_INVENTORY = "tempinventory";
    public static final String STATS = "stats";
    public static final String QUESTS = "quests";
    public static final String QUESTS_1 = "quests1";
    public static final String QUESTS_2 = "quests2";
    public static final String QUEST_DAILY_0 = "dailyquests0";
    public static final String QUEST_DAILY_1 = "dailyquests1";
    public static final String QUEST_DAILY_2 = "dailyquests2";
    public static final String QUEST_MONTHLY_0 = "monthlyquests0";
    public static final String REGENERATION = "regenaration";
    public static final String RESPAWN_TIME = "respawntime";
    public static final String LAST_MESSAGE_TIME = "lastmessagetime";
    public static final String REQUEST_COUNTER = "requestcounter";
    public static final String REQUEST_WARNINGS_COUNTER = "requestwarncounter";
    public static final String REQUEST_LAST = "requestlast";
    public static final String REQUEST_REPEATED_COUNTER = "requestrepeatedcounter";
    public static final String REQUEST_LAST_MILLISECONDS = "requestlastmili";
    public static final String REQUEST_BOTTING_COUNTER = "requestbotcounter";
    public static final String ROOM_QUEUED = "roomqueued";
    public static final String PVP_QUEUED = "pvpqueued";
    public static final String SKILLS = "skills";

    public static final int STATE_DEAD = 0;
    public static final int STATE_NORMAL = 1;
    public static final int STATE_COMBAT = 2;

    private final Zone zone;
    private final World world;
    private final ExtensionHelper helper;
    private final Map<String, Calendar> mutes = new HashMap<>();
    private static int[] arrRanks;

    public Users(Zone zone, World world) {
        this.world = world;
        this.zone = zone;
        this.helper = ExtensionHelper.instance();
    }

    private void safeCloseChan(SocketChannel chan) {
        try {
            Thread.sleep(1000);
            chan.close();
        } catch (IOException | InterruptedException ignored) {
        }
    }

    private boolean isLoggedInByData(User user) {
        return user != null;
    }

    private void multiLogin(User user, SocketChannel chan) {
        this.world.send(new String[]{"multiLoginWarning"}, chan);
        kick(user);
        safeCloseChan(chan);
    }

    public void login(String name, String hash, SocketChannel chan) {
        try {
            int databaseId = this.world.db.getJdbc().queryForInt("SELECT id FROM users WHERE Name = ? AND Hash = ? LIMIT 1", name, hash);

            User userCheck = this.zone.getUserByName(name);

            if (isLoggedInByData(userCheck)) {
                SmartFoxServer.log.warning("Multi login prevented (01) : " + name);
                multiLogin(userCheck, chan);
                return;
            }

            User user = this.helper.canLogin(name, hash, chan, this.zone.getName(), true);
            user.properties = this.world.db.getJdbc().queryForObject("SELECT users.*, users_guilds.GuildID, users_guilds.Rank FROM users LEFT JOIN users_guilds ON users_guilds.UserID = users.id WHERE users.id = ?", userProperties, databaseId);

            if (user.properties == null) {
                failLogin(name, chan);
                return;
            }

            // Resolve database rank and permissions before maintenance/login gates.
            this.world.staffManager.applyUserRank(user);

            String[] loginResponse = new String[]{"loginResponse", "true", String.valueOf(user.getUserId()), name, this.world.messageOfTheDay, new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss").format(new Date()), this.world.newsString};

            if (!this.world.staffManager.hasPermission(user, "server.maintenance.bypass") && ConfigData.STAFF_ONLY) {
                loginResponse = new String[]{"loginResponse", "false", "-1", name, "A game update/maintenance is currently on-going. Only staff members can enter the server at the moment."};
                world.send(loginResponse, user);
                return;
            }

            if (isIpConnectionMaxExceeded(user)) {
                loginResponse = new String[]{"loginResponse", "false", "-1", name, "Connection failed: Maximum number of connections from your IP address has been exceeded. Please try again later"};
                world.send(loginResponse, user);
                return;
            }

            processLogin(user);

            sendPreferences(user, Settings.PARTY);
            sendPreferences(user, Settings.GOTO);
            sendPreferences(user, Settings.FRIEND);
            sendPreferences(user, Settings.WHISPER);
            sendPreferences(user, Settings.TOOLTIPS);
            sendPreferences(user, Settings.DUEL);
            sendPreferences(user, Settings.GUILD);
            sendPreferences(user, Settings.TRADE);

            this.world.send(loginResponse, user);

        } catch (NoResultException nre) {
            failLogin(name, chan);
            SmartFoxServer.log.severe("NoResultException during login: " + nre.getMessage());
        } catch (JdbcException je) {
            failLogin(name, chan);
            SmartFoxServer.log.severe("JdbcException during login: " + je.getMessage());
        } catch (LoginException ex) {
            failLogin(name, chan);
            SmartFoxServer.log.severe("Login error: " + ex.getMessage());
        }

    }

    /**
     * Checks if the number of active connections from the same IP exceeds the limit.
     * @param user The user attempting to connect.
     * @return true if the connection limit is exceeded, false otherwise.
     */
    private boolean isIpConnectionMaxExceeded(User user) {
        int count = 0;

        try {
            String userIp = user.getIpAddress();
            LinkedList<SocketChannel> allUsers = zone.getChannelList();

            for (SocketChannel u : allUsers) {
                String ipAddress = u.getRemoteAddress().toString().substring(1).split(":")[0];

                if (ipAddress.equals(userIp)) count++;
            }
        } catch (IOException e) {
            SmartFoxServer.log.severe(e.getMessage());
        }

        return count > ConfigData.MAX_CONNECTION;
    }

    private void failLogin(String name, SocketChannel chan) {
        String[] loginResponse = new String[]{"loginResponse", "false", "-1", name, "User Data for '" + name + "' could not be retrieved. Please contact the staff to resolve the issue."};
        this.world.send(loginResponse, chan);
    }

    public void sendUotls(User user, boolean showHp, boolean showHpMax, boolean showMp, boolean showMpMax, boolean showSp, boolean showLevel, boolean showState) {
        JSONObject uotls = new JSONObject();
        JSONObject o = new JSONObject();

        uotls.put("cmd", "uotls");

        State state = (State) user.properties.get(Users.USER_STATE);

        if (showHp) o.put("intHP", state.getHealth());
        if (showHpMax) o.put("intHPMax", state.getMaxHealth());
        if (showMp) o.put("intMP", state.getMana());
        if (showMpMax) o.put("intMPMax", state.getMaxMana());
        if (showLevel) o.put("intLevel", user.properties.get(Users.LEVEL));
        if (showSp) o.put("intSP", state.getStamina());
        if (showState) o.put("intState", state.getState());

        uotls.put("o", o);
        uotls.put("unm", user.getName());

        this.world.send(uotls, this.world.zone.getRoom(user.getRoom()).getChannellList());
    }

    public boolean isMute(User user) {
        if (this.mutes.containsKey(user.getName())) {
            Calendar cal = this.mutes.get(user.getName());

            if (cal.getTimeInMillis() > System.currentTimeMillis())
                return true;
            else
                this.mutes.remove(user.getName());
        }

        return false;
    }

    public void mute(User user, int value, int type) {
        Calendar cal = Calendar.getInstance();
        cal.add(type, value);

        this.mutes.put(user.getName(), cal);
    }

    public int getBankCount(User user) {
        int bankCount = 0;
        QueryResult bankResult = this.world.db.getJdbc().query("SELECT ItemID FROM users_items WHERE Bank = 1 AND UserID = ?", user.properties.get(Users.DATABASE_ID));

        while(bankResult.next()) {
            int itemid = bankResult.getInt("ItemID");
            if (!this.world.items.get(itemid).isCoins()) {
                ++bankCount;
            }
        }

        bankResult.close();
        return bankCount;
    }

    public void levelUp(User user, int level) {
        int oldLevel = (Integer) user.properties.get(Users.LEVEL);
        int newLevel = Math.min(level, this.world.coreValues.get("intLevelMax").intValue());
        int levelsGained = Math.max(0, newLevel - oldLevel);
        int currentStatPoints = (Integer) user.properties.get(Users.STAT_POINTS);
        int newStatPoints = currentStatPoints + (levelsGained * 3);

        // Persist the level and its stat-point reward together to prevent duplicate awards.
        this.world.db.getJdbc().run(
                "UPDATE users SET Level = ?, Exp = 0, StatPoints = ? WHERE id = ?",
                newLevel, newStatPoints, user.properties.get(Users.DATABASE_ID)
        );

        user.properties.put(Users.LEVEL, newLevel);
        user.properties.put(Users.STAT_POINTS, newStatPoints);

        sendStats(user, true);

        JSONObject levelUp = new JSONObject();
        levelUp.put("cmd", "levelUp");
        levelUp.put("intLevel", newLevel);
        levelUp.put("intExpToLevel", this.world.getExpToLevel(newLevel));
        levelUp.put("intStatPoints", newStatPoints);
        this.world.send(levelUp, user);
    }

    public void giveRewards(User user, int exp, int gold, int coins, int cp, int rep, int factionId, int fromId, String npcType) {
        boolean xpBoost = (Boolean) user.properties.get(Users.BOOST_XP);
        boolean goldBoost = (Boolean) user.properties.get(Users.BOOST_GOLD);
        boolean coinsBoost = (Boolean) user.properties.get(Users.BOOST_COINS);
        boolean repBoost = (Boolean) user.properties.get(Users.BOOST_REP);
        boolean cpBoost = (Boolean) user.properties.get(Users.BOOST_CP);

        /* Calculations */
        int calcExp = xpBoost ? (exp * (1 + this.world.EXP_RATE)) : (exp * this.world.EXP_RATE);
        int calcGold = goldBoost ? (gold * (1 + this.world.GOLD_RATE)) : (gold * this.world.GOLD_RATE);
        int calcCoins = coinsBoost ? (coins * (1 + this.world.COINS_RATE)) : (coins * this.world.COINS_RATE);
        int calcRep = repBoost ? (rep * (1 + this.world.REP_RATE)) : (rep * this.world.REP_RATE);
        int calcCp = cpBoost ? (cp * (1 + this.world.CP_RATE)) : (cp * this.world.CP_RATE);

        for (Object o : ((JSONObject) user.properties.get(Users.EQUIPMENT)).values()) {
            Item item = world.items.get(((JSONObject) o).getInt("ItemID"));
            if(item.getMeta() != null && item.getMeta().contains(":")) {
                for (String sMeta : item.getMeta().split(",")) {
                    String[] param = sMeta.split(":");
                    String metaEffectType = param[0].toLowerCase();
                    double value = Double.parseDouble(param[1]);

                    switch (metaEffectType) {
                        case "exp":
                            calcExp *= 1.0 + value;
                            break;
                        case "gold":
                            calcGold *= 1.0 + value;
                            break;
                        case "coins":
                            calcCoins *= 1.0 + value;
                            break;
                        case "rep":
                            calcRep *= 1.0 + value;
                            break;
                        case "cp":
                            calcCp *= 1.0 + value;
                            break;
                    }
                }
            }
        }

        int maxLevel = this.world.coreValues.get("intLevelMax").intValue();
        int expReward = (Integer) user.properties.get(Users.LEVEL) < maxLevel ? calcExp : 0;

        int classPoints = (Integer) user.properties.get(Users.CLASS_POINTS);
        int userLevel = (Integer) user.properties.get(Users.LEVEL);
        int userCp = Math.min(calcCp + classPoints, 302500);
        int curRank = getRankFromPoints((Integer)user.properties.get(Users.CLASS_POINTS));
        Map factions = (Map) user.properties.get(Users.FACTIONS);

        world.db.getJdbc().beginTransaction();
        try {
            QueryResult userResult = this.world.db.getJdbc().query("SELECT Gold, Coins, Exp FROM users WHERE id = ? FOR UPDATE", user.properties.get(Users.DATABASE_ID));
            if (userResult.next()) {
                int userXp = userResult.getInt("Exp") + expReward;
                int userGold = userResult.getInt("Gold");
                int userCoins = userResult.getInt("Coins");
                userResult.close();

                JSONObject addGCE = new JSONObject();

                addGCE.put("cmd", "addGoldExp");
                addGCE.put("id", fromId);

                addGCE.put("typ", npcType);

                if (userLevel < maxLevel) {
                    addGCE.put("intExp", expReward);

                    if (xpBoost)
                        addGCE.put("bonusExp", (expReward / 2));
                }

                if (curRank != 10 && calcCp > 0) {
                    addGCE.put("iCP", calcCp);
                    if (cpBoost)
                        addGCE.put("bonusCP", calcCp / 2);

                    user.properties.put(Users.CLASS_POINTS, userCp);
                }

                if (userGold < world.coreValues.get("intGoldCap")) {
                    addGCE.put("intGold", calcGold);
                    userGold += calcGold;
                }

                if (userCoins < world.coreValues.get("intCoinsCap")) {
                    addGCE.put("intCoins", calcCoins);
                    userCoins += calcCoins;
                }

                if (factionId > 1) {
                    int rewardRep = Math.min(calcRep, 302500);

                    addGCE.put("FactionID", factionId);
                    addGCE.put("iRep", rewardRep);

                    if (repBoost)
                        addGCE.put("bonusRep", rewardRep / 2);

                    if (factions.containsKey(factionId)) {
                        this.world.db.getJdbc().run("UPDATE users_factions SET Reputation = (Reputation + ?) WHERE UserID = ? AND FactionID = ?", rewardRep, user.properties.get(Users.DATABASE_ID), factionId);
                        factions.put(factionId, (Integer) factions.get(factionId) + rewardRep);
                    } else {
                        this.world.db.getJdbc().holdConnection();
                        this.world.db.getJdbc().run("INSERT INTO users_factions (UserID, FactionID, Reputation) VALUES (?, ?, ?)", user.properties.get(Users.DATABASE_ID), factionId, rewardRep);
                        factions.put(factionId, rewardRep);
                        int charFactionId = Long.valueOf(this.world.db.getJdbc().getLastInsertId()).intValue();
                        this.world.db.getJdbc().releaseConnection();

                        JSONObject faction = new JSONObject();
                        faction.put("FactionID", factionId);
                        faction.put("bitSuccess", 1);
                        faction.put("CharFactionID", charFactionId);
                        faction.put("sName", this.world.factions.get(factionId));
                        faction.put("iRep", rewardRep);

                        JSONObject addFaction = new JSONObject();
                        addFaction.put("cmd", "addFaction");
                        addFaction.put("faction", faction);
                        this.world.send(addFaction, user);
                    }
                }

                this.world.send(addGCE, user);

                if (calcGold > 0 || calcCoins > 0 || expReward > 0 && userLevel != maxLevel)
                    this.world.db.getJdbc().run("UPDATE users SET Gold = ?, Coins = ?, Exp = ? WHERE id = ?", userGold, userCoins, userXp, user.properties.get(Users.DATABASE_ID));

                while (userXp >= this.world.getExpToLevel(userLevel)) {
                    userXp -= this.world.getExpToLevel(userLevel);
                    userLevel++;
                }

                if (userLevel != (Integer) user.properties.get(Users.LEVEL)) {
                    levelUp(user, userLevel);
                    userXp = 0;
                }

                JSONObject eqp = (JSONObject) user.properties.get(Users.EQUIPMENT);
                JSONObject oldItem = eqp.getJSONObject("ar");
                if (curRank != 10 && calcCp > 0) {
                    eqp = (JSONObject)user.properties.get(Users.EQUIPMENT);
                    if (eqp.has("ar")) {
                        int itemId = oldItem.getInt("ItemID");
                        this.world.db.getJdbc().run("UPDATE users_items SET Quantity = ? WHERE ItemID = ? AND UserID = ?", userCp, itemId, user.properties.get(Users.DATABASE_ID));
                        if (getRankFromPoints(userCp) > curRank)
                            loadSkills(user, this.world.items.get(itemId), userCp);
                    }
                }
            }
            userResult.close();
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
            SmartFoxServer.log.severe("Error in rewards transaction: " + je.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();
        }
    }

    public String getMuteMessage(double seconds) {
        if (seconds <= 60.0D) {
            return String.format("You are muted! Chat privileges have been temporarily revoked. (%d second(s) remaining)", Math.round(seconds));
        } else {
            double minutes = seconds / 60.0D;
            if (minutes <= 60.0D) {
                return String.format("You are muted! Chat privileges have been temporarily revoked. (%d minute(s) and %d second(s) remaining)", Math.round(minutes), Math.round(seconds % 60.0D));
            } else {
                double hours = minutes / 60.0D;
                if (hours <= 24.0D) {
                    return String.format("You are muted! Chat privileges have been temporarily revoked. (%d hour(s) and %d minute(s) remaining)", Math.round(hours), Math.round(hours % 60.0D));
                } else {
                    double days = hours / 24.0D;
                    return String.format("You are muted! Chat privileges have been temporarily revoked. (%d day(s) and %d hour(s) remaining)", Math.round(days), Math.round(days % 24.0D));
                }
            }
        }
    }

    public int getMuteTimeInDays(User user) {
        return this.mutes.containsKey(user.getName()) ? Long.valueOf(TimeUnit.MILLISECONDS.toDays(this.mutes.get(user.getName()).getTimeInMillis() - System.currentTimeMillis())).intValue() : 0;
    }

    public int getMuteTimeInHours(User user) {
        return this.mutes.containsKey(user.getName()) ? Long.valueOf(TimeUnit.MILLISECONDS.toHours(this.mutes.get(user.getName()).getTimeInMillis() - System.currentTimeMillis())).intValue() : 0;
    }

    public int getMuteTimeInMinutes(User user) {
        return this.mutes.containsKey(user.getName()) ? Long.valueOf(TimeUnit.MILLISECONDS.toMinutes(this.mutes.get(user.getName()).getTimeInMillis() - System.currentTimeMillis())).intValue() : 0;
    }

    public int getMuteTimeInSeconds(User user) {
        return this.mutes.containsKey(user.getName()) ? Long.valueOf(TimeUnit.MILLISECONDS.toSeconds(this.mutes.get(user.getName()).getTimeInMillis() - System.currentTimeMillis())).intValue() : 0;
    }

    public void unmute(User user) {
        if (this.mutes.containsKey(user.getName()))
            this.mutes.remove(user.getName());
    }

    public boolean hasAura(User user, int auraId) {
        Set<RemoveAura> auras = (Set<RemoveAura>) user.properties.get(Users.AURAS);
        for (RemoveAura ra : auras) {
            Aura aura = ra.getAura();
            if (aura.getId() == auraId)
                return true;
        }

        return false;
    }

    public void removeAura(User user, RemoveAura ra) {
        Set<RemoveAura> auras = (Set<RemoveAura>) user.properties.get(Users.AURAS);
        if (auras != null) auras.remove(ra);
        UserState state = (UserState) user.properties.get(Users.USER_STATE);
        if (state != null) state.removeAura(ra);
        ra.cancel();
    }

    public RemoveAura applyAura(User user, Aura aura) {
        Set<RemoveAura> auras = (Set<RemoveAura>) user.properties.get(Users.AURAS);
        RemoveAura ra = new RemoveAura(this.world, aura, user);
        ra.setRunning(this.world.scheduleTask(ra, aura.getDuration(), TimeUnit.SECONDS));
        auras.add(ra);
        UserState state = (UserState) user.properties.get(Users.USER_STATE);
        if (state != null) state.addAura(ra);
        return ra;
    }

    private void processLogin(User user) {
        StaffManager.Rank staffRank = this.world.staffManager.getRank(user);
        SmartFoxServer.log.fine(user.getName() + " logged in with staff rank " + staffRank.name + ".");

        user.properties.put(Users.REQUEST_COUNTER, 0);
        user.properties.put(Users.REQUEST_WARNINGS_COUNTER, 0);
        user.properties.put(Users.REQUEST_REPEATED_COUNTER, 0);
        user.properties.put(Users.REQUEST_LAST, "");
        user.properties.put(Users.REQUEST_LAST_MILLISECONDS, System.currentTimeMillis());
        user.properties.put(Users.PERFECT_TIMINGS, System.currentTimeMillis());
        user.properties.put(Users.REQUEST_BOTTING_COUNTER, 0);

        user.properties.put(Users.STATS, new Stats(user, this.world));

        user.properties.put(Users.REGENERATION, new Regeneration(user, this.world));

        user.properties.put(Users.EQUIPMENT, new JSONObject());
        user.properties.put(Users.WEAR_EQUIPMENT, new JSONObject());

        user.properties.put(Users.GUILD, getGuildObject((Integer) user.properties.get(Users.GUILD_ID)));

        user.properties.put(Users.AURAS, Collections.newSetFromMap(new ConcurrentHashMap<RemoveAura, Boolean>()));

        user.properties.put(Users.LAST_MESSAGE_TIME, System.currentTimeMillis());

        user.properties.put(Users.PARTY_ID, -1);

        user.properties.put(Users.QUESTS, new HashSet<Integer>());

        user.properties.put(Users.DROPS, new HashMap());

        user.properties.put(Users.SKILLS, new HashMap<String, Integer>());

        user.properties.put(Users.FACTIONS, new HashMap());

        user.properties.put(Users.TEMPORARY_INVENTORY, new HashMap<Integer, Integer>());

        user.properties.put(Users.BOOST_XP, false);
        user.properties.put(Users.BOOST_GOLD, false);
        user.properties.put(Users.BOOST_COINS, false);
        user.properties.put(Users.BOOST_CP, false);
        user.properties.put(Users.BOOST_REP, false);

        user.properties.put(Users.REQUESTED_PARTY, new HashSet());
        user.properties.put(Users.REQUESTED_FRIEND, new HashSet());
        user.properties.put(Users.REQUESTED_DUEL, new HashSet());
        user.properties.put(Users.REQUESTED_GUILD, new HashSet());
        user.properties.put(Users.REQUESTED_GUILD_WAR, new HashSet());
        user.properties.put(Users.REQUESTED_TRADE, new HashSet());

        user.properties.put(Users.ITEM_OFFER, new HashMap());
        user.properties.put(Users.ITEM_OFFER_ENHANCEMENT, new HashMap());
        user.properties.put(Users.TRADE_TARGET, -1);
        user.properties.put(Users.TRADE_GOLD, 0);
        user.properties.put(Users.TRADE_COINS, 0);
        user.properties.put(Users.TRADE_LOCK, false);
        user.properties.put(Users.TRADE_DEAL, false);

        user.properties.put(Users.USER_STATE, new UserState(world, user, 100, 100));
        user.properties.put(Users.AFK, false);
        user.properties.put(Users.PVP_TEAM, 0);
    }

    public void log(User user, String violation, String details) {
        int userId = (Integer)user.properties.get(Users.DATABASE_ID);
        world.db.getJdbc().run("INSERT INTO users_logs (UserID, Violation, Details) VALUES (?, ?, ?)", userId, violation, details);

        if (!user.isBeingKicked)
            this.world.send(new String[]{"suspicious"}, user);
    }

    public void changePreferences(User user, String pref, boolean value) {
        int ia1 = (Integer)user.properties.get(Users.SETTINGS);
        ia1 = Settings.setPreferences(pref, ia1, value);
        user.properties.put(Users.SETTINGS, ia1);

        JSONObject uotls = new JSONObject();
        uotls.put("cmd", "uotls");
        uotls.put("unm", user.getName());

        if (pref.equals(Settings.HELM)) {
            uotls.put("o", new JSONObject().put("showHelm", Settings.getPreferences(Settings.HELM, ia1)));
            world.sendToRoomButOne(uotls, user, world.zone.getRoom(user.getRoom()));
        }

        if (pref.equals(Settings.CLOAK)) {
            uotls.put("o", new JSONObject().put("showCloak", Settings.getPreferences(Settings.CLOAK, ia1)));
            world.sendToRoomButOne(uotls, user, world.zone.getRoom(user.getRoom()));
        }

        sendPreferences(user, pref);

        world.db.getJdbc().run("UPDATE users SET Settings = ? WHERE id = ?", ia1, user.properties.get(Users.DATABASE_ID));
    }

    public void recoverPreference(User user, String pref) {
        int ia1 = (Integer) user.properties.get(Users.SETTINGS);
        boolean value = Settings.getPreferences(pref, ia1);

        JSONObject uotls = new JSONObject();
        uotls.put("cmd", "uotls");
        uotls.put("unm", user.getName());

        if (pref.equals(Settings.HELM)){
            if (value)
                world.send(new String[]{"server", Settings.HELM_MESSAGE_ON}, user);
            else
                world.send(new String[]{"warning", Settings.HELM_MESSAGE_OFF}, user);

            uotls.put("o", new JSONObject().put("showHelm", Settings.getPreferences(Settings.HELM, ia1)));
            world.sendToRoomButOne(uotls, user, world.zone.getRoom(user.getRoom()));
        }
        if (pref.equals(Settings.CLOAK)) {
            if (value)
                world.send(new String[]{"server", Settings.CLOAK_MESSAGE_ON}, user);
            else
                world.send(new String[]{"warning", Settings.CLOAK_MESSAGE_OFF}, user);

            uotls.put("o", new JSONObject().put("showCloak", Settings.getPreferences(Settings.CLOAK, ia1)));
            world.sendToRoomButOne(uotls, user, world.zone.getRoom(user.getRoom()));
        }
    }

    private void sendPreferences(User user, String pref) {
        int ia1 = (Integer) user.properties.get(Users.SETTINGS);
        boolean value = Settings.getPreferences(pref, ia1);

        if (pref.equals(Settings.CLOAK) && value)
            recoverPreference(user, Settings.CLOAK);
        else if (pref.equals(Settings.CLOAK) && !value)
            recoverPreference(user, Settings.CLOAK);

        if (pref.equals(Settings.HELM) && value)
            recoverPreference(user, Settings.HELM);
        else if (pref.equals(Settings.HELM) && !value)
            recoverPreference(user, Settings.HELM);

        if (pref.equals(Settings.PET) && value)
            this.world.send(new String[]{"server", Settings.PET_MESSAGE_ON}, user);
        else if (pref.equals(Settings.PET) && !value)
            this.world.send(new String[]{"warning", Settings.PET_MESSAGE_OFF}, user);

        if (pref.equals(Settings.PARTY) && value)
            this.world.send(new String[]{"server", Settings.PARTY_MESSAGE_ON}, user);
        else if (pref.equals(Settings.PARTY) && !value)
            this.world.send(new String[]{"warning", Settings.PARTY_MESSAGE_OFF}, user);

        if (pref.equals(Settings.GOTO) && value)
            this.world.send(new String[]{"server", Settings.GOTO_MESSAGE_ON}, user);
        else if (pref.equals(Settings.GOTO) && !value)
            this.world.send(new String[]{"warning", Settings.GOTO_MESSAGE_OFF}, user);

        if (pref.equals(Settings.FRIEND) && value)
            this.world.send(new String[]{"server", Settings.FRIEND_MESSAGE_ON}, user);
        else if (pref.equals(Settings.FRIEND) && !value)
            this.world.send(new String[]{"warning", Settings.FRIEND_MESSAGE_OFF}, user);

        if (pref.equals(Settings.WHISPER) && value)
            this.world.send(new String[]{"server", Settings.WHISPER_MESSAGE_ON}, user);
        else if (pref.equals(Settings.WHISPER) && !value)
            this.world.send(new String[]{"warning", Settings.WHISPER_MESSAGE_OFF}, user);

        if (pref.equals(Settings.TOOLTIPS) && value)
            this.world.send(new String[]{"server", Settings.TOOLTIPS_MESSAGE_ON}, user);
        else if (pref.equals(Settings.TOOLTIPS) && !value)
            this.world.send(new String[]{"warning", Settings.TOOLTIPS_MESSAGE_OFF}, user);

        if (pref.equals(Settings.DUEL) && value)
            this.world.send(new String[]{"server", Settings.DUEL_MESSAGE_ON}, user);
        else if (pref.equals(Settings.DUEL) && !value)
            this.world.send(new String[]{"warning", Settings.DUEL_MESSAGE_OFF}, user);

        if (pref.equals(Settings.GUILD) && value)
            this.world.send(new String[]{"server", Settings.GUILD_MESSAGE_ON}, user);
        else if (pref.equals(Settings.GUILD) && !value)
            this.world.send(new String[]{"warning", Settings.GUILD_MESSAGE_OFF}, user);

        if (pref.equals(Settings.TRADE) && value)
            world.send(new String[]{"server", Settings.TRADE_MESSAGE_ON}, user);
        else if (pref.equals(Settings.TRADE) && !value)
            world.send(new String[]{"warning", Settings.TRADE_MESSAGE_OFF}, user);
    }

    public void updateClass(User user, Item item, int classPoints) {
        JSONObject updateClass = new JSONObject();

        updateClass.put("cmd", "updateClass");
        updateClass.put("iCP", classPoints);
        updateClass.put("sClassCat", item.classObj.getCategory());
        updateClass.put("sDesc", item.classObj.getDescription());
        updateClass.put("sStats", item.classObj.getStatsDescription());
        updateClass.put("uid", user.getUserId());

        if (item.classObj.getManaRegenerationMethods().contains(":")) {
            JSONArray aMRM = new JSONArray();
            for (String s : item.classObj.getManaRegenerationMethods().split(","))
                aMRM.add(s + "\r");
            updateClass.put("aMRM", aMRM);
        } else
            updateClass.put("aMRM", item.classObj.getManaRegenerationMethods());

        updateClass.put("sClassName", item.getName());

        this.world.send(updateClass, user);

        updateClass.clear();
        updateClass.put("cmd", "updateClass");
        updateClass.put("iCP", classPoints);
        updateClass.put("sClassCat", item.classObj.getCategory());
        updateClass.put("sClassName", item.getName());
        updateClass.put("uid", user.getUserId());

        user.properties.put(Users.CLASS_POINTS, classPoints);
        user.properties.put(Users.CLASS_NAME, item.getName());
        user.properties.put(Users.CLASS_CATEGORY, item.classObj.getCategory());
        user.properties.put(Users.ELEMENT, item.getElement());

        this.world.sendToRoomButOne(updateClass, user, this.world.zone.getRoom(user.getRoom()));

        loadSkills(user, item, classPoints);
    }

    public void regen(User user) {
        State state = (State) user.properties.get(Users.USER_STATE);
        if (!state.isDead()) {
            state.setState(1);
            Regeneration regen = (Regeneration) user.properties.get(Users.REGENERATION);
            regen.setRunning(this.world.scheduleTask(regen, 1, TimeUnit.SECONDS, true));
        }
    }

    public void clearAuras(User user) {
        clearAuras(user, true);
    }

    public void clearTemporaryAuras(User user) {
        clearAuras(user, false);
    }

    private void clearAuras(User user, boolean clearPassives) {
        Set<RemoveAura> auras = (Set<RemoveAura>) user.properties.get(Users.AURAS);
        UserState state = (UserState) user.properties.get(Users.USER_STATE);
        for (RemoveAura ra : auras) {
            ra.cancel();
            if (state != null) state.removeAura(ra);
        }
        auras.clear();

        Stats stats = (Stats) user.properties.get(Users.STATS);
        stats.effects.clear();
        if (clearPassives) stats.passiveEffects.clear();
        stats.update();

        JSONObject ca = new JSONObject();
        ca.put("cmd", "clearAuras");
        this.world.send(ca, user);
        this.sendStats(user);
    }

    private void applyPassiveAuras(User user, int rank, Class classObj) {
        if (rank < 4) return;
        JSONObject aurap = new JSONObject();
        JSONArray auras = new JSONArray();
        Stats stats = (Stats) user.properties.get(Users.STATS);

        for (int skillId : classObj.skills) {
            Skill skill = this.world.skills.get(skillId);
            if (skill == null || !skill.getType().equals("passive")) continue;
            for (Map.Entry<Object, Object> entry : world.skillsAura.entries()) {
                if ((Integer) entry.getKey() != skillId) continue;
                Aura aura = this.world.auras.get((Integer) entry.getValue());
                if (aura == null || aura.effects == null || aura.effects.isEmpty()) continue;
                JSONObject auraObj = new JSONObject();
                JSONArray effects = new JSONArray();
                for (int effectId : aura.effects) {
                    AuraEffects ae = this.world.effects.get(effectId);
                    if (ae == null) continue;
                    JSONObject effect = new JSONObject();
                    effect.put("typ", ae.getType());
                    effect.put("sta", ae.getStat());
                    effect.put("id", ae.getId());
                    effect.put("val", ae.getValue());
                    effects.add(effect);
                    stats.passiveEffects.add(ae);
                }
                auraObj.put("nam", aura.getName());
                auraObj.put("e", effects);
                auras.add(auraObj);
            }
        }
        stats.update();
        this.sendStats(user);
        aurap.put("auras", auras);
        aurap.put("cmd", "aura+p");
        aurap.put("tInf", "p:" + user.getUserId());
        this.world.send(aurap, user);
    }

    public JSONObject getGuildObject(int guildId) {
        JSONObject guild = new JSONObject();

        QueryResult result = this.world.db.getJdbc().query("SELECT * FROM guilds WHERE id = ?", guildId);
        if (result.next()) {
            JSONArray members = new JSONArray();

            guild.put("Name", result.getString("Name"));
            guild.put("MOTD", result.getString("MessageOfTheDay").length() > 0 ? result.getString("MessageOfTheDay") : "undefined");
            guild.put("MaxMembers", result.getInt("MaxMembers"));
            guild.put("Wins", result.getInt("Wins"));
            guild.put("Loses", result.getInt("Loses"));
            guild.put("Level", result.getInt("Level"));
            guild.put("Color", result.getString("Color"));
            guild.put("Exp", result.getInt("Exp"));
            guild.put("ExpToLevel", world.getExpToLevel(result.getInt("Level")));
            result.close();

            QueryResult memberResult = this.world.db.getJdbc().query("SELECT users.id, users.Name, users.Level, users.CurrentServer, users_guilds.Rank FROM users_guilds JOIN users WHERE users_guilds.UserID = users.id AND users_guilds.GuildID = ?", guildId);

            while(memberResult.next()) {
                JSONObject member = new JSONObject();

                member.put("ID", memberResult.getInt("id"));
                member.put("userName", memberResult.getString("Name"));
                member.put("Level", memberResult.getString("Level"));
                member.put("Rank", memberResult.getInt("Rank"));
                member.put("Server", memberResult.getString("CurrentServer"));

                members.add(member);
            }

            memberResult.close();
            guild.put("ul", members);
        }

        result.close();
        return guild;
    }

    public void loadSkills(User user, Item item, int classPoints) {
        int rank = getRankFromPoints(classPoints);
        Item weaponItem = (Item) user.properties.get(Users.ITEM_WEAPON);

        Map skills = (Map) user.properties.get(Users.SKILLS);

        skills.clear();

        JSONArray active = new JSONArray();
        JSONArray passive = new JSONArray();
        JSONObject sAct = new JSONObject();
        sAct.put("cmd", "sAct");

        for (int skillId : item.classObj.skills) {
            Skill skill = this.world.skills.get(skillId);

            if (skill.getType().equals("passive")) {
                JSONObject passObj = new JSONObject();

                passObj.put("desc", skill.getDescription());
                passObj.put("fx", skill.getEffects());
                passObj.put("icon", skill.getIcon());
                passObj.put("id", skillId);
                passObj.put("nam", skill.getName());
                passObj.put("range", skill.getRange());
                passObj.put("ref", skill.getReference());
                passObj.put("tgt", skill.getTarget());
                passObj.put("typ", skill.getType());

                JSONArray arrAuras = new JSONArray();
                arrAuras.add(new JSONObject());

                passObj.put("auras", arrAuras);

                if (rank < 4)
                    passObj.put("isOK", false);
                else
                    passObj.put("isOK", true);
                passive.add(passObj);
                skills.put(skill.getReference(), skillId);
            } else {
                JSONObject actObj = new JSONObject();

                actObj.put("anim", skill.getAnimation());
                actObj.put("cd", String.valueOf(skill.getCooldown()));
                actObj.put("damage", skill.getDamage());
                actObj.put("desc", skill.getDescription());
                if (!skill.getDsrc().isEmpty())
                    actObj.put("dsrc", skill.getDsrc());
                actObj.put("fx", skill.getEffects());
                actObj.put("icon", skill.getIcon());
                actObj.put("id", skillId);
                actObj.put("isOK", true);
                actObj.put("mp", String.valueOf(skill.getMana()));
                actObj.put("nam", skill.getName());
                actObj.put("range", String.valueOf(skill.getRange()));
                actObj.put("ref", skill.getReference());
                if (!skill.getStrl().isEmpty())
                    actObj.put("strl", skill.getStrl());
                actObj.put("tgt", skill.getTarget());
                actObj.put("typ", skill.getType());

                if (rank < 2 && skill.getReference().equals("a2"))
                    actObj.put("isOK", false);
                if (rank < 3 && skill.getReference().equals("a3"))
                    actObj.put("isOK", false);
                if (rank < 5 && skill.getReference().equals("a4"))
                    actObj.put("isOK", false);

                if (skill.getHitTargets() > 0) {
                    actObj.put("tgtMax", String.valueOf(skill.getHitTargets()));
                    actObj.put("tgtMin", "1");
                }

                if (skill.getReference().equals("aa")) {
                    actObj.put("auto", true);
                    actObj.put("typ", "aa");

                    active.element(0, actObj);
                } else if (skill.getReference().equals("a1"))
                    active.element(1, actObj);
                else if (skill.getReference().equals("a2")) {
                    if (rank < 2)
                        actObj.put("isOK", false);
                    active.element(2, actObj);
                } else if (skill.getReference().equals("a3")) {
                    if (rank < 3)
                        actObj.put("isOK", false);
                    active.element(3, actObj);
                } else if (skill.getReference().equals("a4")) {
                    if (rank < 5)
                        actObj.put("isOK", false);
                    active.element(4, actObj);
                }

                skills.put(skill.getReference(), skillId);
            }
        }

        /*JSONObject potionObj = new JSONObject();
        potionObj.put("anim", "Cheer");
        potionObj.put("cd", 60000);
        potionObj.put("damage", 0);
        potionObj.put("desc", "Equip a potion or scroll from your inventory to use it here.");
        potionObj.put("dsrc", "");
        potionObj.put("fx", "");
        potionObj.put("icon", "icu1");
        potionObj.put("id", 0);
        potionObj.put("isOK", true);
        potionObj.put("mp", 0);
        potionObj.put("nam", "Potion");
        potionObj.put("range", 808);
        potionObj.put("ref", "i1");
        potionObj.put("strl", "");
        potionObj.put("tgt", "f");
        potionObj.put("typ", "i");
        active.element(5, potionObj);
        skills.put("i1", potionObj);*/

        if (weaponItem != null && this.world.specialskills.containsKey(weaponItem.getId())) {
            int actions2 = this.world.specialskills.get(weaponItem.getId());
            Skill weapon = this.world.skills.get(actions2);
            JSONObject weaponSkill = new JSONObject();
            weaponSkill.put("anim", weapon.getAnimation());
            weaponSkill.put("cd", weapon.getCooldown());
            weaponSkill.put("damage", weapon.getDamage());
            weaponSkill.put("desc", weapon.getDescription());
            if (!weapon.getDsrc().isEmpty())
                weaponSkill.put("dsrc", weapon.getDsrc());
            weaponSkill.put("fx", weapon.getEffects());
            weaponSkill.put("icon", weapon.getIcon());
            weaponSkill.put("id", actions2);
            weaponSkill.put("isOK", true);
            weaponSkill.put("mp", weapon.getMana());
            weaponSkill.put("nam", weapon.getName());
            weaponSkill.put("range", weapon.getRange());
            weaponSkill.put("ref", weapon.getReference());
            if (!weapon.getStrl().isEmpty())
                weaponSkill.put("strl", weapon.getStrl());
            weaponSkill.put("tgt", weapon.getTarget());
            weaponSkill.put("typ", weapon.getType());
            if (weapon.getHitTargets() > 0)
                weaponSkill.put("tgtMax", weapon.getHitTargets());
            weaponSkill.put("tgtMin", "1");
            active.element(5, weaponSkill);
            skills.put(weapon.getReference(), actions2);

            world.send(new String[]{"server", "Special skill activated: " + world.skills.get(weapon.getId()).getName()}, user);
        } else {
            JSONObject potionObj2 = new JSONObject();
            potionObj2.put("anim", "Cheer");
            potionObj2.put("cd", 60000);
            potionObj2.put("damage", 0);
            potionObj2.put("desc", "Equip a weapon with a special skill.");
            potionObj2.put("dsrc", "");
            potionObj2.put("fx", "");
            potionObj2.put("icon", "icu1");
            potionObj2.put("id", 0);
            potionObj2.put("isOK", true);
            potionObj2.put("mp", 0);
            potionObj2.put("nam", "Weapon Skill");
            potionObj2.put("range", 808);
            potionObj2.put("ref", "i1");
            potionObj2.put("str", "");
            potionObj2.put("tgt", "f");
            potionObj2.put("typ", "i");
            active.element(5, potionObj2);
        }

        JSONObject Skills = new JSONObject();
        Skills.put("active", active);
        Skills.put("passive", passive);
        sAct.put("actions", Skills);
        this.clearAuras(user);
        this.applyPassiveAuras(user, rank, item.classObj);

        this.world.send(sAct, user);
    }

    public JSONObject getProperties(User user, Room room) {
        JSONObject userprop = new JSONObject();
        int ia1 = (Integer) user.properties.get(Users.SETTINGS);

        State state = (State) user.properties.get(Users.USER_STATE);

        userprop.put("afk", user.properties.get(Users.AFK));
        userprop.put("entID", user.getUserId());
        userprop.put("entType", "p");
        userprop.put("intHP", state.getHealth());
        userprop.put("intHPMax", state.getMaxHealth());
        userprop.put("intLevel", user.properties.get(Users.LEVEL));
        userprop.put("intMP", state.getMana());
        userprop.put("intMPMax", state.getMaxMana());
        userprop.put("intState", state.getState());
        userprop.put("showCloak", Settings.getPreferences(Settings.CLOAK, ia1));
        userprop.put("showHelm", Settings.getPreferences(Settings.HELM, ia1));
        userprop.put("strFrame", user.properties.get(Users.FRAME));
        userprop.put("strPad", user.properties.get(Users.PAD));
        userprop.put("strUsername", user.properties.get(Users.USERNAME));
        userprop.put("tx", user.properties.get(Users.TX));
        userprop.put("ty", user.properties.get(Users.TY));
        userprop.put("uoName", user.getName());

        if (!room.getName().contains("house") && world.areas.get(room.getName().split("-")[0]).isPvP())
            userprop.put("pvpTeam", user.properties.get(Users.PVP_TEAM));

        return userprop;
    }

    public void updateStats(User user, Enhancement enhancement, String equipment) {
        Map<String, Double> itemStats = this.world.getItemStats(enhancement, equipment);
        Stats stats = (Stats) user.properties.get(Users.STATS);

        if (equipment.equals(Item.EQUIPMENT_CLASS))
            for (Map.Entry<String, Double> entry : itemStats.entrySet())
                stats.armor.put(entry.getKey(), entry.getValue());
        else if (equipment.equals(Item.EQUIPMENT_WEAPON))
            for (Map.Entry<String, Double> entry : itemStats.entrySet())
                stats.weapon.put(entry.getKey(), entry.getValue());
        else if (equipment.equals(Item.EQUIPMENT_CAPE))
            for (Map.Entry<String, Double> entry : itemStats.entrySet())
                stats.cape.put(entry.getKey(), entry.getValue());
        else if (equipment.equals(Item.EQUIPMENT_HELM))
            for (Map.Entry<String, Double> entry : itemStats.entrySet())
                stats.helm.put(entry.getKey(), entry.getValue());
        else
            throw new IllegalArgumentException("equipment " + equipment + " cannot have stat values!");
    }

    public void sendStats(User user) {
        sendStats(user, false);
    }

    public void sendStats(User user, boolean levelUp) {
        JSONObject stu = new JSONObject();
        JSONObject tempStat = new JSONObject();

        int userLevel = (Integer) user.properties.get(Users.LEVEL);
        Stats stats = (Stats) user.properties.get(Users.STATS);
        stats.update();

        int END = (int) (stats.get$END() + stats.get_END());
        int WIS = (int) (stats.get$WIS() + stats.get_WIS());

        int intHPperEND = this.world.coreValues.get("intHPperEND").intValue();
        int intMPperWIS = this.world.coreValues.get("intMPperWIS").intValue();

        int addedHP = (END * intHPperEND);

        //Calculate new HP and MP
        int userHp = this.world.getHealthByLevel(userLevel);

        userHp += addedHP;

        int userMp = this.world.getManaByLevel(userLevel) + (WIS * intMPperWIS);

        State state = (State) user.properties.get(Users.USER_STATE);

        state.setMaxHealth(userHp);
        state.setMaxMana(userMp);

        if (state.getState() == Users.STATE_NORMAL || levelUp)
            state.setHealth(userHp);

        if (state.getState() == Users.STATE_NORMAL || levelUp)
            state.setMana(userMp);

        if (state.isNeutral())
            this.world.users.sendUotls(user, true, true, true,  true,true, levelUp, false);

        JsonConfig config = new JsonConfig();

        config.setExcludes(new String[]{
                "maxDmg", "minDmg"
        });

        JSONObject stat = JSONObject.fromObject(stats, config);
        JSONObject ba = new JSONObject();
        JSONObject he = new JSONObject();
        JSONObject Weapon = new JSONObject();
        JSONObject innate = new JSONObject();
        JSONObject ar = new JSONObject();

        innate.put("INT", stats.innate.get("INT"));
        innate.put("STR", stats.innate.get("STR"));
        innate.put("DEX", stats.innate.get("DEX"));
        innate.put("END", stats.innate.get("END"));
        innate.put("LCK", stats.innate.get("LCK"));
        innate.put("WIS", stats.innate.get("WIS"));

        for (Map.Entry<String, Double> entry : stats.armor.entrySet())
            if (entry.getValue() > 0)
                ar.put(entry.getKey(), entry.getValue().intValue());

        for (Map.Entry<String, Double> entry : stats.helm.entrySet())
            if (entry.getValue() > 0)
                he.put(entry.getKey(), entry.getValue().intValue());

        for (Map.Entry<String, Double> entry : stats.weapon.entrySet())
            if (entry.getValue() > 0)
                Weapon.put(entry.getKey(), entry.getValue().intValue());

        for (Map.Entry<String, Double> entry : stats.cape.entrySet())
            if (entry.getValue() > 0)
                ba.put(entry.getKey(), entry.getValue().intValue());

        if (!ba.isEmpty()) tempStat.put("ba", ba);
        if (!ar.isEmpty()) tempStat.put("ar", ar);
        if (!Weapon.isEmpty()) tempStat.put("Weapon", Weapon);
        if (!he.isEmpty()) tempStat.put("he", he);

        tempStat.put("innate", innate);

        JSONObject statAllocation = new JSONObject();
        statAllocation.put("STR", user.properties.get(Users.STAT_STRENGTH));
        statAllocation.put("INT", user.properties.get(Users.STAT_INTELLECT));
        statAllocation.put("DEX", user.properties.get(Users.STAT_DEXTERITY));
        statAllocation.put("END", user.properties.get(Users.STAT_ENDURANCE));
        statAllocation.put("WIS", user.properties.get(Users.STAT_WISDOM));
        statAllocation.put("LCK", user.properties.get(Users.STAT_LUCK));

        stu.put("tempSta", tempStat);
        stu.put("cmd", "stu");
        stu.put("sta", stat);
        stu.put("wDPS", stats.wDPS);
        stu.put("statPoints", user.properties.get(Users.STAT_POINTS));
        stu.put("statAllocation", statAllocation);

        this.world.send(stu, user);
    }

    public JSONArray getFriends(User user) {
        JSONArray friends = new JSONArray();
        QueryResult result = this.world.db.getJdbc().query("SELECT id, Level, Name, CurrentServer FROM users LEFT JOIN users_friends ON FriendID = id WHERE UserID = ?", user.properties.get(Users.DATABASE_ID));
        while (result.next()) {
            JSONObject temp = new JSONObject();
            temp.put("iLvl", result.getInt("Level"));
            temp.put("ID", result.getInt("id"));
            temp.put("sName", result.getString("Name"));
            temp.put("sServer", result.getString("CurrentServer"));
            friends.add(temp);
        }
        result.close();
        return friends;
    }

    public void dropItem(User user, int itemId) {
        dropItem(user, itemId, 1);
    }

    public void dropItem(User user, int itemId, int quantity) {
        Item itemObj = this.world.items.get(itemId);
        Map<Integer, Integer> tempInventory = (Map<Integer, Integer>) user.properties.get(Users.TEMPORARY_INVENTORY);

        if (!itemObj.getReqQuests().isEmpty()) {
            String[] arrQuests;
            boolean getDrop = false;

            if (itemObj.getReqQuests().contains(","))
                arrQuests = itemObj.getReqQuests().split(",");
            else
                arrQuests = new String[]{itemObj.getReqQuests()};

            Set<Integer> acceptedQuests = (Set<Integer>) user.properties.get(Users.QUESTS);

            for (String questId : arrQuests)
                if (acceptedQuests.contains(Integer.parseInt(questId))) {
                    getDrop = true;
                    break;
                }

            if (!getDrop)
                return;
        }

        if (itemObj.isTemporary()) {
            if (tempInventory.containsKey(itemId)) {
                if (tempInventory.get(itemId) < itemObj.getStack())
                    addTemporaryItem(user, itemId, quantity);
                else
                    return;
            } else
                addTemporaryItem(user, itemId, quantity);
        } else {
            QueryResult itemResult = this.world.db.getJdbc().query("SELECT Quantity FROM users_items WHERE ItemID = ? AND UserID = ? AND Bank = 0", itemId, user.properties.get(Users.DATABASE_ID));
            if (itemResult.next()) {
                int quantityInInventory = itemResult.getInt("Quantity");
                itemResult.close();
                if (quantityInInventory >= itemObj.getStack())
                    return;
            }
            itemResult.close();

            Map userDrops = (Map) user.properties.get(Users.DROPS);
            int totalDropQty = quantity;
            if (userDrops.containsKey(itemId)) {
                if (itemObj.getStack() == 1)
                    return;
                totalDropQty += (Integer) userDrops.get(itemId);
            }

            userDrops.put(itemId, totalDropQty);
        }

        JSONObject item = itemObj.getType().equals("Enhancement") ? Item.getItemJSON(itemObj, world.enhancements.get(itemObj.getEnhId())) : Item.getItemJSON(itemObj);
        item.put("iQty", quantity);
        item.put("iReqCP", itemObj.getReqClassPoints());
        item.put("iReqRep", itemObj.getReqReputation());
        item.put("FactionID", itemObj.getFactionId());
        item.put("sFaction", world.factions.get(itemObj.getFactionId()));
        item.put("showDrop", itemObj.isTemporary() ? 0 : 1);

        JSONObject arrItems = new JSONObject();
        arrItems.put(String.valueOf(itemId), item);

        JSONObject di = new JSONObject();
        di.put("items", arrItems);
        di.put("cmd", itemObj.isTemporary() ? "addItems" : "dropItem");

        this.world.send(di, user);
    }

    public void setQuestValue(User user, int index, int value) {
        if (index > 99) {
            user.properties.put(Users.QUESTS_2, Quests.updateValue((String) user.properties.get(Users.QUESTS_2), (index - 100), value));
            this.world.db.getJdbc().run("UPDATE users SET Quests2 = ? WHERE id =  ?", user.properties.get(Users.QUESTS_2), user.properties.get(Users.DATABASE_ID));
        } else {
            user.properties.put(Users.QUESTS_1, Quests.updateValue((String) user.properties.get(Users.QUESTS_1), index, value));
            this.world.db.getJdbc().run("UPDATE users SET Quests = ? WHERE id = ?", user.properties.get(Users.QUESTS_1), user.properties.get(Users.DATABASE_ID));
        }

        JSONObject updateQuest = new JSONObject();
        updateQuest.put("cmd", "updateQuest");
        updateQuest.put("iIndex", index);
        updateQuest.put("iValue", value);
        this.world.send(updateQuest, user);
    }

    public int getQuestValue(User user, int index) {
        if (index > 99)
            return Quests.lookAtValue((String) user.properties.get(Users.QUESTS_2), (index - 100));
        return Quests.lookAtValue((String) user.properties.get(Users.QUESTS_1), index);
    }

    public void setAchievement(String field, int index, int value, User user) {
        switch (field) {
            case "ia0":
                user.properties.put(Users.ACHIEVEMENT, Achievement.update((Integer) user.properties.get(Users.ACHIEVEMENT), index, value));
                this.world.db.getJdbc().run("UPDATE users SET Achievement = ? WHERE id = ?", user.properties.get(Users.ACHIEVEMENT), user.properties.get(Users.DATABASE_ID));
                break;
            case "id0":
                user.properties.put(Users.QUEST_DAILY_0, Achievement.update((Integer) user.properties.get(Users.QUEST_DAILY_0), index, value));
                this.world.db.getJdbc().run("UPDATE users SET DailyQuests0 = ? WHERE id = ?", user.properties.get(Users.QUEST_DAILY_0), user.properties.get(Users.DATABASE_ID));
                break;
            case "id1":
                user.properties.put(Users.QUEST_DAILY_1, Achievement.update((Integer) user.properties.get(Users.QUEST_DAILY_1), index, value));
                this.world.db.getJdbc().run("UPDATE users SET DailyQuests1 = ? WHERE id = ?", user.properties.get(Users.QUEST_DAILY_1), user.properties.get(Users.DATABASE_ID));
                break;
            case "id2":
                user.properties.put(Users.QUEST_DAILY_2, Achievement.update((Integer) user.properties.get(Users.QUEST_DAILY_2), index, value));
                this.world.db.getJdbc().run("UPDATE users SET DailyQuests2 = ? WHERE id = ?", user.properties.get(Users.QUEST_DAILY_2), user.properties.get(Users.DATABASE_ID));
                break;
            case "im0":
                user.properties.put(Users.QUEST_MONTHLY_0, Achievement.update((Integer) user.properties.get(Users.QUEST_MONTHLY_0), index, value));
                this.world.db.getJdbc().run("UPDATE users SET MonthlyQuests0 = ? WHERE id = ?", user.properties.get(Users.QUEST_MONTHLY_0), user.properties.get(Users.DATABASE_ID));
                break;
        }

        JSONObject sa = new JSONObject();
        sa.put("cmd", "setAchievement");
        sa.put("field", field);
        sa.put("index", index);
        sa.put("value", value);

        this.world.send(sa, user);
    }

    public int getAchievement(String field, int index, User user) {
        if (field.equals("ia0"))
            return Achievement.get((Integer) user.properties.get(Users.ACHIEVEMENT), index);
        else if (field.equals("id0"))
            return Achievement.get((Integer) user.properties.get(Users.QUEST_DAILY_0), index);
        else if (field.equals("id1"))
            return Achievement.get((Integer) user.properties.get(Users.QUEST_DAILY_1), index);
        else if (field.equals("id2"))
            return Achievement.get((Integer) user.properties.get(Users.QUEST_DAILY_2), index);
        else if (field.equals("im0"))
            return Achievement.get((Integer) user.properties.get(Users.QUEST_MONTHLY_0), index);
        else
            return -1;
    }

    public String getGuildRank(int rank) {
        String rankName = "";
        switch(rank) {
            case 0:
                rankName = "duffer";
                break;
            case 1:
                rankName = "member";
                break;
            case 2:
                rankName = "officer";
                break;
            case 3:
                rankName = "leader";
        }

        return rankName;
    }

    public boolean turnInItem(User user, int itemId, int quantity) {
        Map<Integer, Integer> items = new HashMap<Integer, Integer>();
        items.put(itemId, quantity);
        return this.turnInItems(user, items);
    }

    public boolean turnInItems(User user, Map<Integer, Integer> items) {
        return turnInItems(user, items, 1);
    }

    public boolean turnInItems(User user, Map<Integer, Integer> items, int quantity) {
        boolean valid = true;
        if (items.isEmpty() || quantity < 1) return valid;

        StringBuilder sItems = new StringBuilder();
        world.db.getJdbc().beginTransaction();
        try {
            for (Map.Entry<Integer, Integer> entry : items.entrySet()) {
                if (entry.getValue() < 1) continue;

                int itemId = entry.getKey();
                int quantityRequirement = entry.getValue() * quantity;

                Item item = this.world.items.get(itemId);
                if (item.isTemporary()) {
                    Map<Integer, Integer> temporaryInven = (Map<Integer, Integer>) user.properties.get(Users.TEMPORARY_INVENTORY);

                    if (temporaryInven.containsKey(itemId))
                        if (temporaryInven.get(itemId) >= quantityRequirement) {
                            removeTemporaryItem(user, itemId, quantityRequirement);
                        } else {
                            valid = false;
                            this.log(user, "Suspicous TurnIn [Users]", "Quantity requirement for turning in item is lacking.");
                            world.db.getJdbc().rollbackTransaction();
                            break;
                        }
                    else {
                        valid = false;
                        this.log(user, "Suspicous TurnIn [Users]", "Turning in a temporary item not found in temp. inventory.");
                        world.db.getJdbc().rollbackTransaction();
                        break;
                    }
                } else {
                    QueryResult itemResult = world.db.getJdbc().query("SELECT Quantity FROM users_items WHERE ItemID = ? AND UserID = ? AND Bank = 0 FOR UPDATE", itemId, user.properties.get(Users.DATABASE_ID));
                    if (itemResult.next()) {
                        int userCharQuantity = itemResult.getInt("Quantity");
                        itemResult.close();

                        int quantityLeft = userCharQuantity - quantityRequirement;
                        if (quantityLeft > 0) {
                            world.db.getJdbc().run("UPDATE users_items SET Quantity = ? WHERE ItemID = ? AND UserID = ?", quantityLeft, itemId, user.properties.get(Users.DATABASE_ID));
                        } else {
                            if (quantityLeft < 0) {
                                valid = false;
                                world.db.getJdbc().rollbackTransaction();
                                log(user, "Suspicous TurnIn [Users]", "Quantity requirement for turning in item is lacking.");
                                break;
                            }
                            world.db.getJdbc().run("DELETE FROM users_items WHERE ItemID = ? AND UserID = ?", itemId, user.properties.get(Users.DATABASE_ID));
                        }

                    } else {
                        valid = false;
                        itemResult.close();
                        world.db.getJdbc().rollbackTransaction();
                        world.users.log(user, "Suspicous TurnIn", "Item to turn in not found in database.");
                        break;
                    }
                    itemResult.close();
                }

                sItems.append(itemId);
                sItems.append(":");
                sItems.append(quantityRequirement);
                sItems.append(",");
            }
        } catch (JdbcException je) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();
            SmartFoxServer.log.severe("Error in turn in transaction: " + je.getMessage());
        } finally {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().commitTransaction();
        }

        if (valid) {
            JSONObject ti = new JSONObject();
            ti.put("cmd", "turnIn");
            ti.put("sItems", sItems.toString().substring(0, sItems.toString().length() - 1));
            world.send(ti, user);
        }

        return valid;
    }

    public void addOfferItem(User user, int itemId, int quantity, int enhId) {
        Map<Integer, Integer> offers = (Map<Integer, Integer>) user.properties.get(Users.ITEM_OFFER);
        Map<Integer, Integer> enhances = (Map<Integer, Integer>) user.properties.get(Users.ITEM_OFFER_ENHANCEMENT);

        if (offers.containsKey(itemId)) {
            int deltaQuantity = offers.get(itemId) + quantity;
            offers.put(itemId, deltaQuantity);
        } else
            offers.put(itemId, quantity);
        enhances.put(itemId, enhId);
    }

    public void removeOfferItem(User user, int itemId, int quantity) {
        Map<Integer, Integer> tempInventory = (Map<Integer, Integer>) user.properties.get(Users.ITEM_OFFER);
        Map<Integer, Integer> enhances = (Map<Integer, Integer>) user.properties.get(Users.ITEM_OFFER_ENHANCEMENT);

        if (tempInventory.containsKey(itemId)) {
            int deltaQuantity = tempInventory.get(itemId) - quantity;
            if (deltaQuantity < 1) {
                tempInventory.remove(itemId);
                enhances.remove(itemId);
            } else
                tempInventory.put(itemId, deltaQuantity);
        }
    }

    public void addTemporaryItem(User user, int itemId, int quantity) {
        Map<Integer, Integer> tempInventory = (Map<Integer, Integer>) user.properties.get(Users.TEMPORARY_INVENTORY);
        if (tempInventory.containsKey(itemId)) {
            int deltaQuantity = (tempInventory.get(itemId) + quantity);
            tempInventory.put(itemId, deltaQuantity);
        } else
            tempInventory.put(itemId, quantity);
    }

    public void removeTemporaryItem(User user, int itemId, int quantity) {
        Map<Integer, Integer> tempInventory = (Map<Integer, Integer>) user.properties.get(Users.TEMPORARY_INVENTORY);
        if (tempInventory.containsKey(itemId)) {
            int deltaQuantity = tempInventory.get(itemId) - quantity;
            if (deltaQuantity < 1)
                tempInventory.remove(itemId);
            else
                tempInventory.put(itemId, deltaQuantity);
        }
    }

    public void lost(User user) {
        if (user == null) return;
        if (user.properties.isEmpty())
            return;

        Regeneration regen = (Regeneration) user.properties.get(Users.REGENERATION);
        if(!regen.isRegenerating())
            regen.cancel();

        this.world.warzoneQueue.removeUserFromQueues(user);

        //UPDATE PARTY
        int partyId = (Integer) user.properties.get(Users.PARTY_ID);
        if (partyId > 0) {
            PartyInfo pi = this.world.parties.getPartyInfo(partyId);
            if (pi != null) {
                if (pi.getOwner().equals(user.properties.get(Users.USERNAME)))
                    if (pi.getNextOwner() != null)
                        pi.setOwner(pi.getNextOwner());

                pi.removeMember(user);

                JSONObject pr = new JSONObject();
                pr.put("cmd", "pr");
                pr.put("owner", pi.getOwner());
                pr.put("typ", "l");
                pr.put("unm", user.properties.get(Users.USERNAME));

                this.world.send(pr, pi.getChannelListButOne(user));
                this.world.send(pr, user);

                if (pi.getMemberCount() <= 0) {
                    JSONObject pc = new JSONObject();
                    pc.put("cmd", "pc");
                    world.send(pc, pi.getOwnerObject());
                    this.world.parties.removeParty(partyId);
                    pi.getOwnerObject().properties.put(Users.PARTY_ID, -1);
                }
            }
        }

        world.db.getJdbc().run("UPDATE users SET LastArea = ?, CurrentServer = 'Offline' WHERE id = ?", user.properties.get(Users.LAST_AREA), user.properties.get(Users.DATABASE_ID));

        //UPDATE GUILD
        if ((Integer) user.properties.get(Users.GUILD_ID) > 0) {
            JSONObject guildData = (JSONObject) user.properties.get(Users.GUILD);
            JSONArray members = (JSONArray) guildData.get("ul");
            if (members != null && members.size() > 0) {
                for (Object o : members) {
                    JSONObject member = (JSONObject) o;
                    String Rank = world.users.getGuildRank((Integer) user.properties.get(Users.GUILD_RANK));
                    User client = world.zone.getUserByName(member.get("userName").toString().toLowerCase());
                    if (client != null) {
                        world.send(new String[]{"chatm", "guild~" + Rank + " " + user.getName() + " has logged out.", "", "1"}, client);
                    }
                }
            }
            world.sendGuildUpdate(world.users.getGuildObject((Integer) user.properties.get(Users.GUILD_ID)));
        }
        //UPDATE FRIEND
        JSONObject updateFriend = new JSONObject();
        JSONObject friendInfo = new JSONObject();

        updateFriend.put("cmd", "updateFriend");
        friendInfo.put("iLvl", user.properties.get(Users.LEVEL));
        friendInfo.put("ID", user.properties.get(Users.DATABASE_ID));
        friendInfo.put("sName", user.properties.get(Users.USERNAME));
        friendInfo.put("sServer", "Offline");
        updateFriend.put("friend", friendInfo);

        QueryResult result = this.world.db.getJdbc().query("SELECT Name FROM users LEFT JOIN users_friends ON FriendID = id WHERE UserID = ?", user.properties.get(Users.DATABASE_ID));
        while (result.next()) {
            User client = this.world.zone.getUserByName(result.getString("Name").toLowerCase());
            if (client != null) {
                this.world.send(updateFriend, client);
                this.world.send(new String[]{"server", user.getName() + " has logged out."}, client);
            }
        }
        result.close();
    }

    public JSONObject getUserData(int id, boolean self) {
        JSONObject userData = new JSONObject();

        User user = this.helper.getUserById(id);
        if (user != null) {
            int hairId = (Integer) user.properties.get(Users.HAIR_ID);
            Hair hair = this.world.hairs.get(hairId);
            userData.put("eqp", user.properties.get(Users.EQUIPMENT));
            userData.put("iCP", user.properties.get(Users.CLASS_POINTS));
            userData.put("iUpgDays", user.properties.get(Users.UPGRADE_DAYS));
            userData.put("intAccessLevel", user.properties.get(Users.ACCESS));
            userData.put("intColorAccessory", user.properties.get(Users.COLOR_ACCESSORY));
            userData.put("intColorBase", user.properties.get(Users.COLOR_BASE));
            userData.put("intColorEye", user.properties.get(Users.COLOR_EYE));
            userData.put("intColorHair", user.properties.get(Users.COLOR_HAIR));
            userData.put("intColorSkin", user.properties.get(Users.COLOR_SKIN));
            userData.put("intColorTrim", user.properties.get(Users.COLOR_TRIM));
            userData.put("intLevel", user.properties.get(Users.LEVEL));
            userData.put("intKillCount", user.properties.get(Users.PVP_KILLS));
            userData.put("intDeathCount", user.properties.get(Users.PVP_DEATHS));
            userData.put("strClassName", user.properties.get(Users.CLASS_NAME));
            userData.put("strGender", user.properties.get(Users.GENDER));
            userData.put("strHairFilename", hair.getFile());
            userData.put("strHairName", hair.getName());
            userData.put("strUsername", user.properties.get(Users.USERNAME));
            userData.put("iFounder", user.properties.get(Users.FOUNDER));
            StaffManager.Rank staffRank = this.world.staffManager.getRank(user);
            userData.put("iStaffRankID", staffRank.id);
            userData.put("sStaffRankName", staffRank.name);
            userData.put("sStaffPrefix", staffRank.prefix);
            userData.put("sStaffLabelColor", staffRank.labelColor);
            userData.put("sStaffChatColor", staffRank.chatColor);
            userData.put("bStaff", staffRank.isStaff ? 1 : 0);
            userData.put("iStaffPriority", staffRank.priority);

            if ((Integer) user.properties.get(Users.GUILD_ID) > 0) {
                JSONObject result = (JSONObject)user.properties.get(Users.GUILD);
                JSONObject guild = new JSONObject();
                guild.put("id", user.properties.get(Users.GUILD_ID));
                guild.put("Name", result.get("Name"));
                guild.put("Color", result.get("Color"));
                guild.put("MOTD", result.get("MOTD"));
                guild.put("Status", result.get("Status"));
                userData.put("guild", guild);
                userData.put("guildRank", user.properties.get(Users.GUILD_RANK));
            }

            if ((Integer) user.properties.get(Users.TITLE_ID) > 0) {
                JSONObject title = new JSONObject();
                Title titleObject = world.titles.get((Integer) user.properties.get(Users.TITLE_ID));
                title.put("id", user.properties.get(Users.TITLE_ID));
                title.put("Name", titleObject != null ? titleObject.getName() : "");
                title.put("Color", titleObject != null ? titleObject.getColor() : "");
                userData.put("title", title);
            }

            if (self) {
                JSONObject staffPermissions = new JSONObject();
                for (String permission : this.world.staffManager.getPermissions(user)) {
                    staffPermissions.put(permission, 1);
                }
                userData.put("staffPermissions", staffPermissions);

                State state = (State) user.properties.get(Users.USER_STATE);
                QueryResult result = world.db.getJdbc().query("SELECT HouseInfo, ActivationFlag, Gold, Coins, Exp, Country, Email, DateCreated, UpgradeExpire, Age, Upgraded FROM users WHERE id = ?", user.properties.get(Users.DATABASE_ID));
                if (result.next()) {
                    userData.put("CharID", user.properties.get(Users.DATABASE_ID));
                    userData.put("HairID", hairId);
                    userData.put("UserID", user.getUserId());
                    userData.put("bPermaMute", user.properties.get(Users.PERMAMUTE_FLAG));
                    userData.put("bitSuccess", "1");
                    userData.put("dCreated", new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss").format(result.getDate("DateCreated")));
                    userData.put("dUpgExp", new SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss").format(result.getDate("UpgradeExpire")));
                    userData.put("iAge", result.getString("Age"));

                    userData.put("iAuctionSlots", user.properties.get(Users.SLOTS_AUCTION));
                    userData.put("iBagSlots", user.properties.get(Users.SLOTS_BAG));
                    userData.put("iBankSlots", user.properties.get(Users.SLOTS_BANK));
                    userData.put("iHouseSlots", user.properties.get(Users.SLOTS_HOUSE));
                    userData.put("iLoadoutSlots", user.properties.get(Users.SLOTS_LOADOUT));

                    userData.put("iBoostCP", 0);
                    userData.put("iBoostG", 0);
                    userData.put("iBoostC", 0);
                    userData.put("iBoostRep", 0);
                    userData.put("iBoostXP", 0);

                    userData.put("iDBCP", user.properties.get(Users.CLASS_POINTS));

                    userData.put("iDailyAdCap", 6);
                    userData.put("iDailyAds", 0);

                    userData.put("iDEX", 0);
                    userData.put("iEND", 0);
                    userData.put("iINT", 0);
                    userData.put("iLCK", 0);
                    userData.put("iSTR", 0);
                    userData.put("iWIS", 0);

                    userData.put("iUpg", result.getInt("Upgraded"));

                    userData.put("ia0", user.properties.get(Users.ACHIEVEMENT));
                    userData.put("ia1", user.properties.get(Users.SETTINGS));
                    userData.put("id0", user.properties.get(Users.QUEST_DAILY_0));
                    userData.put("id1", user.properties.get(Users.QUEST_DAILY_1));
                    userData.put("id2", user.properties.get(Users.QUEST_DAILY_2));
                    userData.put("im0", user.properties.get(Users.QUEST_MONTHLY_0));
                    userData.put("intActivationFlag", result.getInt("ActivationFlag"));
                    userData.put("intDBExp", result.getInt("Exp"));
                    userData.put("intDBGold", result.getInt("Gold"));
                    userData.put("intExp", result.getInt("Exp"));
                    userData.put("intExpToLevel", this.world.getExpToLevel((Integer) user.properties.get(Users.LEVEL)));

                    userData.put("intCoins", result.getInt("Coins"));
                    userData.put("intGold", result.getInt("Gold"));

                    userData.put("intHP", state.getHealth());
                    userData.put("intHPMax", state.getMaxHealth());
                    userData.put("intHits", 1267);
                    userData.put("intMP", state.getMana());
                    userData.put("intMPMax", state.getMaxMana());

                    userData.put("ip0", 0);
                    userData.put("ip1", 0);
                    userData.put("ip2", 0);
                    userData.put("iq0", 0);

                    userData.put("lastArea", user.properties.get(Users.LAST_AREA));
                    userData.put("sCountry", result.getString("Country"));
                    userData.put("sHouseInfo", result.getString("HouseInfo"));
                    userData.put("strEmail", result.getString("Email"));
                    userData.put("strMapName", zone.getRoom(user.getRoom()).getName().split("-")[0]);

                    userData.put("strQuests", user.properties.get(Users.QUESTS_1));
                    userData.put("strQuests2", user.properties.get(Users.QUESTS_2));
                }

                result.close();
            }
        }

        return userData;
    }

    public void respawn(User user) {
        State state = (State) user.properties.get(Users.USER_STATE);
        state.restore();

        clearAuras(user);
        sendUotls(user, true, false, true, false,  true,false, true);
    }

    public void kick(User user) {
        user.isBeingKicked = true;
        this.world.send(new String[]{"logoutWarning", "", "65"}, user);
        this.world.scheduleTask(new KickUser(user, this.world), 0, TimeUnit.SECONDS);
    }

    public double itemEffect(User user) {
        double result = 0;

        for (Object o : ((JSONObject) user.properties.get(Users.EQUIPMENT)).values()) {
            Item item = world.items.get(((JSONObject) o).getInt("ItemID"));
            if(item.getMeta() != null && item.getMeta().contains(":")) {
                for (String sMeta : item.getMeta().split(",")) {
                    String[] effectParam = sMeta.split(":");
                    String effectType = effectParam[0].toLowerCase();
                    double value = Double.parseDouble(effectParam[1]);

                    switch (effectType) {
                        case "dmgtaken":
                            double reduction = 1.0 - value;
                            result *= reduction > 0 ? reduction : 0;
                            break;
                    }
                }
            }
        }

        return result;
    }

    public static int getRankFromPoints(int cp) {
        arrRanks = new int[10];
        int i = 1;
        while (i < arrRanks.length) {
            int rankExp = (int) (Math.pow((i + 1), 3) * 100);
            if (i > 1)
                arrRanks[i] = (rankExp + arrRanks[(i - 1)]);
            else
                arrRanks[i] = (rankExp + 100);
            i++;
        }

        i = 1;
        while (i < arrRanks.length) {
            if (cp < arrRanks[i])
                return i;
            i++;
        }

        return 10;
    }

}
