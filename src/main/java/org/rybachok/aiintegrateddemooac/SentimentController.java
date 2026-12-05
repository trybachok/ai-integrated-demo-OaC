package org.rybachok.aiintegrateddemooac;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
class SentimentController {

    @GetMapping("/api/sentiment")
    SentimentResponse sentiment(@RequestParam String text) {
        String sentiment = "hello".equalsIgnoreCase(text.strip()) ? "positive" : "neutral";
        return new SentimentResponse(sentiment);
    }

    record SentimentResponse(String sentiment) {
    }
}
