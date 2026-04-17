//
//  NetworkServiceProtocol.swift
//
//  Created by cqlm2 on 11/06/25.
//

import Foundation
import Combine

protocol NetworkServiceProtocol {
    func request<T: Decodable>(
        endpoint: APIEndpoint,
        method: HTTPMethod,
        parameters: requestParameters?,
        urlAppendData: urlAppendData?,
        headers: [String: String]?
    ) -> AnyPublisher<T, NetworkError>
}
