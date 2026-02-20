use chrono::{DateTime, Utc};
use serde::Serialize;

#[derive(Debug, Serialize)]
#[serde(rename_all = "camelCase")]
pub struct Advice {
    pub id: String,
    pub language: super::Language,
    pub content: String,
    pub question_id: String,
    pub generation_time_ms: i64,
    #[serde(with = "chrono::serde::ts_milliseconds")]
    pub created_at: DateTime<Utc>,
    pub theologically_reviewed: bool,
}