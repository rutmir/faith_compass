use axum::{response::{IntoResponse, Response, Json}};
use serde::Serialize;
use super::api_error::ErrorResponse;

const API_VERSION:&'static str = "0.1";

#[derive(Debug, Serialize)]
pub struct ApiResponse <'a, T> where
T: Serialize {
    #[serde(rename = "apiVersion")]
    pub api_version: &'static str,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub error: Option<ErrorResponse<'a>>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub data: Option<T>,
    #[serde(rename = "adviceCount", skip_serializing_if = "Option::is_none")]
    pub advice_count: Option<usize>,
}

impl<'a, T> ApiResponse <'a, T> where
T: Serialize {
    pub fn new(data: Option<T>, advice_count: Option<usize>) -> Self {
        Self {api_version: API_VERSION, data: data, error: None, advice_count: advice_count}
    }

    pub fn new_error(error: Option<ErrorResponse<'a>>) -> Self {
        Self {api_version: API_VERSION, data: None, error: error, advice_count: None}
    }
}

impl<'a, T> IntoResponse for ApiResponse<'a, T> where
T: Serialize{
    fn into_response(self) -> Response {
        Json(self).into_response()
    }
}
