use std::{env, sync::LazyLock};
use figment::{Figment, providers::{Format, Toml, Json, Env}};
use log::LevelFilter;
use serde::Deserialize;
use crate::pkg::figment_string;

#[derive(Deserialize, Debug)]
pub struct Redis {
    pub host: String,
    #[serde(deserialize_with = "figment_string::deserialize_as_string")]
    pub password: String,
    #[serde(deserialize_with = "figment_string::deserialize_as_string")]
    pub port: String,
}

impl Clone for Redis
{
    fn clone(&self) -> Self {
        Redis {
            host: self.host.clone(),
            password: self.password.clone(),
            port: self.port.clone(),
        }
    }
}

#[derive(Deserialize, Debug)]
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

#[derive(Deserialize, Debug)]
pub struct Config {
    pub version: String,
    pub log_level: Option<LevelFilter>,
    pub log_file: Option<String>,
    pub redis: Redis,
    pub deployed_app_version: AppVersionInfo,
}

impl Clone for Config
{
    fn clone(&self) -> Self {
        Config {
            version: self.version.clone(),
            log_level: self.log_level.clone(),
            log_file: self.log_file.clone(),
            redis: self.redis.clone(),
            deployed_app_version: self.deployed_app_version.clone(),
        }
    }
}

impl Default for Config {
    fn default() -> Self {
        let file_env = env::var("ENV").ok();
        let file_name = match file_env {
            Some(file_sufix) => format!("app_config.{}", file_sufix),
            None => "app_config".to_string(),
        };
        let figment = Figment::new()
        .merge(Toml::file(format!("{}.toml", file_name)))
        .merge(Env::prefixed("APP_").split("_"))
        .join(Json::file(format!("{}.json", file_name)));
        
        match figment.extract() {
            Ok(config) => config,
            Err(e) => {
                log::error!("{}", e);
                panic!("{}", e);
            }
        }
    }
}

impl Config {
    pub fn instance() -> Config {
        static STATIC_INSTANCE: LazyLock<Config> = LazyLock::new(Config::default);
        STATIC_INSTANCE.clone()
    }
}
