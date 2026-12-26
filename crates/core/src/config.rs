use std::{env, net::SocketAddr};

pub struct Config {
    pub bind: SocketAddr,
    pub database_url: String,
}

impl Config {
    pub fn load() -> Result<Self, Box<dyn std::error::Error>> {
        Ok(Self {
            bind: env::var("WANUSADA_BIND")
                .unwrap_or_else(|_| "127.0.0.1:8080".into())
                .parse()?,
            database_url: env::var("DATABASE_URL")?,
        })
    }
}
