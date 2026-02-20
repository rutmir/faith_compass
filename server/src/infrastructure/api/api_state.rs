use std::sync::{Arc, Mutex};
use crate::infrastructure::api::api_config::ApiConfig;
use crate::service::CacheService;

pub struct ApiState {
    pub config: Arc<Mutex<ApiConfig>>,
    pub cache_service: Arc<dyn CacheService>,
}

impl ApiState {
    pub async fn new(config: ApiConfig, cache_service: Arc<dyn CacheService>) -> Self {
        Self{ 
            config: Arc::new(Mutex::new(config)),
            cache_service,
        }
    }
}

impl Clone for ApiState
{
    fn clone(&self) -> Self {
        ApiState {
            config: self.config.clone(),
            cache_service: self.cache_service.clone(),
        }
    }
}
