import Foundation

struct WikipediaService {
    func searchArticle(query: String, language: String = "ja") async -> WikipediaArticle? {
        let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? ""
        let urlString = "https://\(language).wikipedia.org/api/rest_v1/page/summary/\(encodedQuery)"
        
        guard let url = URL(string: urlString) else { return nil }
        
        do {
            let (data, _) = try await URLSession.shared.data(from: url)
            let decoder = JSONDecoder()
            decoder.keyDecodingStrategy = .convertFromSnakeCase
            let article = try decoder.decode(WikipediaArticle.self, from: data)
            return article
        } catch {
            print("Wikipedia API error: \(error)")
            return nil
        }
    }
    
    func getMultilingualArticle(title: String, sourceLang: String, targetLang: String) async -> WikipediaArticle? {
        // Get the original article
        guard let sourceArticle = await searchArticle(query: title, language: sourceLang) else {
            return nil
        }
        
        // If same language, return original
        if sourceLang == targetLang {
            return sourceArticle
        }
        
        // Get equivalent article in target language
        let searchUrl = "https://\(targetLang).wikipedia.org/w/api.php?action=query&titles=\(title.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")&prop=langlinks&lllang=\(sourceLang)&format=json"
        
        guard let url = URL(string: searchUrl),
              let (data, _) = try? await URLSession.shared.data(from: url),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let query = json["query"] as? [String: Any],
              let pages = query["pages"] as? [String: Any],
              let firstPage = pages.values.first as? [String: Any],
              let langlinks = firstPage["langlinks"] as? [[String: Any]],
              let targetLink = langlinks.first(where: { $0["lang"] as? String == targetLang }),
              let targetTitle = targetLink["title"] as? String else {
            return searchArticle(query: title, language: targetLang)
        }
        
        return await searchArticle(query: targetTitle, language: targetLang)
    }
}
