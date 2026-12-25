use anyhow::{Context, Result, anyhow};
use std::{env, net::SocketAddr};

#[derive(Clone, Debug)]
pub struct Config {
    pub database_url: String,
    pub tcp_bind: SocketAddr,
    pub http_bind: SocketAddr,
    pub zone: String,
    pub extension: String,
    pub client_token: String,
    pub api_version: String,
    pub flash_policy_domain: String,
    pub max_frame_bytes: usize,
}

impl Config {
    pub fn from_env() -> Result<Self> {
        let database_url = env::var("DATABASE_URL")
            .context("DATABASE_URL is required; copy .env.example to .env and configure it")?;

        let tcp_bind = parse_socket_addr("EMU_TCP_BIND", "0.0.0.0:5588")?;
        let http_bind = parse_socket_addr("EMU_HTTP_BIND", "127.0.0.1:8081")?;
        let max_frame_bytes = env::var("EMU_MAX_FRAME_BYTES")
            .unwrap_or_else(|_| "1048576".to_owned())
            .parse::<usize>()
            .context("EMU_MAX_FRAME_BYTES must be a positive integer")?;

        if !(1024..=16 * 1024 * 1024).contains(&max_frame_bytes) {
            return Err(anyhow!(
                "EMU_MAX_FRAME_BYTES must be between 1024 and 16777216"
            ));
        }

        Ok(Self {
            database_url,
            tcp_bind,
            http_bind,
            zone: env::var("SFS_ZONE").unwrap_or_else(|_| "zone_master".to_owned()),
            extension: env::var("SFS_EXTENSION").unwrap_or_else(|_| "zm".to_owned()),
            client_token: env::var("SFS_CLIENT_TOKEN")
                .unwrap_or_else(|_| "SPIDER#0001".to_owned()),
            api_version: env::var("SFS_API_VERSION").unwrap_or_else(|_| "166".to_owned()),
            flash_policy_domain: env::var("FLASH_POLICY_DOMAIN")
                .unwrap_or_else(|_| "*".to_owned()),
            max_frame_bytes,
        })
    }
}

fn parse_socket_addr(name: &str, default: &str) -> Result<SocketAddr> {
    env::var(name)
        .unwrap_or_else(|_| default.to_owned())
        .parse::<SocketAddr>()
        .with_context(|| format!("{name} must be an IP:PORT socket address"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn rejects_non_socket_bind_values() {
        assert!("not-an-address".parse::<SocketAddr>().is_err());
    }
}
