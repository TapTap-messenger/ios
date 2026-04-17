//
//  NetworkService.swift
//
//  Created by cqlm2 on 11/06/25.
//

import Foundation
import Combine
import UIKit

/// Centralized network service handling all API requests
final class NetworkService: NetworkServiceProtocol {
    static let shared = NetworkService()
    private let session: URLSession
    private let boundary = "----WebKitFormBoundary7MA4YWxkTrZu0gW"
    
    init(configuration: URLSessionConfiguration = .default ) {
        session = URLSession(configuration: configuration)
        
    }
    
    // MARK: - Request Builder
    
    func buildRequest(
        endpoint: APIEndpoint,
        method: HTTPMethod,
        parameters: requestParameters? = nil,
        urlAppendData: urlAppendData? = nil,
        headers: [String: String]? = nil
    ) throws -> URLRequest {
        var urlString = endpoint.apiURL + endpoint.path
        
        // Handle GET parameters
        if method == .get, let params = parameters {
            urlString += buildURLWithQuery(parameters: params)
        }
        
        if let idApend = urlAppendData {
            urlString += "/\(idApend)"
        }
        
        
        guard let url = URL(string: urlString) else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(
            url: url,
            cachePolicy: .useProtocolCachePolicy,
            timeoutInterval: 300
        )
        request.httpMethod = method.rawValue
        // Set common headers
        var allHeaders = defaultHeaders(isMultipart: endpoint.isMultipart)
        headers?.forEach { allHeaders[$0.key] = $0.value }
        allHeaders.forEach { request.setValue($0.value, forHTTPHeaderField: $0.key) }
        
        
        
        
        #if DEBUG
        print("url -----", urlString)
        print("parameters -----", parameters as Any)
        print("urlAppendID -----", urlAppendData as Any)
        #endif
        
        // Set request body for non-GET methods
        if method != .get {
            if endpoint.isMultipart, let parameters = parameters {
                request.httpBody = buildMultipartBody(parameters: parameters)
            } else if let rawData = parameters?["rawBody"] as? Data {
                // Directly send raw Data (already JSON, text, etc.)
                request.httpBody = rawData
            } else if let rawString = parameters?["rawBody"] as? String {
                // Convert raw JSON string to Data
                request.httpBody = rawString.data(using: .utf8)
            } else if let parameters = parameters {
                // Default JSON encoding
                request.httpBody = try? JSONSerialization.data(withJSONObject: parameters)
            }
        }
        
        return request
    }
    
    // MARK: - Helpers
    
    private func defaultHeaders(isMultipart: Bool) -> [String: String] {
        var headers = [
            "Accept": "application/json",
            "Content-Type": isMultipart
            ? "multipart/form-data; boundary=\(boundary)"
            : "application/json",
            "securitykey": securitykey
        ]
        
        
        if let authToken = Store.authKey, !authToken.isEmpty {
            headers["authorization"] = "Bearer \(authToken)"
        }
        
        #if DEBUG
        print("headers", headers)
        #endif
        
        return headers
    }
    
    private func buildURLWithQuery(parameters: [String: Any]) -> String {
        var urlString = ""
        let queryString = parameters.map { "\($0.key)=\($0.value)" }.joined(separator: "&")
        
        if !parameters.isEmpty {
            urlString += "?" + queryString
        }
        
        return urlString
    }
    
    private func buildMultipartBody(parameters: requestParameters) -> Data {
        var body = Data()
        
        for (key, value) in parameters {
            if let imageInfo = value as? ImageData {
                appendImageData(&body, key: key, imageInfo: imageInfo)
            } else if let images = value as? [ImageData] {
                images.forEach { appendImageData(&body, key: key, imageInfo: $0) }
            } else {
                appendFormField(&body, key: key, value: "\(value)")
            }
        }
        
        body.append("--\(boundary)--\r\n")
        return body
    }
    
    private func appendFormField(_ body: inout Data, key: String, value: String) {
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
        body.append("\(value)\r\n")
    }
    
    private func appendImageData(_ body: inout Data, key: String, imageInfo: ImageData) {
        body.append("--\(boundary)\r\n")
        body.append("Content-Disposition: form-data; name=\"\(key)\"; filename=\"\(imageInfo.fileName)\"\r\n")
        body.append("Content-Type: \(imageInfo.mimeType)\r\n\r\n")
        body.append(imageInfo.data)
        body.append("\r\n")
    }
    
    // MARK: - Request Execution
    
    func request<T: Decodable>(endpoint: APIEndpoint, method: HTTPMethod = .get, parameters: requestParameters? = nil, urlAppendData: urlAppendData? = nil, headers: [String: String]? = nil) -> AnyPublisher<T, NetworkError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(.sessionExpired))
                return
            }
            
            // Check network connectivity
            guard Reachability.isConnectedToNetwork() else {
                promise(.failure(.noInternetConnection))
                return
            }
            
            // Build and validate request
            let request: URLRequest
            do {
                request = try self.buildRequest(
                    endpoint: endpoint,
                    method: method,
                    parameters: parameters,
                    urlAppendData: urlAppendData,
                    headers: headers
                )
            } catch {
                promise(.failure(error as? NetworkError ?? .requestBuildFailed))
                return
            }
            
            
            // Execute request
            self.session.dataTask(with: request) { [weak self] data, response, error in
                DispatchQueue.main.async { [weak self] in
                    guard let self = self else { return }
                    // Handle errors
                    if let error = error {
                        promise(.failure(.networkError(error.localizedDescription)))
                        return
                    }
                    
                    guard let httpResponse = response as? HTTPURLResponse else {
                        promise(.failure(.invalidResponse))
                        return
                    }
                    
                    guard let data = data else {
                        promise(.failure(.noData))
                        return
                    }
                    
                    if let newToken = httpResponse.value(forHTTPHeaderField: "X-New-Access-Token"), !newToken.isEmpty  {
                        Store.authKey = newToken
                        print("New Access Token:", newToken)
                    }
                   // print("NetworkServices---",(endpoint.path), String(data: data, encoding: .utf8) ?? "")
                    // Handle status codes
                    let responseCode = parseErrorCode(from: data) ?? httpResponse.statusCode
                    
                    switch responseCode {
                    case 200...299 :
                        do {
                            let decoded = try JSONDecoder().decode(T.self, from: data)
                            promise(.success(decoded))
                        } catch {
                            promise(.failure(.decodingFailed))
                        }
                        
                    case 403:
                        
                        self.handleUnauthorized()
                        
                        if let errorMessage = self.parseErrorMessage(from: data) {
                            promise(.failure(.networkError(errorMessage)))
                        } else {
                            promise(.failure(.unauthorized))
                        }

                    default:
                        
                        if let errorMessage = self.parseErrorMessage(from: data) {
                            if errorMessage == "Unauthenticated." {
                                self.handleUnauthorized()
                                promise(.failure(.unauthorized))
                            } else {
                                promise(.failure(.serverError(message: errorMessage)))
                            }
                            
                        } else {
                            promise(.failure(.serverError(message: nil)))
                        }
                    }
                }
            }.resume()
        }.eraseToAnyPublisher()
    }
    
    private func parseErrorMessage(from data: Data) -> String? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return json["message"] as? String ?? json["msg"] as? String
    }
    
    private func parseErrorCode(from data: Data) -> Int? {
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        return json["code"] as? Int
    }
    
    
    private func handleUnauthorized() {
        DispatchQueue.main.async { [weak self] in
            // Clear user session
            guard let _ = self else { return }
            Store.autoLogin = false
            Store.userDetails = nil
            Store.cryptoData = nil
            Store.authKey = nil
            Store.cryptoAuthKey = nil
            RTMServices.shared.logoutRTM()
            SocketIOManager.sharedInstance.socket.disconnect()
            UserDefaults.standard.set(false, forKey: "isWalletRegister")
            DispatchQueue.main.async {
                let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
                let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "SelectLanguageVC") as! SelectLanguageVC
                let nav = UINavigationController.init(rootViewController: redViewController)
                nav.isNavigationBarHidden = true
                UIApplication.shared.windows.first?.rootViewController = nav
            }
        }
    }
    
    
    
}

// MARK: - Supporting Types

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case put = "PUT"
    case delete = "DELETE"
    case patch = "PATCH"
}

typealias requestParameters = [String: Any]
typealias urlAppendData = Any

struct ImageData {
    let data: Data
    let fileName: String
    let mimeType: String
    let fieldName: String
    
    init?(image: UIImage, fieldName: String, compressionQuality: CGFloat = 0.8) {
        let fixedImg = image.fixedOrientation()
        guard let data = fixedImg.jpegData(compressionQuality: compressionQuality) else { return nil }
        self.data = data
        self.fileName = "\(Date().timeIntervalSince1970).jpg"
        self.mimeType = "image/jpeg"
        self.fieldName = fieldName
    }
}

enum NetworkError: Error, Equatable {
    case invalidURL
    case requestBuildFailed
    case noInternetConnection
    case invalidResponse
    case noData
    case decodingFailed
    case unauthorized
    case forbidden
    case serverError(message: String?)
    case networkError(String)
    case validationError(String)
    case sessionExpired
    
    
    var localizedDescription: String {
        switch self {
        case .noInternetConnection:
            return "No internet connection"
        case .unauthorized:
            return "Logged in on another device. Please login again."
        case .forbidden:
            return "Access forbidden"
        case .serverError(let message):
            return message ?? "Server error occurred"
        case .decodingFailed:
            return "Failed to parse response"
        case .networkError(let message):
            return message
        case .validationError(let message):
            return message
        
        default:
            return "Network error occurred"
        }
    }
}


