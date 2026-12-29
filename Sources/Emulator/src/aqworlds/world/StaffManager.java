package aqworlds.world;

import aqworlds.world.users.Users;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import it.gotoandplay.smartfoxserver.data.User;
import it.gotoandplay.smartfoxserver.data.Room;
import jdbchelper.QueryResult;
import net.sf.json.JSONObject;

import java.util.Collections;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

/**
 * Database-backed staff ranks and permissions.
 *
 * Access in the legacy users table remains the account-enabled/ban flag.
 * Staff authority is exclusively determined by staff_ranks and
 * staff_rank_permissions.
 */
public final class StaffManager {

    public static final String PERMISSION_ALL = "*";
    private final World world;
    private final Map<Integer, Rank> ranks = new HashMap<Integer, Rank>();
    private int defaultRankId = -1;

    public StaffManager(World world) {
        this.world = world;
    }

    public synchronized void reload() {
        Map<Integer, Rank> loadedRanks = new HashMap<Integer, Rank>();
        int loadedDefaultRankId = -1;

        QueryResult rankRows = world.db.getJdbc().query(
                "SELECT id, Name, Prefix, LabelColor, ChatColor, IsStaff, IsDefault, Priority " +
                "FROM staff_ranks WHERE Enabled = 1 ORDER BY Priority DESC, id ASC"
        );

        try {
            while (rankRows.next()) {
                Rank rank = new Rank(
                        rankRows.getInt("id"),
                        rankRows.getString("Name"),
                        rankRows.getString("Prefix"),
                        rankRows.getString("LabelColor"),
                        rankRows.getString("ChatColor"),
                        rankRows.getInt("IsStaff") == 1,
                        rankRows.getInt("Priority")
                );
                loadedRanks.put(rank.id, rank);
                if (rankRows.getInt("IsDefault") == 1) {
                    loadedDefaultRankId = rank.id;
                }
            }
        } finally {
            rankRows.close();
        }

        if (loadedRanks.isEmpty() || loadedDefaultRankId < 0 || !loadedRanks.containsKey(loadedDefaultRankId)) {
            throw new IllegalStateException("Staff ranks are not configured. Import Sources/Emulator/sql/staff-system.sql first.");
        }

        QueryResult permissionRows = world.db.getJdbc().query(
                "SELECT RankID, PermissionKey FROM staff_rank_permissions WHERE Allowed = 1"
        );
        try {
            while (permissionRows.next()) {
                Rank rank = loadedRanks.get(permissionRows.getInt("RankID"));
                if (rank != null) {
                    String permission = permissionRows.getString("PermissionKey");
                    if (permission != null && !permission.trim().isEmpty()) {
                        rank.permissions.add(permission.trim().toLowerCase(Locale.ROOT));
                    }
                }
            }
        } finally {
            permissionRows.close();
        }

        synchronized (ranks) {
            ranks.clear();
            ranks.putAll(loadedRanks);
            defaultRankId = loadedDefaultRankId;
        }

        // Refresh permissions/rank presentation for players already online too.
        for (Object online : world.zone.getUserList()) {
            if (online instanceof User) {
                User onlineUser = (User) online;
                Object databaseId = onlineUser.properties.get(Users.DATABASE_ID);
                if (databaseId instanceof Number) {
                    int latestRankId = world.db.getJdbc().queryForInt(
                            "SELECT StaffRankID FROM users WHERE id = ?",
                            ((Number) databaseId).intValue()
                    );
                    onlineUser.properties.put(Users.STAFF_RANK_ID, latestRankId);
                }
                applyUserRank(onlineUser);

                Room onlineRoom = world.zone.getRoom(onlineUser.getRoom());
                if (onlineRoom == null) {
                    sendRankData(onlineUser, onlineUser);
                } else {
                    for (User recipient : onlineRoom.getAllUsers()) {
                        sendRankData(onlineUser, recipient);
                    }
                }
            }
        }

        SmartFoxServer.log.info("Staff ranks loaded: " + loadedRanks.size()
                + ", default rank: " + loadedRanks.get(loadedDefaultRankId).name);
    }

    private void sendRankData(User target, User recipient) {
        boolean self = target.getUserId() == recipient.getUserId();
        JSONObject response = new JSONObject();
        response.put("cmd", "initUserData");
        response.put("data", world.users.getUserData(target.getUserId(), self));
        response.put("strFrame", target.properties.get(Users.FRAME));
        response.put("strPad", target.properties.get(Users.PAD));
        response.put("uid", target.getUserId());
        world.send(response, recipient);
    }

    /**
     * Attach a rank and its server-only permission set to a logged-in session.
     */
    public void applyUserRank(User user) {
        if (user == null || user.properties == null) {
            return;
        }

        int rankId = 0;
        Object rawRankId = user.properties.get(Users.STAFF_RANK_ID);
        if (rawRankId instanceof Number) {
            rankId = ((Number) rawRankId).intValue();
        }

        Rank rank = getRank(rankId);
        if (rank == null) {
            rank = getDefaultRank();
            user.properties.put(Users.STAFF_RANK_ID, rank.id);
        }

        user.properties.put(Users.STAFF_RANK, rank);
        user.properties.put(Users.STAFF_PERMISSIONS,
                Collections.unmodifiableSet(new HashSet<String>(rank.permissions)));
    }

    public Rank getRank(int id) {
        synchronized (ranks) {
            return ranks.get(id);
        }
    }

    public Rank getDefaultRank() {
        synchronized (ranks) {
            return ranks.get(defaultRankId);
        }
    }

    public Rank getRank(User user) {
        if (user == null || user.properties == null) {
            return getDefaultRank();
        }

        Object rank = user.properties.get(Users.STAFF_RANK);
        if (rank instanceof Rank) {
            return (Rank) rank;
        }

        Object rankId = user.properties.get(Users.STAFF_RANK_ID);
        if (rankId instanceof Number) {
            Rank found = getRank(((Number) rankId).intValue());
            if (found != null) {
                return found;
            }
        }

        return getDefaultRank();
    }

    public boolean hasPermission(User user, String permission) {
        return sessionHasPermission(user, permission);
    }

    public static boolean sessionHasPermission(User user, String permission) {
        if (permission == null || permission.trim().isEmpty()) {
            return false;
        }

        Object rawPermissions = (user == null || user.properties == null)
                ? null : user.properties.get(Users.STAFF_PERMISSIONS);
        if (!(rawPermissions instanceof Set)) {
            return false;
        }

        @SuppressWarnings("unchecked")
        Set<String> permissions = (Set<String>) rawPermissions;
        String requested = permission.trim().toLowerCase(Locale.ROOT);

        if (permissions.contains(PERMISSION_ALL) || permissions.contains(requested)) {
            return true;
        }

        // Hierarchical grants: staff.moderation.* grants
        // staff.moderation.mute, staff.moderation.kick, etc.
        int dot = requested.lastIndexOf('.');
        while (dot > 0) {
            String wildcard = requested.substring(0, dot) + ".*";
            if (permissions.contains(wildcard)) {
                return true;
            }
            dot = requested.lastIndexOf('.', dot - 1);
        }

        return false;
    }

    public boolean isStaff(User user) {
        Rank rank = getRank(user);
        return rank != null && rank.isStaff;
    }

    public Set<String> getPermissions(User user) {
        Rank rank = getRank(user);
        if (rank == null) {
            return Collections.emptySet();
        }
        return Collections.unmodifiableSet(new HashSet<String>(rank.permissions));
    }

    public int getPriority(User user) {
        Rank rank = getRank(user);
        return rank == null ? 0 : rank.priority;
    }

    public boolean hasRankPermission(int rankId, String permission) {
        Rank rank = getRank(rankId);
        if (rank == null || permission == null || permission.trim().isEmpty()) {
            return false;
        }

        String requested = permission.trim().toLowerCase(Locale.ROOT);
        if (rank.permissions.contains(PERMISSION_ALL) || rank.permissions.contains(requested)) {
            return true;
        }

        int dot = requested.lastIndexOf('.');
        while (dot > 0) {
            if (rank.permissions.contains(requested.substring(0, dot) + ".*")) {
                return true;
            }
            dot = requested.lastIndexOf('.', dot - 1);
        }
        return false;
    }

    public static final class Rank {
        public final int id;
        public final String name;
        public final String prefix;
        public final String labelColor;
        public final String chatColor;
        public final boolean isStaff;
        public final int priority;
        private final Set<String> permissions = new HashSet<String>();

        private Rank(int id, String name, String prefix, String labelColor,
                     String chatColor, boolean isStaff, int priority) {
            this.id = id;
            this.name = name == null ? "Player" : name;
            this.prefix = cleanPrefix(prefix);
            this.labelColor = cleanColor(labelColor, "FFFFFF");
            this.chatColor = cleanColor(chatColor, "9CCAFD");
            this.isStaff = isStaff;
            this.priority = priority;
        }

        private static String cleanPrefix(String value) {
            return value == null ? "" : value.trim();
        }

        private static String cleanColor(String value, String fallback) {
            if (value == null) {
                return fallback;
            }
            String color = value.trim().replace("#", "").toUpperCase(Locale.ROOT);
            if (!color.matches("[0-9A-F]{6}")) {
                return fallback;
            }
            return color;
        }
    }
}
