package aqworlds.requests.events.player;

import aqworlds.requests.IRequest;
import aqworlds.requests.RequestExceptionMessage;
import aqworlds.world.World;
import aqworlds.world.users.Stats;
import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.data.Room;
import it.gotoandplay.smartfoxserver.data.User;
import jdbchelper.JdbcException;
import jdbchelper.QueryResult;

public class SaveStatPoints implements IRequest {

    private static final String[] STAT_KEYS = {"STR", "INT", "DEX", "END", "WIS", "LCK"};

    @Override
    public void process(String[] params, User user, World world, Room room) throws RequestExceptionMessage {
        if (params == null || params.length != STAT_KEYS.length) {
            throw new RequestExceptionMessage("Invalid stat allocation request.");
        }

        int[] requested = new int[STAT_KEYS.length];
        int requestedTotal = 0;

        for (int i = 0; i < requested.length; i++) {
            try {
                requested[i] = Integer.parseInt(params[i]);
            } catch (NumberFormatException exception) {
                throw new RequestExceptionMessage("Invalid stat allocation value.");
            }

            if (requested[i] < 0 || requested[i] > 999) {
                throw new RequestExceptionMessage("Each stat allocation must be between 0 and 999.");
            }

            requestedTotal += requested[i];
        }

        Stats stats = (Stats) user.properties.get(Users.STATS);
        if (stats == null) {
            throw new RequestExceptionMessage("Your character stats are not ready. Please try again.");
        }

        // Capture level-derived values before validating the requested allocation.
        stats.update();
        for (int i = 0; i < STAT_KEYS.length; i++) {
            if (stats.getBaseInnate(STAT_KEYS[i]) + requested[i] > 999) {
                throw new RequestExceptionMessage(STAT_KEYS[i] + " cannot exceed 999.");
            }
        }

        int userId = (Integer) user.properties.get(Users.DATABASE_ID);

        try {
            world.db.getJdbc().beginTransaction();

            QueryResult result = world.db.getJdbc().query(
                    "SELECT StatPoints, StatStrength, StatIntellect, StatDexterity, StatEndurance, StatWisdom, StatLuck " +
                    "FROM users WHERE id = ? FOR UPDATE",
                    userId
            );

            if (!result.next()) {
                result.close();
                throw new RequestExceptionMessage("Your character could not be found.");
            }

            int availablePoints = result.getInt("StatPoints");
            int[] current = new int[]{
                    result.getInt("StatStrength"),
                    result.getInt("StatIntellect"),
                    result.getInt("StatDexterity"),
                    result.getInt("StatEndurance"),
                    result.getInt("StatWisdom"),
                    result.getInt("StatLuck")
            };
            result.close();

            int currentTotal = 0;
            for (int value : current) {
                currentTotal += value;
            }

            // Removing points from a stat refunds them to the unspent pool.
            int newAvailablePoints = availablePoints + currentTotal - requestedTotal;
            if (newAvailablePoints < 0) {
                throw new RequestExceptionMessage("You do not have enough stat points for this allocation.");
            }

            world.db.getJdbc().run(
                    "UPDATE users SET StatPoints = ?, StatStrength = ?, StatIntellect = ?, " +
                    "StatDexterity = ?, StatEndurance = ?, StatWisdom = ?, StatLuck = ? WHERE id = ?",
                    newAvailablePoints,
                    requested[0], requested[1], requested[2],
                    requested[3], requested[4], requested[5],
                    userId
            );

            world.db.getJdbc().commitTransaction();

            user.properties.put(Users.STAT_POINTS, newAvailablePoints);
            user.properties.put(Users.STAT_STRENGTH, requested[0]);
            user.properties.put(Users.STAT_INTELLECT, requested[1]);
            user.properties.put(Users.STAT_DEXTERITY, requested[2]);
            user.properties.put(Users.STAT_ENDURANCE, requested[3]);
            user.properties.put(Users.STAT_WISDOM, requested[4]);
            user.properties.put(Users.STAT_LUCK, requested[5]);

            // Recalculate combat stats, health, mana, and the client stat payload.
            world.users.sendStats(user, false);

        } catch (RequestExceptionMessage exception) {
            rollback(world);
            throw exception;
        } catch (JdbcException exception) {
            rollback(world);
            throw new RequestExceptionMessage("Your stat points could not be saved. Please try again.");
        } catch (RuntimeException exception) {
            rollback(world);
            throw exception;
        }
    }

    private void rollback(World world) {
        try {
            if (world.db.getJdbc().isInTransaction()) {
                world.db.getJdbc().rollbackTransaction();
            }
        } catch (Exception ignored) {
            // Preserve the original request failure.
        }
    }
}
