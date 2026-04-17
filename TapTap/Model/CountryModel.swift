
import Foundation

// MARK: - CountryModel
struct CountryModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [CountryModelBody]?
}

// MARK: - Body
struct CountryModelBody: Codable {
    var id: Int?
    var country, code: String?
}
