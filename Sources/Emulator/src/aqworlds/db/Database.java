package aqworlds.db;

import com.zaxxer.hikari.HikariConfig;
import com.zaxxer.hikari.HikariDataSource;
import it.gotoandplay.smartfoxserver.SmartFoxServer;
import jdbchelper.JdbcHelper;
import aqworlds.config.ConfigData;

public class Database {

    private final JdbcHelper jdbc;

    public Database()
    {
        HikariConfig config = new HikariConfig();

        config.setJdbcUrl("jdbc:mysql://" + ConfigData.DB_HOST + ":" + ConfigData.DB_PORT + "/" + ConfigData.DB_NAME);
        config.setUsername(ConfigData.DB_USERNAME);
        config.setPassword(ConfigData.DB_PASSWORD);

        config.setMaximumPoolSize(ConfigData.MAXIMUM_POOL_SIZE);
        config.setConnectionTimeout(ConfigData.CONNECTION_TIMEOUT);
        config.setLeakDetectionThreshold(ConfigData.LEAK_DETECTION_THRESHOLD);
        config.setMinimumIdle(ConfigData.MINIMUM_IDLE);
        config.setIdleTimeout(ConfigData.IDLE_TIMEOUT);
        config.setMaxLifetime(ConfigData.MAX_LIFE_TIME);
        config.setAutoCommit(true);

        config.addDataSourceProperty("cachePrepStmts", ConfigData.CACHE_PRERP_STMTS);
        config.addDataSourceProperty("prepStmtCacheSize", ConfigData.PREP_STMT_CACHE_SIZE);
        config.addDataSourceProperty("prepStmtCacheSqlLimit", ConfigData.PREP_STMT_CACHE_SQL_LIMIT);
        config.addDataSourceProperty("useSSL", ConfigData.USE_SSL);

        HikariDataSource dataSource = new HikariDataSource(config);
        jdbc = new JdbcHelper(dataSource);

        SmartFoxServer.log.info("Database connections initialized.");
    }

    public JdbcHelper getJdbc() {
        return jdbc;
    }

    public void destroy() {
        try {
            SmartFoxServer.log.info("Database connections destroyed.");
        } catch (Exception ex) {
            SmartFoxServer.log.severe("Error disposing connection pool: " + ex.getMessage());
        }
    }

}
