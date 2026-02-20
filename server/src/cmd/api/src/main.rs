use axum::Router;
use tokio::net::TcpListener;
use tower_http::trace::TraceLayer;
use faith_compass_core::{infrastructure::api, logger, service::RedisCacheService, entities::{AppState, Config}};
use std::sync::{Arc, Mutex};

#[tokio::main]
async fn main() {
    logger::configure_logger();

    let config = Config::instance();
    let redis_connection_string = format!("redis://:{}@{}:{}", config.redis.password, config.redis.host, config.redis.port);
    let redis_url = std::env::var("REDIS_URL").unwrap_or_else(|_| redis_connection_string);
    let cache_service = Arc::new(RedisCacheService::new(&redis_url).expect("Failed to initialize Redis cache service"));
    
    let app_state = AppState {
        config: Mutex::new(config),
        cache_service: cache_service.clone(),
    };

    let api = Router::new()
        .nest("/api/v1", api::api(app_state.cache_service).await)
        .layer(TraceLayer::new_for_http()); 

    // run our app with hyper, listening globally on port 3000
    let listener = TcpListener::bind("0.0.0.0:3000").await.unwrap();
    axum::serve(listener, api).await.unwrap();
}
