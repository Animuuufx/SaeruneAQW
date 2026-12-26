package aqworlds.requests.events.loadouts;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.requests.RequestExceptionModal;
import aqworlds.requests.events.item.EquipItem;
import aqworlds.requests.events.item.UnequipItem;
import aqworlds.requests.events.player.ChangeArmorColor;
import aqworlds.requests.events.player.ChangeColor;
import aqworlds.world.World;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;

import java.util.ArrayList;
import java.util.HashSet;

public class EquipLoadOut implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage, RequestExceptionModal {
        String name = params[1];
        int keepColor = Integer.parseInt(params[2]);

        QueryResult outfit = world.db.getJdbc().query("SELECT * FROM users_outfits WHERE Name = ? AND UserID = ?", name, user.properties.get(Users.DATABASE_ID));

        if (!outfit.next()) throw new RequestExceptionMessage("Error equip loadout!");

        String[] equipments = outfit.getString("Equipments").split(",");
        String colorAccessory = outfit.getString("ColorAccessory");
        String colorBase = outfit.getString("ColorAccessory");
        String colorTrim = outfit.getString("ColorTrim");
        String colorHair = outfit.getString("ColorHair");
        String colorSkin = outfit.getString("ColorSkin");
        String colorEye = outfit.getString("ColorEye");

        outfit.close();

        HashSet<Integer> excludeItem = new HashSet<>();
        HashSet<String> missingItem = new HashSet<>();

        for (String equipment : equipments) {
            int itemId = Integer.parseInt(equipment);

            QueryResult userItem = world.db.getJdbc().query("SELECT Equipped FROM users_items WHERE UserID = ? AND ItemID = ?", user.properties.get(Users.DATABASE_ID), itemId);

            if (userItem.next())
            {
                boolean isEquipped = userItem.getBoolean("Equipped");

                if (!isEquipped) new EquipItem().process(new String[] { String.valueOf(itemId) }, user, world, room);

                excludeItem.add(itemId);
            }
            else
            {
                missingItem.add(equipment);
            }

            userItem.close();
        }

        QueryResult userItems = world.db.getJdbc().query("SELECT ItemID FROM users_items WHERE UserID = ? AND Equipped = 1 AND Bank = 0", user.properties.get(Users.DATABASE_ID));

        while (userItems.next()) {
            int itemId = userItems.getInt("ItemID");

            if (excludeItem.contains(itemId) || missingItem.contains(String.valueOf(itemId))) continue;

            new UnequipItem().process(new String[] { String.valueOf(itemId) }, user, world, room);
        }

        userItems.close();

        if (missingItem.size() > 0) {
            world.db.getJdbc().beginTransaction();
            try {
                ArrayList<String> newEquipments = new ArrayList<>();

                for (String equipment : equipments) {
                    if (missingItem.contains(equipment)) continue;
                    newEquipments.add(equipment);
                }

                world.db.getJdbc().execute("UPDATE users_outfits SET Equipments = ? WHERE UserID = ? AND Name = ?", String.join(",", newEquipments), user.properties.get(Users.DATABASE_ID), name);

                world.send(new String[]{"server", "Missing item has been removed from equipment."}, user);

                world.db.getJdbc().commitTransaction();
            } catch (JdbcException ignored) {
                if (world.db.getJdbc().isInTransaction())
                    world.db.getJdbc().rollbackTransaction();
            }
        }

        world.users.sendStats(user);

        if (keepColor == 1) {
            new ChangeColor().process(new String[] { colorSkin, colorHair, colorEye, String.valueOf(user.properties.get(Users.HAIR_ID)) }, user, world, room);
            new ChangeArmorColor().process(new String[] { colorBase, colorTrim, colorAccessory }, user, world, room);
        }
    }

}
