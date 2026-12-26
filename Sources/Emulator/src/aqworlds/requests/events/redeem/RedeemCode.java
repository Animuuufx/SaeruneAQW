//
// Source code recreated from a .class file by IntelliJ IDEA
// (powered by FernFlower decompiler)
//

package aqworlds.requests.events.redeem;

import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;
import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.Date;

public class RedeemCode implements IRequest {

    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        String codeInserted = params[0].trim().toLowerCase();

        QueryResult redeemResults = world.db.getJdbc().query("SELECT * FROM redeems WHERE Code = ?", codeInserted);

        if (!redeemResults.next()) {
            redeemResults.close();
            throw new RequestExceptionMessage("The code you're trying to redeem is invalid!");
        }

        int id = redeemResults.getInt("id");
        int coins = redeemResults.getInt("Coins");
        int gold = redeemResults.getInt("Gold");
        int exp = redeemResults.getInt("Exp");
        int cp = redeemResults.getInt("ClassPoints");
        int itemId = redeemResults.getInt("ItemID");
        int qty = redeemResults.getInt("Quantity");
        int qtyLeft = redeemResults.getInt("QuantityLeft");
        boolean limited = redeemResults.getBoolean("Limited");
        boolean expires = redeemResults.getBoolean("Expires");
        Date expiredDate = redeemResults.getDate("DateExpiry");
        redeemResults.close();

        boolean isValid = false;

        int userRedeemCount = world.db.getJdbc().queryForInt("SELECT COUNT(*) AS rowcount FROM users_redeems WHERE UserID = ? AND RedeemID = ?", user.properties.get(Users.DATABASE_ID), id);

        if (userRedeemCount > 0) throw new RequestExceptionMessage("You already redeemed this code!");

        if (expires) {
            if (expiredDate.getDate() > new Date().getDate()) {
                isValid = true;
            } else {
                throw new RequestExceptionMessage("The code you're trying to redeem is already expired.");
            }
        } else if (limited) {
            if (qtyLeft > 0) {
                world.db.getJdbc().run("UPDATE redeems SET QuantityLeft = (QuantityLeft - 1) WHERE id = ?", id);
                isValid = true;
            } else {
                throw new RequestExceptionMessage("The code you're trying to redeem is out of stock.");
            }
        } else {
            isValid = true;
        }

        if (!isValid) throw new RequestExceptionMessage("Invalid Redeem Code");

        if (itemId > 0) world.users.dropItem(user, itemId, qty);

        world.db.getJdbc().beginTransaction();

        try {
            world.users.giveRewards(user, exp, gold, coins, cp, 0, -1, user.getUserId(), "p");

            world.send(new String[]{"server", "You successfully earned " + coins + " Coins, " + gold + " Gold, " + exp + " Experience, " + cp + " Class Points!"}, user);

            world.db.getJdbc().run("INSERT INTO users_redeems (RedeemID, UserID) VALUES (?, ?)", id, user.properties.get(Users.DATABASE_ID));

            System.out.println("SUCCESS REDEEM!");

            world.db.getJdbc().commitTransaction();
        } catch (JdbcException e) {
            if (world.db.getJdbc().isInTransaction())
                world.db.getJdbc().rollbackTransaction();

            System.out.println(e.getMessage());
        }
    }
}
