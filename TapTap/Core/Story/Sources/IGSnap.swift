//
//  IGSnap.swift
//
//  Created by Ranjith Kumar on 9/28/17
//  Copyright (c) DrawRect. All rights reserved.
//

import Foundation

public enum MimeType: String {
    case image
    case video
    case unknown
}
public class IGSnap: Codable {
    public let internalIdentifier: Int
    public let mimeType: String
    public let lastUpdated: Int
    public let url: [IGUser]
    public let media_base_url : String
    public let is_story_viewed : Int
    public var kind: MimeType {
        switch mimeType {
        case "1":
            return MimeType.image
        case "2":
            return MimeType.video
        case "3":
            return MimeType.video
        default:
            return MimeType.unknown
        }
    }
    enum CodingKeys: String, CodingKey {
        case internalIdentifier = "id"
        case mimeType = "media_type"
        case lastUpdated = "created"
        case url = "media"
        case media_base_url = "media_base_url"
        case is_story_viewed = "is_story_viewed"
    }
}

