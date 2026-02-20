use serde::Serialize;


#[derive(Debug, Serialize)]
pub struct AppVersionInfo {
    pub android: Option<String>,
    pub ios: Option<String>,
}

impl Clone for AppVersionInfo {
    fn clone(&self) -> Self {
        AppVersionInfo {
            android: self.android.clone(),
            ios: self.ios.clone(),
        }
    }
}

#[derive(Debug, Serialize)]
pub struct HelthCheckResponse {
    #[serde(rename = "adviceCount")]
    pub advice_count: usize,

    #[serde(rename = "lastAppVersion", skip_serializing_if = "Option::is_none")]
    pub last_app_version: Option<AppVersionInfo>,
}