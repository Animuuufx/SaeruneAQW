mod config;
mod database;
mod protocol;
mod server;
mod state;
mod world;

use anyhow::Result;
use axum::{
    extract::State,
    http::StatusCode,
    routing::get,
    Json, Router,
};
use serde::Serialize;
use std::sync::Arc;
use tracing::{error, info};
use tracing_subscriber::EnvFilter;

use crate::{config::Config, state::EmulatorState};

#[derive(Serialize)]
struct HealthResponse {
    status: &'static str,
    service: &'static str,
    language: &'static str,
}

#[tokio::main]
async fn main() -> Result<()> {
    dotenvy::dotenv().ok();

    tracing_subscriber::fmt()
        .with_env_filter(
            EnvFilter::try_from_default_env().unwrap_or_else(|_| EnvFilter::new("info")),
        )
        .with_target(false)
        .init();

    let config = Config::from_env()?;
    let database = database::connect(&config.database_url).await?;
    let state = Arc::new(EmulatorState::new(config.clone(), database));

    info!(
        tcp = %config.tcp_bind,
        http = %config.http_bind,
        zone = %config.zone,
        "Starting Saerune Rust emulator"
    );

    let tcp_state = Arc::clone(&state);
    tokio::spawn(async move {
        if let Err(error) = server::serve(tcp_state).await {
            error!(%error, "TCP emulator stopped");
        }
    });

    let app = Router::new()
        .route("/healthz", get(health))
        .route("/readyz", get(ready))
        .with_state(Arc::clone(&state));

    let listener = tokio::net::TcpListener::bind(config.http_bind).await?;
    info!(address = %listener.local_addr()?, "HTTP health endpoint listening");

    axum::serve(listener, app).await?;
    Ok(())
}

async fn health() -> Json<HealthResponse> {
    Json(HealthResponse {
        status: "ok",
        service: "saerune-emulator",
        language: "rust",
    })
}

async fn ready(State(state): State<Arc<EmulatorState>>) -> (StatusCode, Json<HealthResponse>) {
    let ready = sqlx::query("SELECT 1")
        .execute(state.database())
        .await
        .is_ok();

    let response = HealthResponse {
        status: if ready { "ready" } else { "not_ready" },
        service: "saerune-emulator",
        language: "rust",
    };

    (
        if ready {
            StatusCode::OK
        } else {
            StatusCode::SERVICE_UNAVAILABLE
        },
        Json(response),
    )
}
