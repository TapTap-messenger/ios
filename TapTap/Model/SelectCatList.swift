// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let selectCatList = try? JSONDecoder().decode(SelectCatList.self, from: jsonData)

import Foundation

// MARK: - SelectCatList
struct SelectCatList: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: SelectCatListBody?
}

// MARK: - Body
struct SelectCatListBody: Codable {
    var isCategory: Int?
    var selected: [Selected]?
}

// MARK: - Selected
struct Selected: Codable {
    var id: Int?
    var name: String?
}
