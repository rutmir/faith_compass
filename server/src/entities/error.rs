#[derive(thiserror::Error, Debug)]
pub enum AppError {
    // #[error("SerDe error {0:?}")]              SerDeError(String),
    #[error("serde: {0}")]                     Serde(#[from] serde_json::Error),
    // #[error("Platform not supported")]         PlatformNotSupported,
    #[error("IO error: {0:?}")]                IOError(#[from] std::io::Error),
    #[error("Figment error: {0:?}")]           FigmentError(#[from] figment::Error),
    #[error("Set logger error: {0:?}")]        SetLoggerError(#[from] log::SetLoggerError),
    #[error("Unknown error")]                  Unknown,
    // #[error("Not found")]                      NotFound,
    #[error("Argument error")]                 ArgumentError, 
    #[error(transparent)]                      ToStrError(#[from] axum::http::header::ToStrError),
    #[error("http: {0}")]                      Http(#[from] reqwest::Error),
    #[error("gemini: {0:?}")]                  Gemini(#[from] gemini_rs::Error),
}
