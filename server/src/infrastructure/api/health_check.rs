use axum::extract::State;
use axum::http::HeaderMap;

use super::common::{ApiError, ApiResult};
use super::api_state::ApiState;
use super::common::{HelthCheckResponse, AppVersionInfo};
use super::HEADER_X_DEVICE_ID;

pub async fn health_check<'a>(State(state): State<ApiState>, headers: HeaderMap) -> Result<ApiResult<HelthCheckResponse>, ApiError<'a>> {
    log::debug!("--> in the health_check");

    // Extract device_id from headers
    let device_id = headers.get(HEADER_X_DEVICE_ID)
        .and_then(|v| v.to_str().ok())
        .ok_or_else(|| ApiError::BadRequest("Missing x-device-id header".to_string(), None))?;

    let count = state.cache_service.get_request_count(device_id).await.map_err(|e| {
        log::error!("Cache service error: {:?}", e);
        ApiError::InternalServerError("Failed to update request cache".to_string(), None)
    })?;

    let deployed_app_version = state.config.lock().unwrap().app_config.deployed_app_version.clone();

    Ok(ApiResult::JsonData(HelthCheckResponse{
        advice_count: count, 
        last_app_version: Some(AppVersionInfo { 
            android: deployed_app_version.android, 
            ios: deployed_app_version.ios,
        }) }))
}