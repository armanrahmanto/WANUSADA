use askama::Template;
use axum::{http::StatusCode, response::Html};

#[derive(Template)]
#[template(path = "home.html")]
struct Home {
    version: &'static str,
}

pub async fn home() -> Result<Html<String>, StatusCode> {
    Home {
        version: env!("CARGO_PKG_VERSION"),
    }
    .render()
    .map(Html)
    .map_err(|_| StatusCode::INTERNAL_SERVER_ERROR)
}

pub async fn css() -> ([(&'static str, &'static str); 1], &'static str) {
    (
        [("content-type", "text/css; charset=utf-8")],
        include_str!("../static/app.css"),
    )
}
