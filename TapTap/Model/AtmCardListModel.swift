// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let aTMCardListModel = try? JSONDecoder().decode(ATMCardListModel.self, from: jsonData)

import Foundation

// MARK: - ATMCardListModel
struct ATMCardListModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body:ATMCardListModelBody?
}

// MARK: - Body
struct ATMCardListModelBody: Codable {
    var cards: [Card]?
    var walletAmount: Int?
}

// MARK: - Card
struct Card: Codable {
    var id, isDefault, cardType, userID: Int?
    var name, cardNumber: String?
    var month, year, created, updated: Int?
    var createdAt, updatedAt: String?

    enum CodingKeys: String, CodingKey {
        case id, isDefault, cardType
        case userID = "userId"
        case name, cardNumber, month, year, created, updated, createdAt, updatedAt
    }
}
