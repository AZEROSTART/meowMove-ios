// Services/APIClient.swift — Base HTTP client targeting http://localhost:8080/api/v1

import Foundation



enum APIClientError: Error, LocalizedError {
    case invalidURL
    case noData
    case serverError(Int, String)
    case decodingError(Error)
    case unauthorized
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:                       return "无效的 URL"
        case .noData:                           return "服务器无响应"
        case .serverError(let code, let msg):   return "服务器错误 \(code): \(msg)"
        case .decodingError(let e):             return "数据解析失败: \(e.localizedDescription)"
        case .unauthorized:                     return "登录已失效，请重新登录"
        case .networkError(let e):              return e.localizedDescription
        }
    }
}

var local = false

final class APIClient {
    static let shared = APIClient()

    private var baseURL = "http://localhost:8080/api/v1"
    private let session: URLSession

    /// Set this once at app startup to inject the access token without creating a circular import.
    var tokenProvider: (() -> String?)? = nil

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        session = URLSession(configuration: config)
    }

    // MARK: - Public

    func get<T: Decodable>(_ path: String, requiresAuth: Bool = true) async throws -> T {
        let req = try makeRequest("GET", path: path, body: nil as Data?, requiresAuth: requiresAuth)
        return try await perform(req)
    }

    func post<B: Encodable, T: Decodable>(_ path: String, body: B, requiresAuth: Bool = true) async throws -> T {
        let data = try JSONEncoder().encode(body)
        let req = try makeRequest("POST", path: path, body: data, requiresAuth: requiresAuth)
        return try await perform(req)
    }

    // MARK: - Private

    private func makeRequest<B: DataProtocol>(_ method: String, path: String, body: B?, requiresAuth: Bool) throws -> URLRequest {
        if !local {
            baseURL = "http://192.168.1.14:8080/api/v1"
        }
        
        guard let url = URL(string: baseURL + path) else { throw APIClientError.invalidURL }
        var req = URLRequest(url: url)
        req.httpMethod = method
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if requiresAuth, let token = tokenProvider?() {
            req.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        if let body { req.httpBody = Data(body) }
        return req
    }

    private func perform<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await execute(request)
        guard let http = response as? HTTPURLResponse else { throw APIClientError.noData }

        // 401 时尝试刷新 Token，成功则用新 Token 重试一次
        if http.statusCode == 401, request.value(forHTTPHeaderField: "Authorization") != nil {
            do {
                try await AuthManager.shared.refreshTokens()
                // 用新 Token 重新构造请求
                var retryReq = request
                if let newToken = AuthManager.shared.accessToken {
                    retryReq.setValue("Bearer \(newToken)", forHTTPHeaderField: "Authorization")
                }
                let (retryData, retryResp) = try await execute(retryReq)
                guard let retryHttp = retryResp as? HTTPURLResponse else { throw APIClientError.noData }
                if retryHttp.statusCode == 401 { throw APIClientError.unauthorized }
                return try decodeOrThrow(retryData)
            } catch is APIClientError {
                throw APIClientError.unauthorized
            }
        }

        if http.statusCode == 401 { throw APIClientError.unauthorized }

        guard (200...299).contains(http.statusCode) else {
            let msg = (try? JSONDecoder().decode(APIErrorResponse.self, from: data))?.error ?? "Unknown error"
            throw APIClientError.serverError(http.statusCode, msg)
        }

        return try decodeOrThrow(data)
    }

    private func execute(_ request: URLRequest) async throws -> (Data, URLResponse) {
        do {
            return try await session.data(for: request)
        } catch {
            throw APIClientError.networkError(error)
        }
    }

    private func decodeOrThrow<T: Decodable>(_ data: Data) throws -> T {
        do {
            return try JSONDecoder().decode(T.self, from: data)
        } catch {
            throw APIClientError.decodingError(error)
        }
    }
}
