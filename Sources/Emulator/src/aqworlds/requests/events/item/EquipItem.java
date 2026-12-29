//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.item;

import aqworlds.db.model.Enhancement;
import aqworlds.db.model.House;
import aqworlds.db.model.Item;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.requests.RequestExceptionModal;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import jdbchelper.NoResultException;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;

import java.util.Map;

public class EquipItem implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionModal {
        int itemId = Integer.parseInt(params[0]);
        Item item = world.items.get(itemId);
        String requiredPermission = item.getRequiredPermission();
        if (requiredPermission != null && !world.staffManager.hasPermission(user, requiredPermission)) {
            world.users.log(user, "Packet Edit [EquipItem]", "Attempted to equip an item without its rank permission.");
            throw new RequestExceptionModal("Unable to use restricted item!");
        } else if (item.isUpgrade() && (Integer) user.properties.get(Users.UPGRADE_DAYS) < 0) {
            world.users.log(user, "Packet Edit [EquipItem]", "Attempted to equip member-only item.");
            throw new RequestExceptionModal("Upgrade is required!");
        } else {
            if (item.getFactionId() > 1) {
				Map<Integer, Integer> factions = (Map) user.properties.get(Users.FACTIONS);
                if (!factions.containsKey(item.getFactionId()) || factions.get(item.getFactionId()) < item.getReqReputation())
                    throw new RequestExceptionModal("Reputation requirement not met!");
            }
			
            if (item.getLevel() > (Integer) user.properties.get(Users.LEVEL)) throw new RequestExceptionModal("Level requirement not met!");

            if (item.isTemporary()) {
                JSONObject eqp = (JSONObject) user.properties.get(Users.EQUIPMENT);
                JSONObject eqpObj = new JSONObject();
                JSONObject ei = new JSONObject();

                ei.put("uid", user.getUserId());
                ei.put("cmd", "equipItem");
                ei.put("ItemID", itemId);
                ei.put("strES", item.getEquipment());
                ei.put("sFile", item.getFile());
                ei.put("sLink", item.getLink());
                ei.put("sMeta", item.getMeta());

                eqpObj.put("ItemID", itemId);
                eqpObj.put("sFile", item.getFile());
                eqpObj.put("sLink", item.getLink());
                eqpObj.put("iRty", item.getRarity());
                eqp.put(item.getEquipment(), eqpObj);

                world.sendToRoom(ei, user, room);
            } else {
                world.db.getJdbc().beginTransaction();
                try {
                    QueryResult result = world.db.getJdbc().query("SELECT EnhID, Quantity FROM users_items WHERE ItemID = ? AND UserID = ? AND Bank = 0 FOR UPDATE", itemId, user.properties.get(Users.DATABASE_ID));
                    if (result.next()) {

                        int quantity = result.getInt("Quantity");
                        Enhancement enhancement = world.enhancements.get(result.getInt("EnhID"));
                        JSONObject eqp = (JSONObject)user.properties.get(Users.EQUIPMENT);

                        if (eqp.has(item.getEquipment())) {
                            JSONObject oldItem = eqp.getJSONObject(item.getEquipment());
                            int oldItemId = oldItem.getInt("ItemID");
                            world.db.getJdbc().run("UPDATE users_items SET Equipped = 0 WHERE ItemID = ? AND UserID = ? AND Wear = 0 AND Bank = 0", oldItemId, user.properties.get(Users.DATABASE_ID));
                        }

                        world.db.getJdbc().run("UPDATE users_items SET Equipped = 1 WHERE ItemID = ? AND UserID = ? AND Wear = 0 AND Bank = 0", itemId, user.properties.get(Users.DATABASE_ID));

                        JSONObject eqpObj = new JSONObject();
                        JSONObject ei = new JSONObject();

                        ei.put("uid", user.getUserId());
                        ei.put("cmd", "equipItem");
                        ei.put("ItemID", itemId);
                        ei.put("strES", item.getEquipment());
                        ei.put("sFile", item.getFile());
                        ei.put("sLink", item.getLink());
                        ei.put("sMeta", item.getMeta());

                        eqpObj.put("ItemID", itemId);
                        eqpObj.put("sFile", item.getFile());
                        eqpObj.put("sLink", item.getLink());
                        eqpObj.put("iRty", item.getRarity());

                        if (item.getEquipment().equals(Item.EQUIPMENT_WEAPON)) {
                            ei.put("sType", item.getType());
                            eqpObj.put("sType", item.getType());

                            user.properties.put(Users.ITEM_WEAPON, item);
                            user.properties.put(Users.ITEM_WEAPON_ENHANCEMENT, enhancement);

                            JSONObject houseId = eqp.getJSONObject("ar");
                            world.users.loadSkills(user, world.items.get(houseId.getInt("ItemID")), (Integer)user.properties.get(Users.CLASS_POINTS));
                        }
                        eqp.put(item.getEquipment(), eqpObj);

                        world.sendToRoom(ei, user, room);

                        if (item.getEquipment().equals(Item.EQUIPMENT_CLASS) || item.getEquipment().equals(Item.EQUIPMENT_CAPE) || item.getEquipment().equals(Item.EQUIPMENT_HELM) || item.getEquipment().equals(Item.EQUIPMENT_WEAPON)) {
                            if (item.getEquipment().equals(Item.EQUIPMENT_CLASS)) {
                                world.users.updateClass(user, item, quantity);
                            }

                            world.users.updateStats(user, enhancement, item.getEquipment());
                            world.users.sendStats(user);
                        }

                        if (item.getEquipment().equals(Item.EQUIPMENT_HOUSE)) {
                            world.db.getJdbc().run("UPDATE users SET HouseInfo = '' WHERE id = ?", user.properties.get(Users.DATABASE_ID));

                            String houseId = "house-" + user.properties.get(Users.DATABASE_ID);
                            Room house = world.zone.getRoomByName(houseId);

                            if (house != null) {
                                House houseObj = (House) world.areas.get("house-" + user.properties.get(Users.DATABASE_ID));
                                houseObj.setHouseInfo("");
                                houseObj.setFile(item.getFile());

                                User[] arrUsers = house.getAllUsers();
                                for (User playerInRoom : arrUsers) {
                                    world.send(new String[]{"server", "The map \"house-" + user.properties.get(Users.DATABASE_ID) + "\" is being rebuilt. You may join again in a few moments."}, playerInRoom);
                                    world.rooms.basicRoomJoin(user, "faroff");
                                }
                            }
                        }
                    }
                    result.close();
                } catch (NoResultException nre) {
                    if (world.db.getJdbc().isInTransaction())
                        world.db.getJdbc().rollbackTransaction();
                    SmartFoxServer.log.severe("Error in equip item: " + nre.getMessage());
                } catch (JdbcException je) {
                    if (world.db.getJdbc().isInTransaction())
                        world.db.getJdbc().rollbackTransaction();
                    SmartFoxServer.log.severe("Error in equip item transaction: " + je.getMessage());
                } finally {
                    if (world.db.getJdbc().isInTransaction())
                        world.db.getJdbc().commitTransaction();
                }
            }

        }
    }
}