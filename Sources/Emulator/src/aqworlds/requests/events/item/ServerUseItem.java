//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.item;

import aqworlds.db.model.Achievement;
import aqworlds.db.model.Item;
import aqworlds.db.model.Title;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.users.Users;
import aqworlds.world.World;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;
import org.apache.commons.math3.util.Pair;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import static java.lang.Integer.parseInt;

public class ServerUseItem implements IRequest {

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String option = params[0];
        if (option.equals("+")) {
            int itemid = parseInt(params[1]);
			
            Item item = world.items.get(itemid);
            if (item != null && item.getType().equals("ServerUse")) {
                if (item.isUpgrade() && (Integer) user.properties.get(Users.UPGRADE_DAYS) < 0) {
                    JSONObject cac = new JSONObject();
                    cac.put("cmd", "popupmsg");
                    cac.put("strMsg", "This item is member only!");
                    cac.put("strGlow", "red,medium");
                    cac.put("bitSuccess", 0);
                    world.send(cac, user);
                    return;
                }
                if (item.getLink().contains("::")) {
                    String[] itemParams = item.getLink().split("::");
                    String type = itemParams[0];
                    switch (type) {
                        case "achievement":
                            int achievementId = Integer.parseInt(itemParams[1]);
                            int achievementCount = world.db.getJdbc().queryForInt("SELECT COUNT(*) AS rowcount FROM users_achievements WHERE AchievementID = ? AND UserID = ?", achievementId, user.properties.get(Users.DATABASE_ID));
                            if (achievementCount >= 1) throw new RequestExceptionMessage("You already have unlocked this title!");

                            Achievement achievement = world.achievements.get(achievementId);
                            if (achievement == null) throw new RequestExceptionMessage("Invalid Achievement.");

                            if (world.users.turnInItem(user, itemid, 1)) {
                                world.db.getJdbc().run("INSERT INTO users_achievements (UserID, AchievementID) VALUES (?, ?)", user.properties.get(Users.DATABASE_ID), achievementId);
								world.sendModal("You successfully gained the achievement " + achievement.getName() + ".", "green,medium", user);
                            }
                            break;
						case "title":
							Integer titleId = parseInt(itemParams[1]);
							int titleCount = world.db.getJdbc().queryForInt("SELECT COUNT(*) AS rowcount FROM users_titles WHERE TitleID = ? AND UserID = ?", titleId, user.properties.get(Users.DATABASE_ID));
							if (titleCount >= 1) throw new RequestExceptionMessage("You already have unlocked this title!");

							Title title = world.titles.get(titleId);
							if (title == null) throw new RequestExceptionMessage("Invalid Title.");

							if (world.users.turnInItem(user, itemid, 1)) {
								world.db.getJdbc().run("INSERT INTO users_titles (UserID, TitleID) VALUES (?, ?)", user.properties.get(Users.DATABASE_ID), titleId);
								world.sendModal("You successfully gained the title" + title.getName() + ".", "green,medium", user);
							}
							break;
						default:
                    	    int minutes = Integer.parseInt(itemParams[1]);
                    	    boolean showShop = Boolean.parseBoolean(itemParams[2]);
                    	    if (world.users.turnInItem(user, itemid, 1)) {
                        	    JSONObject boost = new JSONObject();
                        	    boost.put("cmd", type);
                        	    boost.put("bShowShop", showShop);
                        	    boost.put("op", option);
                        	    QueryResult boosts = world.db.getJdbc().query("SELECT ExpBoostExpire, CpBoostExpire, GoldBoostExpire, CoinsBoostExpire, RepBoostExpire, UpgradeExpire FROM users WHERE id = ?", user.properties.get(Users.DATABASE_ID));
                        	    if (boosts.next()) {
                            	    int repMinLeft;
									switch (type) {
										case "xpboost":
                                	    	repMinLeft = world.db.getJdbc().queryForInt("SELECT TIMESTAMPDIFF(MINUTE, NOW(), ?)", boosts.getString("ExpBoostExpire"));
                                	    	repMinLeft = Math.max(repMinLeft, 0);
                                	    	world.db.getJdbc().run("UPDATE users SET ExpBoostExpire = DATE_ADD(NOW(), INTERVAL ? MINUTE) WHERE id = ?",minutes + repMinLeft, user.properties.get(Users.DATABASE_ID));
                                	    	user.properties.put(Users.BOOST_XP, true);
                                	    	boost.put("iSecsLeft", (minutes + repMinLeft) * 60);    
											break;
										case "gboost":
                                	    	repMinLeft = world.db.getJdbc().queryForInt("SELECT TIMESTAMPDIFF(MINUTE,NOW(),?)", boosts.getString("GoldBoostExpire"));
                                	    	repMinLeft = Math.max(repMinLeft, 0);
                                	    	world.db.getJdbc().run("UPDATE users SET GoldBoostExpire = DATE_ADD(NOW(), INTERVAL ? MINUTE) WHERE id = ?", minutes + repMinLeft, user.properties.get(Users.DATABASE_ID));
                                	    	user.properties.put(Users.BOOST_GOLD, true);
                                	    	boost.put("iSecsLeft", (minutes + repMinLeft) * 60);
											break;
										case "coinsboost":
                                	    	repMinLeft = world.db.getJdbc().queryForInt("SELECT TIMESTAMPDIFF(MINUTE,NOW(),?)", boosts.getString("CoinsBoostExpire"));
                                	    	repMinLeft = Math.max(repMinLeft, 0);
                                	    	world.db.getJdbc().run("UPDATE users SET CoinsBoostExpire = DATE_ADD(NOW(), INTERVAL ? MINUTE) WHERE id = ?", minutes + repMinLeft, user.properties.get(Users.DATABASE_ID));
                                	    	user.properties.put(Users.BOOST_COINS, true);
                                	    	boost.put("iSecsLeft", (minutes + repMinLeft) * 60);
											break;
										case "cpboost":
                                	    	repMinLeft = world.db.getJdbc().queryForInt("SELECT TIMESTAMPDIFF(MINUTE, NOW(), ?)", boosts.getString("CpBoostExpire"));
                                	    	repMinLeft = Math.max(repMinLeft, 0);
                                	    	world.db.getJdbc().run("UPDATE users SET CpBoostExpire = DATE_ADD(NOW(), INTERVAL ? MINUTE) WHERE id = ?", minutes + repMinLeft, user.properties.get(Users.DATABASE_ID));
                                	    	user.properties.put(Users.BOOST_CP, true);
                                	    	boost.put("iSecsLeft", (minutes + repMinLeft) * 60);
											break;
										case "repboost":
                                	    	repMinLeft = world.db.getJdbc().queryForInt("SELECT TIMESTAMPDIFF(MINUTE, NOW() , ?)", boosts.getString("RepBoostExpire"));
                                	    	repMinLeft = Math.max(repMinLeft, 0);
                                	    	world.db.getJdbc().run("UPDATE users SET RepBoostExpire = DATE_ADD(NOW(), INTERVAL ? MINUTE) WHERE id = ?", minutes + repMinLeft, user.properties.get(Users.DATABASE_ID));
                                	    	user.properties.put(Users.BOOST_REP, true);
                                	    	boost.put("iSecsLeft", (minutes + repMinLeft) * 60);
											break;
									}
									
                            	    world.send(boost, user);
                        	    }

                        	    boosts.close();
                    	    }
						    break;
					}
			    } else
					throw new RequestExceptionMessage("This feature is not yet available.", "server");
            }
        } else {
            String type = params[1];
			
            JSONObject boost = new JSONObject();
			
            boost.put("cmd", type);
            boost.put("op", option);

			switch (type) {
				case "xpboost":
				    user.properties.put(Users.BOOST_XP, false);
					break;
				case "gboost":
				    user.properties.put(Users.BOOST_GOLD, false);
					break;
				case "coinsboost":
				    user.properties.put(Users.BOOST_COINS, false);
					break;
				case "cpboost":
				    user.properties.put(Users.BOOST_CP, false);
					break;
				case "repboost":
				    user.properties.put(Users.BOOST_REP, false);
					break;
			}

            world.send(boost, user);
        }

    }
}
