mod config;
mod db;
pub mod identity;
pub mod organization;
pub mod territory;
mod ui;

use axum::{extract::State, http::StatusCode, routing::get, Router};
use sqlx::PgPool;

async fn ready(State(pool): State<PgPool>) -> StatusCode {
    match sqlx::query("SELECT 1").execute(&pool).await {
        Ok(_) => StatusCode::OK,
        Err(_) => StatusCode::SERVICE_UNAVAILABLE,
    }
}

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error>> {
    let config = config::Config::load().map_err(|_| "Invalid or missing configuration")?;
    let pool = db::connect(&config.database_url)
        .await
        .map_err(|_| "Database connection failed")?;
    sqlx::migrate!()
        .run(&pool)
        .await
        .map_err(|_| "Database migration failed")?;
    let app = Router::new()
        .route("/", get(ui::home))
        .route("/static/app.css", get(ui::css))
        .route("/health", get(|| async { "ok" }))
        .route("/ready", get(ready))
        .with_state(pool);
    let listener = tokio::net::TcpListener::bind(config.bind).await?;
    println!("WANUSADA Core listening on {}", config.bind);
    axum::serve(listener, app).await?;
    Ok(())
}
