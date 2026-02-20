#[cfg(test)]
mod tests {
    use axum::{
        body::Body,
        http::{Request, StatusCode}, 
        Router,
    };
    #[allow(unused_imports)]
    use http_body_util::BodyExt; // for collect
    use tower::{Service, ServiceExt};
    use tower_http::trace::TraceLayer; // for `call`, `oneshot`, and `ready`
    use faith_compass_core::{infrastructure::api, logger};
    // use base64::prelude::*;

    #[tokio::test]
    async fn api_advice_request() {
        logger::configure_logger();

        let json_body = "{\"language\":\"ru\", \"id\": \"q_123\", \"question\": \"серая скука и страх и злоба, как от них избавиться\"}";
    
        let mut app = Router::new()
            .nest("/api/v1", api::api().await)
            .layer(TraceLayer::new_for_http())
            .into_service();
    
        let request = Request::builder().uri("/api/v1/advice").body(Body::empty()).unwrap();
        let response = ServiceExt::<Request<Body>>::ready(&mut app)
            .await
            .unwrap()
            .call(request)
            .await
            .unwrap();
        assert_eq!(response.status(), StatusCode::UNAUTHORIZED);
        
        let request = Request::builder()
            .uri("/api/v1/advice")
            .header(api::HEADER_X_API_KEY, "111")
            .body(Body::empty()).unwrap();
        let response = ServiceExt::<Request<Body>>::ready(&mut app)
            .await
            .unwrap()
            .call(request)
            .await
            .unwrap();
        assert_eq!(response.status(), StatusCode::BAD_REQUEST);

        let request = Request::builder()
            .uri("/api/v1/advice")
            .header(api::HEADER_X_API_KEY, "111")
            .header(api::HEADER_X_APP_VERSION, "111")
            .body(Body::empty()).unwrap();
        let response = ServiceExt::<Request<Body>>::ready(&mut app)
            .await
            .unwrap()
            .call(request)
            .await
            .unwrap();
        assert_eq!(response.status(), StatusCode::METHOD_NOT_ALLOWED);

        let request = Request::builder()
            .method("POST")
            .uri("/api/v1/advice")
            .header(api::HEADER_X_API_KEY, "111")
            .header(api::HEADER_X_APP_VERSION, "111")
            .header("Content-Type", "application/json")
            .body(Body::from(json_body)).unwrap();
        let response = ServiceExt::<Request<Body>>::ready(&mut app)
            .await
            .unwrap()
            .call(request)
            .await
            .unwrap();
        // log::debug!("result {:?}", response);
        assert_eq!(response.status(), StatusCode::OK);
    
        // let body = response.into_body().collect().await.unwrap().to_bytes();
        // let s = match str::from_utf8(&body) {
        //     Ok(v) => v,
        //     Err(e) => panic!("Invalid UTF-8 sequence: {}", e),
        // };
        // log::debug!("result {}", s);

    }

    #[tokio::test]
    async fn api_health_request() {
        logger::configure_logger();
    
        let mut app = Router::new()
            .nest("/api/v1", api::api().await)
            .layer(TraceLayer::new_for_http())
            .into_service();
    
        let request = Request::builder().uri("/api/v1/health").body(Body::empty()).unwrap();
        let response = ServiceExt::<Request<Body>>::ready(&mut app)
            .await
            .unwrap()
            .call(request)
            .await
            .unwrap();
        assert_eq!(response.status(), StatusCode::UNAUTHORIZED);
        
        let request = Request::builder()
            .uri("/api/v1/health")
            .header(api::HEADER_X_API_KEY, "111")
            .body(Body::empty()).unwrap();
        let response = ServiceExt::<Request<Body>>::ready(&mut app)
            .await
            .unwrap()
            .call(request)
            .await
            .unwrap();
        assert_eq!(response.status(), StatusCode::BAD_REQUEST);
        
        let request = Request::builder()
            .uri("/api/v1/health")
            .header(api::HEADER_X_API_KEY, "111")
            .header(api::HEADER_X_APP_VERSION, "111")
            .body(Body::empty()).unwrap();
        let response = ServiceExt::<Request<Body>>::ready(&mut app)
            .await
            .unwrap()
            .call(request)
            .await
            .unwrap();
        assert_eq!(response.status(), StatusCode::OK);

        // let body = response.into_body().collect().await.unwrap().to_bytes();
        // let s = match str::from_utf8(&body) {
        //     Ok(v) => v,
        //     Err(e) => panic!("Invalid UTF-8 sequence: {}", e),
        // };
        // log::debug!("result {}", s);

    }
}