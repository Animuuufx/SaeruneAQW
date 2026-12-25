use std::collections::HashMap;
use tokio::sync::RwLock;

#[derive(Default)]
pub struct WorldState {
    online_players: RwLock<HashMap<u64, String>>,
}

impl WorldState {
    pub async fn register(&self, user_id: u64, username: String) {
        self.online_players.write().await.insert(user_id, username);
    }

    pub async fn unregister(&self, user_id: u64) {
        self.online_players.write().await.remove(&user_id);
    }

    pub async fn online_count(&self) -> usize {
        self.online_players.read().await.len()
    }

    pub async fn usernames(&self) -> Vec<String> {
        self.online_players.read().await.values().cloned().collect()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn tracks_players_without_duplicate_user_ids() {
        let world = WorldState::default();
        world.register(10, "first".to_owned()).await;
        world.register(10, "renamed".to_owned()).await;

        assert_eq!(world.online_count().await, 1);
        assert_eq!(world.usernames().await, vec!["renamed".to_owned()]);

        world.unregister(10).await;
        assert_eq!(world.online_count().await, 0);
    }
}
