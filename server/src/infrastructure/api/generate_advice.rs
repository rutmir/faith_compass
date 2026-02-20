use axum::extract::State;
use axum::http::HeaderMap;
use reqwest::StatusCode;

use crate::service::GeminiService;
use super::common::{ApiError, ApiResult, ApiResponse};
use super::requests::QuestionRequest;
use super::api_state::ApiState;
use crate::entities::{Advice, AppError};
use super::HEADER_X_DEVICE_ID;

fn handle_http_error<'a>(error: reqwest::Error) -> ApiError<'a> {
    let status = error.status();
    if status.is_none() {
        return ApiError::BadRequest(error.to_string(), None);
    }

    match status.unwrap() {
        StatusCode::SERVICE_UNAVAILABLE => ApiError::ServiceUnavailable,
        StatusCode::TOO_MANY_REQUESTS => ApiError::TooManyRequests,
        _ => ApiError::BadRequest(error.to_string(), None),
    }
}

pub async fn generate_advice<'a>(State(state): State<ApiState>, headers: HeaderMap, data: QuestionRequest) -> Result<ApiResult<ApiResponse<'a, Advice>>, ApiError<'a>> {
    log::debug!("--> in the generate_advice:{:?}", data);

    // Extract device_id from headers
    let device_id = headers.get(HEADER_X_DEVICE_ID)
        .and_then(|v| v.to_str().ok())
        .ok_or_else(|| ApiError::BadRequest("Missing x-device-id header".to_string(), None))?;

    // Log the current request count for the device
    if let Ok(count) = state.cache_service.get_request_count(device_id).await {
        log::info!("Device {} request count: {}", device_id, count);
    }

    let gemini = GeminiService::instance();
    // let advice = gemini.get_advice(data.language, &data.question).await.map_err(|e| {
    //     log::error!("Gemini service error: {:?}", e);
    //     ApiError::InternalServerError("Failed to get advice from Gemini service".to_string(), None)
    // })?;

    match gemini.get_advice(data.language, &data.question, &data.id).await {
        Ok(advice) => {
            log::debug!("--> {:?}", advice);
            
            // Call cache_service to track the request
            let count = match  state.cache_service.add_request(device_id).await {
                Ok(count) => Some(count),
                Err(err) => {
                    log::error!("Gemini service error: {}", err);
                    // TODO: send error report to Support server

                    None
                },
            };

            return Ok(ApiResult::JsonData(ApiResponse::<Advice>::new(Some(advice), count)));
        },
        Err(e) => {
            log::error!("Gemini service error: {:?}", e);

            let error = match e {
                AppError::Http(er) => handle_http_error(er),
                AppError::Gemini(er)=> {
                    match er {
                        gemini_rs::Error::Http(err) => handle_http_error(err),
                        gemini_rs::Error::Serde(_) => ApiError::InternalServerError("Failed (1) to get advice from Gemini service".to_string(), None),
                        gemini_rs::Error::Gemini(error_detail) => {
                            match error_detail.code {
                                503 => ApiError::ServiceUnavailable,
                                429 => ApiError::TooManyRequests,
                                _ => ApiError::BadRequest(error_detail.message, None),
                            } 
                        // _ => {
                        //     ApiError::InternalServerError("Failed (1) to get advice from Gemini service".to_string(), None)
                        // } 
                        },
                    }
                },
                _ => ApiError::InternalServerError("Failed (2) to get advice from Gemini service".to_string(), None)
            };
            
            Err(error)
        },
    }    
} 