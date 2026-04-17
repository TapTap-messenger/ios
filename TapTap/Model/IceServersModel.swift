//
//  IceServersModel.swift
//  TapTap
//
//  Created by cqlm2 on 30/12/25.
//

import Foundation

// MARK: - IceServersModel
struct IceServersModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: IceServerBody?
}

// MARK: - IceServerBody
struct IceServerBody: Codable {
    var iceServers: IceServers?
}

// MARK: - IceServers
struct IceServers: Codable {
    var username: String?
    var urls: [String]?
    var credential: String?
}
