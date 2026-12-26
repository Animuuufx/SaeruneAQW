/*
 * (c) 2013 InfinityArts
 * All codes are for use only in HiddenProject
 */
package aqworlds.config;

import it.gotoandplay.smartfoxserver.SmartFoxServer;
import java.io.BufferedWriter;
import java.io.File;
import java.io.FileInputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.Arrays;
import java.util.List;
import java.util.Properties;

public final class ConfigData {

    public static final String DB_HOST;
    public static final String DB_NAME;
    public static final String DB_USERNAME;
    public static final String DB_PASSWORD;
    public static final int DB_PORT;

    public static final int MAX_CONNECTION;
    public static final int MAXIMUM_POOL_SIZE;
    public static final int CONNECTION_TIMEOUT;
    public static final int LEAK_DETECTION_THRESHOLD;
    public static final int MINIMUM_IDLE;
    public static final int IDLE_TIMEOUT;
    public static final int MAX_LIFE_TIME;

    public static final boolean CACHE_PRERP_STMTS;
    public static final int PREP_STMT_CACHE_SIZE;
    public static final int PREP_STMT_CACHE_SQL_LIMIT;
    public static final boolean USE_SSL;

    public static final String SERVER_NAME;
    public static final boolean STAFF_ONLY;

    public static long ANTI_MESSAGEFLOOD_MIN_MSG_TIME;
    public static int ANTI_MESSAGEFLOOD_TOLERANCE;
    public static int ANTI_MESSAGEFLOOD_MAX_REPEATED;
    public static int ANTI_MESSAGEFLOOD_WARNINGS;

    public static long ANTI_REQUESTFLOOD_REQUEST_COUNTER_MAX;

    public static List<String> ANTI_REQUEST_FLOOD_EXCEPTION;

    public static long ANTI_REQUESTFLOOD_MIN_MSG_TIME;
    public static int ANTI_REQUESTFLOOD_TOLERANCE;
    public static int ANTI_REQUESTFLOOD_MAX_REPEATED;
    public static int ANTI_REQUESTFLOOD_WARNINGS;

    public static boolean ANTI_REQUESTFLOOD_REPEAT_ENABLED;

    private static final String DEFAULT_CONFIG_NAME = "aqworld.conf";
    private static final String CONFIG_DIR = "conf";

    private ConfigData() {
        throw new AssertionError("Cannot instantiate ConfigData");
    }

    static {
        Properties config = initializeConfig();

        DB_HOST = config.getProperty("database.host");
        DB_USERNAME = config.getProperty("database.user");
        DB_PASSWORD = config.getProperty("database.pass");
        DB_NAME = config.getProperty("database.name");
        DB_PORT = parseInteger(config.getProperty("database.port"), 3306);

        MAX_CONNECTION = parseInteger(config.getProperty("connection.max_connection"), 10);

        // CONNECTION CONFIG
        MAXIMUM_POOL_SIZE = parseInteger(config.getProperty("connection.config.maximum_pool_size"), 10);
        CONNECTION_TIMEOUT = parseInteger(config.getProperty("connection.config.connections_timeout"), 10000);
        LEAK_DETECTION_THRESHOLD = parseInteger(config.getProperty("connection.config.leak_detection_threshold"), 30000);
        MINIMUM_IDLE = parseInteger(config.getProperty("connection.config.minimum_idle"), 5);
        IDLE_TIMEOUT = parseInteger(config.getProperty("connection.config.idle_timeout"), 120000);
        MAX_LIFE_TIME = parseInteger(config.getProperty("connection.config.max_lifetime"), 600000);

        CACHE_PRERP_STMTS = Boolean.parseBoolean(config.getProperty("data.source.cache_prep_stmts"));
        PREP_STMT_CACHE_SIZE = parseInteger(config.getProperty("data.source.prep_stmt_cache_size"), 250);
        PREP_STMT_CACHE_SQL_LIMIT = parseInteger(config.getProperty("data.source.prep_stmt_cache_sql_limit"), 2048);
        USE_SSL = Boolean.parseBoolean(config.getProperty("data.source.use_ssl"));

        ANTI_REQUESTFLOOD_REQUEST_COUNTER_MAX = Long.parseLong(config.getProperty("antiflood.request.request_counter.max"));

        SERVER_NAME = config.getProperty("server.name");
        STAFF_ONLY = Boolean.parseBoolean(config.getProperty("server.staff_only"));

        // Anti Message Floor
        ANTI_MESSAGEFLOOD_MIN_MSG_TIME = Long.parseLong(config.getProperty("antiflood.message.minimumtime"));
        ANTI_MESSAGEFLOOD_TOLERANCE = Integer.parseInt(config.getProperty("antiflood.message.tolerance"));
        ANTI_MESSAGEFLOOD_MAX_REPEATED = Integer.parseInt(config.getProperty("antiflood.message.maxrepeated"));
        ANTI_MESSAGEFLOOD_WARNINGS = Integer.parseInt(config.getProperty("antiflood.message.warnings"));

        // Anti Request Flood Exceptions
        ANTI_REQUEST_FLOOD_EXCEPTION = Arrays.asList(config.getProperty("antiflood.request.flood.exceptions").split(","));

        // Anti Request Flood
        ANTI_REQUESTFLOOD_WARNINGS = Integer.parseInt(config.getProperty("antiflood.request.warnings"));
        ANTI_REQUESTFLOOD_TOLERANCE = Integer.parseInt(config.getProperty("antiflood.request.tolerance"));
        ANTI_REQUESTFLOOD_MIN_MSG_TIME = Long.parseLong(config.getProperty("antiflood.request.minimumtime"));

        // Anti Request Repeat Filter
        ANTI_REQUESTFLOOD_REPEAT_ENABLED = Boolean.parseBoolean(config.getProperty("antiflood.request.enablerepeatfilter"));
        ANTI_REQUESTFLOOD_MAX_REPEATED = Integer.parseInt(config.getProperty("antiflood.request.maxrepeated"));
    }

    private static Properties initializeConfig() {
        Properties config = new Properties();
        try {
            try (FileInputStream input = new FileInputStream(getConfigPath().toFile())) {
                config.load(input);
            }
        } catch (IOException e) {
            SmartFoxServer.log.severe("Failed to initialize configuration: " + e.getMessage());
            throw new RuntimeException("Configuration initialization failed", e);
        }
        return config;
    }

    private static Path getConfigPath() throws IOException {
        String configName = System.getProperty("aqworld.config", DEFAULT_CONFIG_NAME);
        Path currentDir = Paths.get("").toAbsolutePath();
        Path configDir = currentDir.resolve(CONFIG_DIR);

        Files.createDirectories(configDir);
        return configDir.resolve(configName);
    }

    private static int parseInteger(String value, int defaultValue) {
        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            SmartFoxServer.log.warning(String.format("Invalid integer value '%s', using default: %d", value, defaultValue));
            return defaultValue;
        }
    }

}