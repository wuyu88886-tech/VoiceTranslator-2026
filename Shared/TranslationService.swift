import Foundation

final class TranslationService {
    static let shared = TranslationService()
    
    // 替换成你的翻译接口地址
    private let apiURL = URL(string: "https://your-api.com/translate")!
    // 替换成你的接口密钥
    private let apiKey = "YOUR_API_KEY"
    
    private init() {}
    
    func translate(
        text: String,
        from sourceLang: String = "zh-CN",
        to targetLang: String,
        completion: @escaping (Result<String, Error>) -> Void
    ) {
        var request = URLRequest(url: apiURL)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let body: [String: Any] = [
            "source_text": text,
            "source_language": sourceLang,
            "target_language": targetLang,
            "prefer_spoken": true
        ]
        
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        URLSession.shared.dataTask(with: request) { data, _, error in
            if let error = error {
                DispatchQueue.main.async { completion(.failure(error)) }
                return
            }
            
            guard let data = data,
                  let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let translated = json["translated_text"] as? String else {
                DispatchQueue.main.async {
                    completion(.failure(NSError(domain: "Translation", code: -1, userInfo: nil)))
                }
                return
            }
            
            DispatchQueue.main.async {
                completion(.success(translated))
            }
        }.resume()
    }
}
