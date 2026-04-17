//
//  AdvanceSearchModel.swift
//  TapTap
//
//  Created by cqlm2 on 14/12/23.
//

import Foundation
// MARK: - AdvanceSearchModel
struct AdvanceSearchModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [AdvanceSearchBody]?
}

// MARK: - AdvanceSearchBody
struct AdvanceSearchBody: Codable {
    var id, userid: Int?
    var message: String?
    var msgType, user2ID: Int?

    enum CodingKeys: String, CodingKey {
        case id, userid, message, msgType
        case user2ID = "user2Id"
    }
}
