//
//  IGStory.swift
//
//  Created by Ranjith Kumar on 9/8/17
//  Copyright (c) DrawRect. All rights reserved.
//

import Foundation

public class IGStory: Codable {
    // Note: To retain lastPlayedSnapIndex value for each story making this type as class
    public var snapsCount: Int
    public var snaps: [IGSnap]
    public var internalIdentifier: Int
    public var lastUpdated: Int
   // public var user: IGUser
    public var name : String
    public var image : String
    var lastPlayedSnapIndex = 0
    var isCompletelyVisible = false
    var isCancelledAbruptly = false
    
    enum CodingKeys: String, CodingKey {
        case snapsCount = "stories_count"
        case snaps = "stories"
        case internalIdentifier = "id"
        case lastUpdated = "latest_story_created"
      //  case user = "user"
        case name = "name"
        case image = "image"
    }
}

extension IGStory: Equatable {
    public static func == (lhs: IGStory, rhs: IGStory) -> Bool {
        return lhs.internalIdentifier == rhs.internalIdentifier
    }
}
