import Foundation

enum AppConfig {
    static let base = "https://ketong-village.app.workbuddy.host"
    static let shareCode = "COOX75LXAY"
    static let home = base + "/?sharecode=" + shareCode
    static let privacy = base + "/privacy.html?sharecode=" + shareCode
}

enum Net {
    static func request(method: String, path: String, token: String? = nil,
                        body: [String: Any]? = nil, completion: @escaping (Result<[String: Any], Error>) -> Void) {
        guard let url = URL(string: AppConfig.base + path) else {
            completion(.failure(NSError(domain: "URL", code: -1, userInfo: nil))); return
        }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.timeoutInterval = 15
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let token = token, !token.isEmpty {
            req.setValue("Bearer " + token, forHTTPHeaderField: "Authorization")
        }
        if let body = body {
            req.httpBody = try? JSONSerialization.data(withJSONObject: body)
        }
        URLSession.shared.dataTask(with: req) { data, _, error in
            if let e = error { completion(.failure(e)); return }
            guard let data = data,
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
                completion(.failure(NSError(domain: "JSON", code: -2, userInfo: nil))); return
            }
            completion(.success(obj))
        }.resume()
    }
}
