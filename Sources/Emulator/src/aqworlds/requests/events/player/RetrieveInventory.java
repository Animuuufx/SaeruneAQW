package aqworlds.requests.events.player;

import aqworlds.config.ConfigData;
import aqworlds.db.model.Enhancement;
import aqworlds.db.model.EnhancementPattern;
import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;

import java.util.Date;
import java.util.Map;

import jdbchelper.QueryResult;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

public class RetrieveInventory implements IRequest {
	
    private JSONArray hitems = new JSONArray();
    private JSONArray items = new JSONArray();

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        retrieveInventory(user, world, room);
        sendEnhancementPatterns(user, world);
        loadInventoryBig(user, world, room);
        loadPrefs(user, world);
        world.users.sendStats(user);
    }

    private void loadInventoryBig(User user, World world, Room room) throws RequestExceptionMessage {
        JSONObject lib = new JSONObject();
		
        lib.put("bankCount", world.users.getBankCount(user));
        lib.put("cmd", "loadInventoryBig");
        lib.put("items", this.items);
        lib.put("hitems", this.hitems);
        lib.put("factions", getFactions(user, world));
		
        if ((Integer) user.properties.get(Users.GUILD_ID) > 0)
            lib.put("guild", user.properties.get(Users.GUILD));

        world.send(lib, user);

        JSONObject updateFriend = new JSONObject();
        JSONObject friendInfo = new JSONObject();
		
        updateFriend.put("cmd", "updateFriend");
        friendInfo.put("iLvl", user.properties.get(Users.LEVEL));
        friendInfo.put("ID", user.properties.get(Users.DATABASE_ID));
        friendInfo.put("sName", user.properties.get(Users.USERNAME));
        friendInfo.put("sServer", ConfigData.SERVER_NAME);
        updateFriend.put("friend", friendInfo);
		
        QueryResult result = world.db.getJdbc().query("SELECT Name FROM users LEFT JOIN users_friends ON FriendID = id WHERE UserID = ?", user.properties.get(Users.DATABASE_ID));
        while (result.next()) {
            User client = world.zone.getUserByName(result.getString("Name").toLowerCase());
            if (client != null) {
                world.send(updateFriend, client);
                world.send(new String[]{"server", user.getName() + " has logged in."}, client);
            }
        }
        result.close();
		
        world.db.getJdbc().run("UPDATE users SET CurrentServer = ? WHERE id = ?", ConfigData.SERVER_NAME, user.properties.get(Users.DATABASE_ID));

        if ((Integer) user.properties.get(Users.GUILD_ID) > 0) {
            JSONObject guildData = (JSONObject) user.properties.get(Users.GUILD);
            JSONArray members = (JSONArray) guildData.get("ul");
            if (members != null && members.size() > 0) {
                for (Object o : members) {
                    JSONObject member = (JSONObject) o;
                    String Rank = world.users.getGuildRank((Integer) user.properties.get(Users.GUILD_RANK));
                    User client = world.zone.getUserByName(member.get("userName").toString().toLowerCase());
                    if (client != null) {
                        if (client != user)
                            world.send(new String[]{"chatm", "guild~" + Rank + " " + user.getName() + " has logged in.", "", "1"}, client);
                    }
                }
            }
            world.sendGuildUpdate(world.users.getGuildObject((Integer) user.properties.get(Users.GUILD_ID)));
        }

        retrieveBoosts(user, world);
    }

    private JSONArray getFactions(User user, World world) {
        JSONArray factions = new JSONArray();
        QueryResult result = world.db.getJdbc().query("SELECT * FROM users_factions WHERE UserID = ?", user.properties.get(Users.DATABASE_ID));
        Map userfactions = (Map)user.properties.get(Users.FACTIONS);

        while (result.next()) {
            JSONObject faction = new JSONObject();
			
            faction.put("FactionID", result.getString("FactionID"));
            faction.put("CharFactionID", result.getString("id"));
            faction.put("sName", world.factions.get(result.getInt("FactionID")));
            faction.put("iRep", result.getInt("Reputation"));
			
            factions.add(faction);
            userfactions.put(result.getInt("FactionID"), result.getInt("Reputation"));
        }
        result.close();
        return factions;
    }

    private void sendEnhancementPatterns(User user, World world) {
        JSONObject enhp = new JSONObject();
        JSONObject o = new JSONObject();
		
        for (EnhancementPattern ep : world.patterns.values()) {
            JSONObject pattern = new JSONObject();
			Map<String, Integer> stats = ep.getStats();
            pattern.put("ID", String.valueOf(ep.getId()));
            pattern.put("sName", ep.getName());
            pattern.put("sDesc", ep.getDescription());
            pattern.put("iWIS", String.valueOf(stats.get("WIS")));
            pattern.put("iEND", String.valueOf(stats.get("END")));
            pattern.put("iLCK", String.valueOf(stats.get("LCK")));
            pattern.put("iSTR", String.valueOf(stats.get("STR")));
            pattern.put("iDEX", String.valueOf(stats.get("DEX")));
            pattern.put("iINT", String.valueOf(stats.get("INT")));
			
            o.put(String.valueOf(ep.getId()), pattern);
        }

        enhp.put("cmd", "enhp");
        enhp.put("o", o);
		
        world.send(enhp, user);
    }

    private void retrieveInventory(User user, World world, Room room) {
        JSONObject eqp = new JSONObject();
        this.items = new JSONArray();
        this.hitems = new JSONArray();
		
        QueryResult result = world.db.getJdbc().query("SELECT * FROM users_items WHERE Bank = 0 AND UserID = ?", user.properties.get(Users.DATABASE_ID));
        while (result.next()) {
            int charItemId = result.getInt("id");
            int quantity = result.getInt("Quantity");
            int itemId = result.getInt("ItemID");
            int enhId = result.getInt("EnhID");
            int wear = result.getInt("Wear");
            boolean equipped = result.getBoolean("Equipped");
			
            Item itemObj = world.items.get(itemId);
            Enhancement enhancement = world.enhancements.get(enhId);
			
            JSONObject item = Item.getItemJSON(itemObj, enhancement);
            item.put("bBank", "0");
            item.put("CharItemID", charItemId);
            item.put("iQty", quantity);
            item.put("bWear", wear);
			
            if (world.items.get(itemId).isCoins()) {
                Date startDate = result.getDate("DatePurchased");
                Date endDate = new Date();
                long diff = endDate.getTime() - startDate.getTime();
                long diffHours = diff / (60 * 60 * 1000);
				
                item.put("iHrs", diffHours);
                item.put("dPurchase", result.getString("DatePurchased").replaceAll(" ", "T"));
            }

            if (equipped) {
                item.put("bEquip", result.getString("Equipped"));
                JSONObject eqpObj = new JSONObject();
				
                eqpObj.put("ItemID", itemId);
                eqpObj.put("sFile", itemObj.getFile());
                eqpObj.put("sLink", itemObj.getLink());
				eqpObj.put("iRty", itemObj.getRarity());
				
                JSONObject ei = new JSONObject();
                ei.put("uid", user.getUserId());
                ei.put("cmd", "equipItem");
                ei.put("ItemID", itemId);
                ei.put("strES", itemObj.getEquipment());
                ei.put("sFile", itemObj.getFile());
                ei.put("sLink", itemObj.getLink());
                ei.put("sMeta", itemObj.getMeta());
				
                if (itemObj.getEquipment().equals(Item.EQUIPMENT_WEAPON)) {
                    eqpObj.put("sType", itemObj.getType());
                    ei.put("sType", itemObj.getType());
					
                    user.properties.put(Users.ITEM_WEAPON, itemObj);
                    if (enhancement != null)
                        user.properties.put(Users.ITEM_WEAPON_ENHANCEMENT, enhancement);
                }

                if (!eqp.has(itemObj.getEquipment())) {
                    world.sendToRoom(ei, user, room);
                    if (itemObj.getEquipment().equals(Item.EQUIPMENT_CLASS) || itemObj.getEquipment().equals(Item.EQUIPMENT_CAPE) || itemObj.getEquipment().equals(Item.EQUIPMENT_HELM) || itemObj.getEquipment().equals(Item.EQUIPMENT_WEAPON)) {
                        if (itemObj.getEquipment().equals("ar")) {
                            world.users.updateClass(user, itemObj, quantity);
                        }
						
					    world.users.updateStats(user, enhancement, itemObj.getEquipment());
                    }

                    eqp.put(itemObj.getEquipment(), eqpObj);
                }
            }

            if (!itemObj.getEquipment().equals("ho") && !itemObj.getEquipment().equals("hi"))
                this.items.add(item);
            else
                 this.hitems.add(item);
        }
        result.close();
		
        user.properties.put(Users.EQUIPMENT, eqp);
		
        JSONObject eqpClass = eqp.getJSONObject("ar");
        Item weaponItem = (Item)user.properties.get(Users.ITEM_WEAPON);
        if (weaponItem != null && world.specialskills.containsKey(weaponItem.getId()))
		    world.users.loadSkills(user, world.items.get(eqpClass.getInt("ItemID")), (Integer) user.properties.get(Users.CLASS_POINTS));
    }

    private void retrieveBoosts(User user, World world) {
        QueryResult boosts = world.db.getJdbc().query("SELECT ExpBoostExpire, CpBoostExpire, GoldBoostExpire, CoinsBoostExpire, RepBoostExpire FROM users WHERE id = ?", user.properties.get(Users.DATABASE_ID));
        if (boosts.next()) {
            JSONObject boost = new JSONObject();
            boost.put("bShowShop", "undefined");
            boost.put("op", "+");
			
            int xpSecsLeft = world.db.getJdbc().queryForInt("SELECT TIMESTAMPDIFF(SECOND, NOW(), ?)", boosts.getString("ExpBoostExpire"));
            if (xpSecsLeft > 0) {
                boost.put("cmd", "xpboost");
                boost.put("iSecsLeft", xpSecsLeft);
                world.send(boost, user);
				
                user.properties.put(Users.BOOST_XP, true);
            }

            int cpSecsLeft = world.db.getJdbc().queryForInt("SELECT TIMESTAMPDIFF(SECOND,NOW(),?)", boosts.getString("CpBoostExpire"));
            if (cpSecsLeft > 0) {
                boost.put("cmd", "cpboost");
                boost.put("iSecsLeft", cpSecsLeft);
                world.send(boost, user);
				
                user.properties.put(Users.BOOST_CP, true);
            }

            int repSecsLeft = world.db.getJdbc().queryForInt("SELECT TIMESTAMPDIFF(SECOND,NOW(),?)", boosts.getString("RepBoostExpire"));
            if (repSecsLeft > 0) {
                boost.put("cmd", "repboost");
                boost.put("iSecsLeft", repSecsLeft);
                world.send(boost, user);
				
                user.properties.put(Users.BOOST_REP, true);
            }

            int goldSecsLeft = world.db.getJdbc().queryForInt("SELECT TIMESTAMPDIFF(SECOND,NOW(),?)", boosts.getString("GoldBoostExpire"));
            if (goldSecsLeft > 0) {
                boost.put("cmd", "gboost");
                boost.put("iSecsLeft", goldSecsLeft);
                world.send(boost, user);
				
                user.properties.put(Users.BOOST_GOLD, true);
            }

            int coinsSecsLeft = world.db.getJdbc().queryForInt("SELECT TIMESTAMPDIFF(SECOND,NOW(),?)", boosts.getString("CoinsBoostExpire"));
            if (coinsSecsLeft > 0) {
                boost.put("cmd", "coinsboost");
                boost.put("iSecsLeft", coinsSecsLeft);
                world.send(boost, user);
				
                user.properties.put(Users.BOOST_COINS, true);
            }
        }
        boosts.close();
    }

    private void loadPrefs(User user, World world) {
        JSONObject o = new JSONObject();
        JSONObject resultObj = new JSONObject();
        JSONObject loadOutObj = new JSONObject();
        JSONObject wearEquipment = (JSONObject) user.properties.get(Users.WEAR_EQUIPMENT);

        QueryResult costumes = world.db.getJdbc().query("SELECT ItemID FROM users_items WHERE UserID = ? AND Wear = 1 AND Bank = 0", user.properties.get(Users.DATABASE_ID));
        while (costumes.next()) {
            int itemId = costumes.getInt("ItemID");
            Item item = world.items.getOrDefault(itemId, null);

            if (item == null) continue;

            JSONObject itemObj = new JSONObject();

            itemObj.put("ItemID", itemId);
            itemObj.put("sFile", item.getFile());
            itemObj.put("sLink", item.getLink());
            itemObj.put("iRty", item.getRarity());
            itemObj.put("sType", item.getType());

            wearEquipment.put(item.getEquipment(), itemObj);
        }
        costumes.close();

        QueryResult loadOuts = world.db.getJdbc().query("SELECT * FROM users_outfits WHERE UserID = ?", user.properties.get(Users.DATABASE_ID));

        if(loadOuts.next()) {
            JSONObject loadOutData = new JSONObject();

            String name = loadOuts.getString("Name");
            String equipments = loadOuts.getString("Equipments");
            String colorAccessory = loadOuts.getString("ColorAccessory");
            String colorBase = loadOuts.getString("ColorAccessory");
            String colorTrim = loadOuts.getString("ColorTrim");
            String colorHair = loadOuts.getString("ColorHair");
            String colorSkin = loadOuts.getString("ColorSkin");
            String colorEye = loadOuts.getString("ColorEye");

            String[] equipmentArr = equipments.split(",");

            for (String equipment : equipmentArr) {
                int itemId = Integer.parseInt(equipment);
                Item item = world.items.getOrDefault(itemId, null);

                if (item == null) continue;

                loadOutData.put(item.getEquipment(), item.getId());
            }

            JSONObject colorObj = new JSONObject();
            colorObj.put("accessory", colorAccessory);
            colorObj.put("base", colorBase);
            colorObj.put("trim", colorTrim);
            colorObj.put("hair", colorHair);
            colorObj.put("skin", colorSkin);
            colorObj.put("eye", colorEye);

            loadOutData.put("colors", colorObj);

            loadOutObj.put(name, loadOutData);
        }

        loadOuts.close();

        resultObj.put("costumes", wearEquipment);
        resultObj.put("loadouts", loadOutObj);
        resultObj.put("prefs", new JSONObject());

        o.put("cmd", "loadPrefs");
        o.put("success", true);
        o.put("result", resultObj);

        world.send(o, user);
    }

}
