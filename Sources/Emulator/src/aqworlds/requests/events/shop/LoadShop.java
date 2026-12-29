/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.requests.events.shop;

import aqworlds.db.model.*;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;

import java.util.*;

import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

/**
 *
 * @author Mystical
 */
public class LoadShop implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        int shopId = Integer.parseInt(params[0]);

        if (!world.shops.containsKey(shopId)) {
            if (world.staffManager.hasPermission(user, "staff.debug.shop_id")) {
                world.send(new String[]{"server", "ShopID: " + shopId}, user);
            }
            return;
        }

        if (room == null) throw new RequestExceptionMessage("A system error occured. Please try again later.");

        Shop shopObj = world.shops.get(shopId);
        boolean isLocked = false;

        String shopPermission = shopObj.getRequiredPermission();
        if (shopPermission != null && !world.staffManager.hasPermission(user, shopPermission)) {
            world.sendModal("Your rank does not have access to this shop.", "red,medium", user);
            return;
        }

        isWheel(user, world, shopId, shopObj);

        ShopSeasonal shopSeasonal = world.shopSeasonal.getOrDefault(shopId, null);

        if (shopSeasonal != null && new Date().after(shopSeasonal.getEndDate()))
        {
            isLocked = true;
            world.sendModal("Shop is not available.", "red,medium", user);
        }

        JSONObject shop = new JSONObject();
        JSONObject shopinfo = new JSONObject();
        JSONArray items = new JSONArray();

        for (Map.Entry<Integer, Integer> entry : shopObj.items.entrySet()) {
            int shopItemId = entry.getKey();
            int itemId = entry.getValue();

            Item itemObj = world.items.get(itemId);

            if (itemObj != null) {
                Enhancement enhancement = world.enhancements.get(itemObj.getEnhId());

                JSONObject item;
                String itemPermission = itemObj.getRequiredPermission();
                boolean hasItemPermission = itemPermission == null
                        || world.staffManager.hasPermission(user, itemPermission);

                if (!hasItemPermission || isLocked) {
                    item = Item.getItemJSON(itemObj);
                    item.put("ItemID", item.hashCode());
                    item.put("sName", itemObj.getName() + " Preview");
                } else {
                    item = Item.getItemJSON(itemObj, enhancement);
                }
                item.put("bStaff", (itemPermission != null || itemObj.isStaff()) ? 1 : 0);
                item.put("bStaffAccess", hasItemPermission && !isLocked ? 1 : 0);

                if (shopObj.isLimited()) {
                    int quantityRemain = world.db.getJdbc().queryForInt("SELECT QuantityRemain FROM shops_items WHERE id = ?", shopItemId);
                    item.put("iQtyRemain", quantityRemain);
                } else
                    item.put("iQtyRemain", -1);

                item.put("ShopItemID", shopItemId);

                item.put("iQty", itemObj.getQuantity());
                item.put("iQSindex", itemObj.getQuestStringIndex());
                item.put("iQSvalue", itemObj.getQuestStringValue());
                item.put("iReqCP", itemObj.getReqClassPoints());
                item.put("iReqRep", itemObj.getReqReputation());
                item.put("FactionID", itemObj.getFactionId());
                item.put("sFaction", world.factions.get(itemObj.getFactionId()));
                item.put("iCost", (itemObj.getCost() * itemObj.getQuantity()));

                if (itemObj.getReqClassId() > 0) {
                    item.put("iClass", itemObj.getReqClassId());
                    item.put("sClass", world.items.get(itemObj.getReqClassId()).getName());
                }

                if (!itemObj.requirements.isEmpty()) {
                    JSONArray turnInArr = new JSONArray();

                    for (Map.Entry<Integer, Integer> require : itemObj.requirements.entrySet()) {
                        int reqItemId = require.getKey();
                        Item reqItemObj = world.items.getOrDefault(reqItemId, null);

                        if (reqItemObj == null) continue;

                        JSONObject wObj = new JSONObject();
                        wObj.put("ItemID", reqItemId);
                        wObj.put("iQty", require.getValue() >= reqItemObj.getStack() ? reqItemObj.getStack() : require.getValue());
                        wObj.put("sName", reqItemObj.getName());
                        turnInArr.add(wObj);
                    }

                    item.put("turnin", turnInArr);
                }

                items.add(item);
            }
        }

        shopinfo.put("bHouse", shopObj.isHouse() ? 1 : 0);
        shopinfo.put("bStaff", shopPermission != null ? 1 : 0);
        shopinfo.put("bUpgrd", shopObj.isUpgrade() ? 1 : 0);
        shopinfo.put("bLimited", shopObj.isLimited() ? 1 : 0);
        shopinfo.put("iIndex", "-1");
        shopinfo.put("items", items);
        shopinfo.put("ShopID", shopId);
        shopinfo.put("sField", shopObj.getField());
        shopinfo.put("sName", shopObj.getName());

        shop.put("cmd", "loadShop");
        shop.put("shopinfo", shopinfo);

        world.send(shop, user);
    }
	
    private void isWheel(User user, World world, int ShopID, Shop shopObj) throws RequestExceptionMessage {
        Iterator<Map.Entry<Integer, Wheel>> wheel = world.wheels.entrySet().iterator();

        if (ShopID == 1) {
            shopObj.items.clear();

            while(wheel.hasNext()) {
                Map.Entry<Integer, Wheel> entry = wheel.next();
                shopObj.items.put(entry.getKey(), entry.getKey());
            }
        }

    }
	
}