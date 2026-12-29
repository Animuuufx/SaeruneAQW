/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.requests.events.quest;

import aqworlds.db.model.*;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;

import java.util.Arrays;
import java.util.Map.Entry;
import net.sf.json.JSONArray;
import net.sf.json.JSONObject;

/**
 *
 * @author Mystical
 */
public class GetQuests implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        JSONObject q = new JSONObject();
        JSONObject arrQuests = new JSONObject();

        for (String strId : params) {
            int questId = Integer.parseInt(strId);
            Quest questObj = world.quests.get(questId);

            if (questObj != null) {
                JSONObject reqdArray = new JSONObject();
                JSONArray reqd = new JSONArray();
                JSONObject quest = new JSONObject();
                JSONObject oRewards = new JSONObject();
                JSONObject rewArray = new JSONObject();
                JSONArray rewards = new JSONArray();

                if (questObj.rewards.size() > 0) {
                    for (Entry<Integer, QuestReward> entry : questObj.rewards.entries()) {
                        QuestReward info = entry.getValue();
                        Item itemObj = world.items.get(info.itemId);
                        if (itemObj != null) {
                            JSONObject item = Item.getItemJSON(itemObj);
                            item.put("iQty", info.quantity);

                            rewArray.put(String.valueOf(info.itemId), item);
                            JSONObject rewardObj = new JSONObject();
                            rewardObj.put("ItemID", info.itemId);
                            rewardObj.put("QuestID", questId);
                            rewardObj.put("iRate", Math.round(info.rate * 100));
                            rewardObj.put("iType", info.type);
                            rewardObj.put("iQty", info.quantity);
                            rewards.add(rewardObj);

                            rewArray = new JSONObject();
                            if (oRewards.get("items" + info.type) != null) {
                                rewArray = (JSONObject) oRewards.get("items" + info.type);
                            }

                            rewArray.put(entry.hashCode(), item);
                            oRewards.put("items" + info.type, rewArray);
                        }
                    }
                }

                if(questObj.reqd.size() > 0) {
                    for (Entry<Integer, Integer> oItems : questObj.reqd.entrySet()) {
                        int reqItemID = oItems.getKey();
                        int quantity = oItems.getValue();
                        int mapId = oItems.getValue();

                        String frame = String.valueOf(oItems.getValue());
                        String cell = String.valueOf(oItems.getValue());

                        Item item = world.items.get(reqItemID);

                        if (item != null) {
                            JSONObject itemJSON = Item.getItemJSON(item);

                            reqdArray.put(String.valueOf(reqItemID), itemJSON);

                            JSONObject obj = new JSONObject();
                            obj.put("ItemID", reqItemID);
                            obj.put("QuestID", questId);
                            obj.put("iQty", quantity);
                            obj.put("MapID", mapId);
                            obj.put("Frame", String.valueOf(frame));
                            obj.put("Cell", String.valueOf(cell));
                            reqd.add(obj);
                        }
                    }
                }

                JSONArray turnin = new JSONArray();
                JSONObject oItems = new JSONObject();

                for (Entry<Integer, QuestRequirement> requirement : questObj.requirements.entries()) {
                    QuestRequirement questRequirements = requirement.getValue();

                    Item itemObj = world.items.get(requirement.getKey());
                    if (itemObj != null) {
                        JSONObject item = Item.getItemJSON(itemObj);

                        oItems.put(requirement.getKey(), item);

                        JSONObject turnInObj = new JSONObject();
                        turnInObj.put("ItemID", String.valueOf(requirement.getKey()));
                        turnInObj.put("QuestID", questId);
                        turnInObj.put("iQty", questRequirements.quantity);
                        turnin.add(turnInObj);
                    }
                }

                quest.put("FactionID", questObj.getFactionId());

                if (questObj.getFactionId() > 1)
                    quest.put("sFaction", world.factions.get(questObj.getFactionId()));

                quest.put("QuestID", questId);
                quest.put("bOnce", questObj.isOnce() ? 1 : 0);
                quest.put("bStaff", 0);
                quest.put("bUpg", questObj.isUpgrade() ? 1 : 0);

                if (questObj.getReqClassId() > 0) {
                    quest.put("sClass", world.items.get(questObj.getReqClassId()).getName());
                    quest.put("iClass", questObj.getReqClassId());
                }

                quest.put("iExp", questObj.getExperience());
                quest.put("iGold", questObj.getGold());
                quest.put("iCoins", questObj.getCoins());
                quest.put("iLvl", questObj.getLevel());
                quest.put("iRep", questObj.getReputation());
                quest.put("iReqCP", questObj.getReqClassPoints());
                quest.put("iReqRep", questObj.getReqReputation());
                quest.put("iSlot", questObj.getSlot());
                quest.put("iValue", questObj.getValue());
                quest.put("iWar", 0);
                if(questObj.reqd.size() > 0)
                    quest.put("reqd", reqd);
                quest.put("oReqd", reqdArray);
                quest.put("oItems", oItems);
                quest.put("oRewards", oRewards);
                quest.put("reward", rewards);
                quest.put("sDesc", questObj.getDescription());
                quest.put("sEndText", questObj.getEndText());
                quest.put("sName", questObj.getName());
                quest.put("turnin", turnin);

                if (!questObj.getField().isEmpty()) {
                    quest.put("sField", questObj.getField());
                    quest.put("iIndex", questObj.getIndex());
                }

                arrQuests.put(strId, quest);
            }
        }

        q.put("cmd", "getQuests");
        q.put("quests", arrQuests);

        world.send(q, user);
        if (world.staffManager.hasPermission(user, "staff.debug.quest_ids")) {
            world.send(new String[]{"server", "QuestsID: " + Arrays.toString(params).split("\\[")[1].split("]")[0]}, user);
        }
    }

}