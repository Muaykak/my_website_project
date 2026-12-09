use axum::{extract::State, routing::get, Json, Router};
use serde_json::{json, Value};
use sqlx::{
    postgres::{PgConnectOptions, PgPoolOptions},
    PgPool,
};
use std::{env, net::SocketAddr};
use tower_http::{cors::CorsLayer, trace::TraceLayer};
use tracing_subscriber::{layer::SubscriberExt, util::SubscriberInitExt};

#[derive(Clone)]
struct AppState {
    db: PgPool,
    redis_client: redis::Client,
}

#[tokio::main]
async fn main() {
    tracing_subscriber::registry()
        .with(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "info,tower_http=debug".into()),
        )
        .with(tracing_subscriber::fmt::layer())
        .init();

    let db_host = env::var("DATABASE_HOST").unwrap_or_else(|_| "database".to_string());
    let db_port: u16 = env::var("DATABASE_PORT")
        .unwrap_or_else(|_| "5432".to_string())
        .trim()
        .parse()
        .expect("DATABASE_PORT must be a valid port number");
    let db_user = env::var("DATABASE_USER").expect("DATABASE_USER must be set");
    let db_password = env::var("DATABASE_PASSWORD").expect("DATABASE_PASSWORD must be set");
    let db_name = env::var("DATABASE_DB").expect("DATABASE_DB must be set");

    let redis_url = env::var("REDIS_URL").expect("REDIS_URL must be set");
    let port: u16 = env::var("PORT")
        .unwrap_or_else(|_| "3000".to_string())
        .trim()
        .parse()
        .expect("PORT must be a valid u16");

    tracing::info!(
        "Connecting to PostgreSQL at {}:{} (db: {})...",
        db_host,
        db_port,
        db_name
    );

    let connect_options = PgConnectOptions::new()
        .host(&db_host)
        .port(db_port)
        .username(&db_user)
        .password(&db_password)
        .database(&db_name);

    let db = PgPoolOptions::new()
        .max_connections(10)
        .connect_with(connect_options)
        .await
        .expect("Failed to connect to PostgreSQL");

    tracing::info!("Connecting to Redis...");
    let redis_client = redis::Client::open(redis_url).expect("Invalid Redis URL");

    let state = AppState { db, redis_client };

    let app = Router::new()
        .route("/health", get(health_check))
        .route("/api/health", get(health_check))
        .layer(TraceLayer::new_for_http())
        .layer(CorsLayer::permissive())
        .with_state(state);

    let addr = SocketAddr::from(([0, 0, 0, 0], port));
    tracing::info!("Axum server listening on {}", addr);

    let listener = tokio::net::TcpListener::bind(addr).await.unwrap();
    axum::serve(listener, app).await.unwrap();
}

async fn health_check(State(state): State<AppState>) -> Json<Value> {
    let db_ok = sqlx::query("SELECT 1").execute(&state.db).await.is_ok();
    let redis_ok = state.redis_client.get_multiplexed_async_connection().await.is_ok();

    Json(json!({
        "status": "ok",
        "database_connected": db_ok,
        "redis_connected": redis_ok
    }))
}
