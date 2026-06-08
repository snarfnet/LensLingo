import Foundation

struct Translator {
    
    func detectLanguage(_ text: String) -> String {
        // Simple heuristic detection
        let japanesePattern = "[\\u3040-\\u309F\\u30A0-\\u30FF]"
        let koreanPattern = "[\\uAC00-\\uD7AF]"
        let chinesePattern = "[\\u4E00-\\u9FFF]"
        
        let textCount = text.count
        
        if text.range(of: japanesePattern, options: .regularExpression) != nil {
            return "ja"
        } else if text.range(of: koreanPattern, options: .regularExpression) != nil {
            return "ko"
        } else if text.range(of: chinesePattern, options: .regularExpression) != nil {
            return "zh"
        } else {
            return "en"
        }
    }
    
    func translate(_ text: String, from sourceLang: String, to targetLang: String) async -> String {
        // For a production app, use a proper translation API
        // For now, use Wikipedia's approach: look up article in target language
        
        guard let wikiService = WikipediaService() as WikipediaService? else {
            return "[Translation: \(text)]"
        }
        
        // Try to get article in target language
        if let article = await wikiService.getMultilingualArticle(
            title: text,
            sourceLang: sourceLang,
            targetLang: targetLang
        ) {
            return article.extract
        }
        
        // Fallback
        return "[Translation service not configured for \(sourceLang) → \(targetLang)]"
    }
}
