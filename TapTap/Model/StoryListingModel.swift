// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let storyListingModel = try? JSONDecoder().decode(StoryListingModel.self, from: jsonData)

import Foundation

// MARK: - StoryListingModel
struct StoryListingChatModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [StoryListingModelBody]?
}



struct StoryListingModel: Codable {
    var success: Bool?
    var code: Int?
    var message: String?
    var body: [StoryListingModelBody]?
}

struct StoryListingData: Codable {
    var listing : [StoryListingModelBody]?
    var totalPages, currentPage, pageSize: Int?
}

// MARK: - Body
struct StoryListingModelBody: Codable {
    var id: Int?
    var user: User?
    var stories: [StoryListingModelStory]?
}

// MARK: - Story
struct StoryListingModelStory: Codable {
    var id: Int?
    var media,videoDuration: String?
    var type, created: Int?
}

// MARK: - User
struct User: Codable {
    var id: Int?
    var username, image: String?
}


// MARK: - VerifyOtp
struct ImageModel: Codable {
    let success: Bool
    let code: Int
    let message: String
    let body: ImageModelBody?
}

// MARK: - ImageModelBody
struct ImageModelBody: Codable {
    let image,thumbnail: String?
}
