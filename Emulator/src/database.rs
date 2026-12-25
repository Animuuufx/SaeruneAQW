use anyhow::Result;
use sha2::{Digest, Sha256};
use sqlx::{mysql::MySqlPoolOptions, FromRow, MySqlPool};
use std::collections::HashMap;

#[derive(Clone, Debug, FromRow)]
pub struct AuthenticatedPlayer {
    pub session_id: u64,
    pub user_id: u64,
    pub username: String,
    pub access_level: i32,
}

pub async fn connect(database_url: &str) -> Result<MySqlPool> {
    let pool = MySqlPoolOptions::new()
        .max_connections(16)
        .min_connections(1)
        .connect(database_url)
        .await?;

    sqlx::query("SELECT 1").execute(&pool).await?;
    Ok(pool)
}

pub async fn authenticate(
    pool: &MySqlPool,
    username: &str,
    plain_token: &str,
) -> Result<Option<AuthenticatedPlayer>> {
    if username.is_empty() || plain_token.is_empty() {
        return Ok(None);
    }

    let token_hash = hash_token(plain_token);

    let player = sqlx::query_as::<_, AuthenticatedPlayer>(
        r#"
        SELECT
            game_sessions.id AS session_id,
            users.id AS user_id,
            users.username AS username,
            CAST(users.access_level AS SIGNED) AS access_level
        FROM game_sessions
        INNER JOIN users ON users.id = game_sessions.user_id
        WHERE LOWER(users.username) = LOWER(?)
          AND game_sessions.token_hash = ?
          AND game_sessions.expires_at > UTC_TIMESTAMP()
          AND users.is_active = 1
        ORDER BY game_sessions.id DESC
        LIMIT 1
        "#,
    )
    .bind(username)
    .bind(token_hash)
    .fetch_optional(pool)
    .await?;

    if let Some(player) = &player {
        touch_session(pool, player.session_id).await?;
    }

    Ok(player)
}

pub async fn touch_session(pool: &MySqlPool, session_id: u64) -> Result<bool> {
    let result = sqlx::query(
        r#"
        UPDATE game_sessions
        INNER JOIN users ON users.id = game_sessions.user_id
        SET game_sessions.last_seen_at = UTC_TIMESTAMP()
        WHERE game_sessions.id = ?
          AND game_sessions.expires_at > UTC_TIMESTAMP()
          AND users.is_active = 1
        "#,
    )
    .bind(session_id)
    .execute(pool)
    .await?;

    Ok(result.rows_affected() == 1)
}

pub async fn client_variables(pool: &MySqlPool) -> Result<String> {
    let rows = sqlx::query_as::<_, (String, Option<String>)>(
        "SELECT game_settings.key, game_settings.value FROM game_settings",
    )
    .fetch_all(pool)
    .await?;

    let settings: HashMap<String, String> = rows
        .into_iter()
        .map(|(key, value)| (key, value.unwrap_or_default()))
        .collect();

    let values = [
        ("sVersion", setting(&settings, "client_version", "1.0.0")),
        (
            "sAssets",
            setting(&settings, "assets_file", "Assets_20261124.swf"),
        ),
        (
            "gMenu",
            setting(&settings, "game_menu_file", "dynamic-gameMenu-17Jan22.swf"),
        ),
        ("sBook", setting(&settings, "book_file", "")),
        ("sMap", setting(&settings, "map_ui_file", "")),
        ("iMaxBagSlots", setting(&settings, "max_bag_slots", "30")),
        ("iMaxBankSlots", setting(&settings, "max_bank_slots", "40")),
        ("iMaxHouseSlots", setting(&settings, "max_house_slots", "20")),
        ("iMaxFriends", setting(&settings, "max_friends", "50")),
        (
            "iMaxLoadoutSlots",
            setting(&settings, "max_loadout_slots", "5"),
        ),
    ];

    Ok(values
        .iter()
        .map(|(key, value)| format!("{key}={value}"))
        .collect::<Vec<_>>()
        .join(","))
}

fn setting<'a>(settings: &'a HashMap<String, String>, key: &str, fallback: &'a str) -> &'a str {
    settings.get(key).map(String::as_str).unwrap_or(fallback)
}

pub fn hash_token(token: &str) -> String {
    let digest = Sha256::digest(token.as_bytes());
    hex::encode(digest)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn token_hash_is_sha256_hex() {
        assert_eq!(
            hash_token("abc"),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
    }
}
