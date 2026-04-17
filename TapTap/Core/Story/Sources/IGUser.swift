//
//  IGUser.swift
//
//  Created by Ranjith Kumar on 9/8/17
//  Copyright (c) DrawRect. All rights reserved.
//

import Foundation

public class IGUser: Codable {
    public let media: String
   // public let video_thumbnail: String
    
    enum CodingKeys: String, CodingKey {
       
        case media = "media"
    //    case video_thumbnail = "video_thumbnail"
    }
}
