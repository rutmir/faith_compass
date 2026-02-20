use thiserror::Error;
use async_trait::async_trait;
use redis::{AsyncCommands, Client};
use std::time::{SystemTime, UNIX_EPOCH};

#[derive(Error, Debug)]
pub enum CacheError {
    #[error("Redis error: {0}")]
    RedisError(String),
    #[error("Serialization error: {0}")]
    SerializationError(String),
}

#[async_trait]
pub trait CacheService: Send + Sync {
    async fn add_request(&self, device_id: &str) -> Result<usize, CacheError>;
    async fn get_request_count(&self, device_id: &str) -> Result<usize, CacheError>;
}

pub struct RedisCacheService {
    client: Client,
}

impl RedisCacheService {
    pub fn new(redis_url: &str) -> Result<Self, CacheError> {
        let client = Client::open(redis_url)
            .map_err(|e| CacheError::RedisError(e.to_string()))?;
        Ok(Self { client })
    }

    fn get_six_months_ago_ts() -> u64 {
        let now = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .unwrap()
            .as_secs();
        // 6 months approx: 6 * 30 * 24 * 60 * 60
        now.saturating_sub(6 * 30 * 24 * 60 * 60)
    }

    fn get_now_ts() -> u64 {
        SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .unwrap()
            .as_secs()
    }
}

#[async_trait]
impl CacheService for RedisCacheService {
    async fn add_request(&self, device_id: &str) -> Result<usize, CacheError> {
        let mut conn = self.client.get_multiplexed_async_connection().await
            .map_err(|e| CacheError::RedisError(e.to_string()))?;

        let now = Self::get_now_ts();
        let key = format!("fc_api_req_count:{}", device_id);
        
        // Use a ZSET to store timestamps. 
        // Member is timestamp:nanos to ensure uniqueness (mostly)
        let nanos = SystemTime::now()
            .duration_since(UNIX_EPOCH)
            .unwrap()
            .as_nanos();
        let member = nanos.to_string();

        let _: () = conn.zadd(&key, member, now).await
            .map_err(|e| CacheError::RedisError(e.to_string()))?;

        // Set TTL of 6 months (approx 180 days)
        let _: () = conn.expire(&key, 6 * 30 * 24 * 60 * 60).await
            .map_err(|e| CacheError::RedisError(e.to_string()))?;

        let six_months_ago = Self::get_six_months_ago_ts();

        // Count members with score >= six_months_ago
        let count: usize = conn.zcount(&key, six_months_ago as f64, "+inf").await
            .map_err(|e| CacheError::RedisError(e.to_string()))?;

        Ok(count)
    }

    async fn get_request_count(&self, device_id: &str) -> Result<usize, CacheError> {
        let mut conn = self.client.get_multiplexed_async_connection().await
            .map_err(|e| CacheError::RedisError(e.to_string()))?;

        let key = format!("fc_api_req_count:{}", device_id);
        let six_months_ago = Self::get_six_months_ago_ts();

        // Count members with score >= six_months_ago
        let count: usize = conn.zcount(&key, six_months_ago as f64, "+inf").await
            .map_err(|e| CacheError::RedisError(e.to_string()))?;

        Ok(count)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::sync::Arc;
    use tokio::sync::Mutex;
    use std::collections::HashMap;

    struct MockCacheService {
        requests: Arc<Mutex<HashMap<String, Vec<u64>>>>,
    }

    impl MockCacheService {
        fn new() -> Self {
            Self {
                requests: Arc::new(Mutex::new(HashMap::new())),
            }
        }
    }

    #[async_trait]
    impl CacheService for MockCacheService {
        async fn add_request(&self, device_id: &str) -> Result<usize, CacheError> {
            let mut requests = self.requests.lock().await;
            let now = std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_secs();
            requests.entry(device_id.to_string()).or_default().push(now);
            
            if let Some(timestamps) = requests.get(device_id) {
                let six_months_ago = std::time::SystemTime::now()
                    .duration_since(std::time::UNIX_EPOCH)
                    .unwrap()
                    .as_secs() - (6 * 30 * 24 * 60 * 60);
                
                let count = timestamps.iter()
                    .filter(|&&ts| ts >= six_months_ago)
                    .count();
                Ok(count)
            } else {
                Ok(0)
            }
        }

        async fn get_request_count(&self, device_id: &str) -> Result<usize, CacheError> {
            let requests = self.requests.lock().await;
            if let Some(timestamps) = requests.get(device_id) {
                let six_months_ago = std::time::SystemTime::now()
                    .duration_since(std::time::UNIX_EPOCH)
                    .unwrap()
                    .as_secs() - (6 * 30 * 24 * 60 * 60);
                
                let count = timestamps.iter()
                    .filter(|&&ts| ts >= six_months_ago)
                    .count();
                Ok(count)
            } else {
                Ok(0)
            }
        }
    }

    #[tokio::test]
    async fn test_add_and_get_request_count() {
        let cache = MockCacheService::new();
        let device_id = "test-device-123";

        // Initially 0
        assert_eq!(cache.get_request_count(device_id).await.unwrap(), 0);

        // Add one request
        cache.add_request(device_id).await.unwrap();
        assert_eq!(cache.get_request_count(device_id).await.unwrap(), 1);

        // Add another request
        cache.add_request(device_id).await.unwrap();
        assert_eq!(cache.get_request_count(device_id).await.unwrap(), 2);
    }

    #[tokio::test]
    async fn test_multiple_devices() {
        let cache = MockCacheService::new();
        let device1 = "device-1";
        let device2 = "device-2";

        cache.add_request(device1).await.unwrap();
        cache.add_request(device2).await.unwrap();
        cache.add_request(device2).await.unwrap();

        assert_eq!(cache.get_request_count(device1).await.unwrap(), 1);
        assert_eq!(cache.get_request_count(device2).await.unwrap(), 2);
    }

    #[tokio::test]
    async fn test_six_month_window() {
        let cache = MockCacheService::new();
        let device_id = "test-device-window";

        // Manually inject an old request into the mock
        {
            let mut requests = cache.requests.lock().await;
            let old_ts = std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_secs() - (7 * 30 * 24 * 60 * 60); // 7 months ago
            
            let recent_ts = std::time::SystemTime::now()
                .duration_since(std::time::UNIX_EPOCH)
                .unwrap()
                .as_secs() - (1 * 30 * 24 * 60 * 60); // 1 month ago

            requests.insert(device_id.to_string(), vec![old_ts, recent_ts]);
        }

        // Should only count the 1 month old request
        assert_eq!(cache.get_request_count(device_id).await.unwrap(), 1);
    }
}
