use axum::{response::{IntoResponse, Response},  http::StatusCode, Json};
use serde::Serialize;

pub enum ApiResult<T> where
T: Serialize {
    OK,
    Created,
    JsonData(T),
}

impl<T> IntoResponse for ApiResult<T> where
T: Serialize {
    fn into_response(self) -> Response {
        match self {
            Self::OK => (StatusCode::OK).into_response(),
            Self::Created => (StatusCode::CREATED).into_response(),
            Self::JsonData(data) => (StatusCode::OK, Json(data)).into_response(),
        }
    }
}
