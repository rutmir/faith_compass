#[cfg(test)]
mod tests {
    use faith_compass_core::{entities::Language, logger, service::GeminiService};

    #[tokio::test]
    async fn gemini_test() {
        logger::configure_logger(); 

        let gemini = GeminiService::instance();
        let advice = gemini.get_advice(Language::Russian, "серая скука и страх и злоба, как от них избавиться", "q_123").await;
        log::debug!("{:?}", advice);

        assert!(advice.is_ok());
    }
}