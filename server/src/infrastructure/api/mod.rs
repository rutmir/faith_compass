mod common;
mod requests;
mod api_state;
pub mod api_config;
pub mod generate_advice;
pub mod health_check;

use std::{convert::Infallible};
use axum::{extract::{Request, State}, middleware::from_fn, response::{IntoResponse, Response}, routing::{get, post}};
use axum::{Router, middleware::{from_fn_with_state, Next}};
use tower::ServiceBuilder;

use common::ApiError;
use generate_advice::generate_advice;
use health_check::health_check;
use api_state::ApiState;
use crate::{entities::AppError, infrastructure::api::api_config::ApiConfig, service::CacheService};
use std::sync::Arc;

pub const HEADER_X_API_KEY: &'static str = "x-api-key";
pub const HEADER_X_APP_VERSION: &'static str = "x-app-version";
pub const HEADER_X_DEVICE_ID: &'static str = "x-device-id";

fn get_auth_header_value(req: &Request) -> Result<&str, AppError> {
    for (key, value) in req.headers().iter() {
        let header_name = key.as_str(); 

        if  header_name == HEADER_X_API_KEY {
            let out =  value.to_str()?;
            return Ok(out);
        }
    }

    Err(AppError::ArgumentError)
}

fn get_app_value_header(req: &Request) -> Result<&str, AppError> {
    for (key, value) in req.headers().iter() {
        let header_name = key.as_str(); 

        if  header_name == HEADER_X_APP_VERSION {
            let out =  value.to_str()?;
            return Ok(out);
        }
    }

    Err(AppError::ArgumentError)
}

async fn auth_middleware(State(state): State<ApiState>, req: Request, next: Next) -> Result<Response, Infallible> {
    match get_auth_header_value(&req){
        Ok(key) => {
            if state.config.lock().unwrap().api_keys.contains(&key.to_string()) {
                return Ok(next.run(req).await);
            }
            
            return Ok(ApiError::Unauthorized.into_response());
        },
        Err(_) => {
            return Ok(ApiError::Unauthorized.into_response());
        },
    }
}

async fn app_version_middleware(req: Request, next: Next) -> Result<Response, Infallible> {
    match get_app_value_header(&req){
        Ok(_) => {
            return Ok(next.run(req).await);
        },
        Err(_) => {
            return Ok(ApiError::BadRequest("APP version parameter required".to_string(), None).into_response());
        },
    }
}

pub async fn api(cache_service: Arc<dyn CacheService>) -> Router {
    let state =  ApiState::new(ApiConfig::instance(), cache_service).await;
    
    let router = Router::new()
        .route(
            "/health", 
            get(health_check))
        .route(
            "/advice", 
            post(generate_advice))
        .layer(
            ServiceBuilder::new().layer(from_fn(app_version_middleware))
        )
        .layer(
            ServiceBuilder::new().layer(from_fn_with_state(state.clone(), auth_middleware))
        )
        .with_state(state); 

    router
}
