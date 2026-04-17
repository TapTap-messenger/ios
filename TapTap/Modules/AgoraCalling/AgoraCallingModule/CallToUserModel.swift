//
//  CallToUserModel.swift
//  TapTap
//
//  Created by cqlm2 on 12/12/23.
//

import Foundation
struct CallToUserModel: Codable {
    var code: Int?
    var message, title, channelName: String?
    var senderID, receiverID, callType: Int?
    var senderName, receiverName, receiverImage, senderImage: String?
    var videoToken: String?
    var statusCode : Int?
    var rtmToken, key, salt: String?
    
    enum CodingKeys: String, CodingKey {
        case code, message, title, channelName, statusCode, rtmToken, key, salt
        case senderID = "senderId"
        case receiverID = "receiverId"
        case callType, senderName, receiverName, receiverImage, senderImage, videoToken
    }
    
    init(){}
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.senderName = try container.decodeIfPresent(String.self, forKey: .senderName)
        self.receiverName = try container.decodeIfPresent(String.self, forKey: .receiverName)
        self.receiverImage = try container.decodeIfPresent(String.self, forKey: .receiverImage)
        self.senderImage = try container.decodeIfPresent(String.self, forKey: .senderImage)
        self.videoToken = try container.decodeIfPresent(String.self, forKey: .videoToken)
        self.rtmToken = try container.decodeIfPresent(String.self, forKey: .rtmToken)
        self.key = try container.decodeIfPresent(String.self, forKey: .key)
        self.salt = try container.decodeIfPresent(String.self, forKey: .salt)
        self.message = try container.decodeIfPresent(String.self, forKey: .message)
        self.title = try container.decodeIfPresent(String.self, forKey: .title)
        self.statusCode = try container.decodeIfPresent(Int.self, forKey: .statusCode)
        self.channelName = try container.decodeIfPresent(String.self, forKey: .channelName)
        
        if let code = try? container.decodeIfPresent(Int.self, forKey: .code) {
            self.code = code
        } else if let code = try? container.decodeIfPresent(String.self, forKey: .code) {
            self.code = Int(code)
        }
        
        if let senderID = try? container.decodeIfPresent(Int.self, forKey: .senderID) {
            self.senderID = senderID
        } else if let senderID = try? container.decodeIfPresent(String.self, forKey: .senderID) {
            self.senderID = Int(senderID)
        }
        
        if let receiverID = try? container.decodeIfPresent(Int.self, forKey: .receiverID) {
            self.receiverID = receiverID
        } else if let receiverID = try? container.decodeIfPresent(String.self, forKey: .receiverID) {
            self.receiverID = Int(receiverID)
        }
        
        if let callType = try? container.decodeIfPresent(Int.self, forKey: .callType) {
            self.callType = callType
        } else if let callType = try? container.decodeIfPresent(String.self, forKey: .callType) {
            self.callType = Int(callType)
        }
        
        
    }
}



struct CallStatusModel: Codable {
    
    var title: String?
    var senderID, receiverID, callType: Int?
    var senderName, receiverName, senderImage, receiverImage: String?
    var notificationTitle, message: String?
    var messageType, status: Int?
    var deviceToken: String?
    var code: Int?
    
    enum CodingKeys: String, CodingKey {
        case title
        case senderID = "senderId"
        case receiverID = "receiverId"
        case callType, senderName, receiverName, senderImage, receiverImage, notificationTitle, message, messageType, status, deviceToken, code
        
    }
    
    init(from decoder: any Decoder) throws {
        do {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.title = try container.decodeIfPresent(String.self, forKey: .title)
            
            if let senderID = try? container.decodeIfPresent(Int.self, forKey: .senderID) {
                self.senderID = senderID
            } else if let senderID = try? container.decodeIfPresent(String.self, forKey: .senderID) {
                self.senderID = Int(senderID)
            }
            
            if let receiverID = try? container.decodeIfPresent(Int.self, forKey: .receiverID) {
                self.receiverID = receiverID
            } else if let receiverID = try? container.decodeIfPresent(String.self, forKey: .receiverID) {
                self.receiverID = Int(receiverID)
            }
            
            if let callType = try? container.decodeIfPresent(Int.self, forKey: .callType) {
                self.callType = callType
            } else if let callType = try? container.decodeIfPresent(String.self, forKey: .callType) {
                self.callType = Int(callType)
            }
            
            if let messageType = try? container.decodeIfPresent(Int.self, forKey: .messageType) {
                self.messageType = messageType
            } else if let messageType = try? container.decodeIfPresent(String.self, forKey: .messageType) {
                self.messageType = Int(messageType)
            }
            
            if let status = try? container.decodeIfPresent(Int.self, forKey: .status) {
                self.status = status
            } else if let status = try? container.decodeIfPresent(String.self, forKey: .status) {
                self.status = Int(status)
            }
            
            if let code = try? container.decodeIfPresent(Int.self, forKey: .code) {
                self.code = code
            } else if let code = try? container.decodeIfPresent(String.self, forKey: .code) {
                self.code = Int(code)
            }
            
            
            //self.code = try container.decodeIfPresent(Int.self, forKey: .code)
            //  self.status = try container.decodeIfPresent(Int.self, forKey: .status)
            // self.messageType = try container.decodeIfPresent(Int.self, forKey: .messageType)
            // self.receiverID = try container.decodeIfPresent(Int.self, forKey: .receiverID)
            //self.callType = try container.decodeIfPresent(Int.self, forKey: .callType)
            //self.deviceType = try container.decodeIfPresent(Int.self, forKey: .deviceType)
            self.senderName = try container.decodeIfPresent(String.self, forKey: .senderName)
            self.receiverName = try container.decodeIfPresent(String.self, forKey: .receiverName)
            self.senderImage = try container.decodeIfPresent(String.self, forKey: .senderImage)
            self.receiverImage = try container.decodeIfPresent(String.self, forKey: .receiverImage)
            self.notificationTitle = try container.decodeIfPresent(String.self, forKey: .notificationTitle)
            self.message = try container.decodeIfPresent(String.self, forKey: .message)
            self.deviceToken = try container.decodeIfPresent(String.self, forKey: .deviceToken)
        }
        catch {
            print("call status error is-----",error.localizedDescription)
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        }
    }
}


// MARK: - CallLogsModel
struct CallLogsModel: Codable {
    var id, senderID, receiverID, status: Int?
    var videoToken, channelName, createdAt, updatedAt: String?
    var callType: Int?
    var senderName, senderImage, receiverName, receiverImage, callDuration: String?
    
    enum CodingKeys: String, CodingKey {
        case id, callDuration
        case senderID = "senderId"
        case receiverID = "receiverId"
        case status, videoToken, channelName, createdAt, updatedAt, callType, senderName, senderImage, receiverName, receiverImage
    }
    
    init(from decoder: any Decoder) throws {
        do {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.id = try container.decodeIfPresent(Int.self, forKey: .id)
            self.callDuration = try container.decodeIfPresent(String.self, forKey: .callDuration)
            self.senderID = try container.decodeIfPresent(Int.self, forKey: .senderID)
            self.receiverID = try container.decodeIfPresent(Int.self, forKey: .receiverID)
            self.status = try container.decodeIfPresent(Int.self, forKey: .status)
            self.videoToken = try container.decodeIfPresent(String.self, forKey: .videoToken)
            self.channelName = try container.decodeIfPresent(String.self, forKey: .channelName)
            self.createdAt = try container.decodeIfPresent(String.self, forKey: .createdAt)
            self.updatedAt = try container.decodeIfPresent(String.self, forKey: .updatedAt)
            self.callType = try container.decodeIfPresent(Int.self, forKey: .callType)
            self.senderName = try container.decodeIfPresent(String.self, forKey: .senderName)
            self.senderImage = try container.decodeIfPresent(String.self, forKey: .senderImage)
            self.receiverName = try container.decodeIfPresent(String.self, forKey: .receiverName)
            self.receiverImage = try container.decodeIfPresent(String.self, forKey: .receiverImage)
        } catch {
            print(error.localizedDescription)
        }
        
    }
}


struct CallSwitchModel: Codable {
    
    var callType: Int?
    
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let callType = try container.decodeIfPresent(Int.self, forKey: .callType) {
            self.callType = callType
        } else if let callType = try container.decodeIfPresent(String.self, forKey: .callType) {
            self.callType = Int(callType)
        }
    }
}
