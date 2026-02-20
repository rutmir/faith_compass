use std::sync::{Arc, Mutex};

use crate::service::CacheService;

use super::config::Config;

pub struct AppState {
    pub config: Mutex<Config>,
    pub cache_service: Arc<dyn CacheService>,
}


