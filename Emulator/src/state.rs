use crate::{config::Config, world::WorldState};
use sqlx::MySqlPool;

pub struct EmulatorState {
    pub config: Config,
    pub database: MySqlPool,
    pub world: WorldState,
}

impl EmulatorState {
    pub fn new(config: Config, database: MySqlPool) -> Self {
        Self {
            config,
            database,
            world: WorldState::default(),
        }
    }

    pub fn database(&self) -> &MySqlPool {
        &self.database
    }
}
