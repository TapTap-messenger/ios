import Foundation

enum socketKeys: String {
   case userId = "userId"
    
    var instance: String {
        return self.rawValue
    }
}

enum socketEmitters: String {
    case connect_user     = "connect_user"
    case chat_listing     = "chat_listing"
    case get_messages     = "get_messages"
    case dis_connect      = "dis_connect"
    case send_message     = "send_message"
    case call_status      = "call_status"
    case call_to_user     = "call_to_user"
    case clearChat        = "clear_chat"
    case delete_msg       = "delete_msg"
    case read_message     = "read_message"
    case mute_user        = "mute_user"
    case edit_message     = "edit_message"
    case pin_user         = "pin_user"
    case translationOnOff = "translate_on_off"
    case call_history     = "call_history"
    case messageRequests  = "messageRequests"
    case acceptMsgRequest = "acceptMsgRequest"
    case block_user       = "block_user"
    case postReaction     = "post_reaction"
    case postView         = "view_post"
    case callSwitch       = "call_switch"
    case typing           = "typing"
    case checkOngoingCall = "check_ongoing_call"
    case messageReaction  = "message_reaction"
    case cancelCallStatus = "cancel_call_status"
    
    // WebRTC Socket Emitters
    case sendOffer = "sendOffer"
    case sendAnswer = "sendAnswer"
    case sendCandidate = "sendCandidate"
    case joinRoom = "join_room"
    case leaveRoom = "leaveRoom"
    case roomHeartbeat = "room_heartbeat"
    
    // WebRTC Group Socket Emitters
    case joinGroup = "joinGroup"
    case leaveGroup = "leaveGroup"
    case sendGroupOffer = "sendGroupOffer"
    case sendGroupAnswer = "sendGroupAnswer"
    case sendGroupCandidate = "sendGroupCandidate"
    
    // WebRTC Call Socket Emitters
    case callToUserWebRtcCall = "callToUserWebrtc"
    case callSendOfferWebRtcCall = "callSendOfferWebrtc"
    case callSendAnswerWebRtcCall = "callSendAnswerWebrtc"
    case sendCandidateWebRtcCall = "sendCandidateWebrtc"
    case callStatusWebRtcCall = "callStatusWebrtc"
    
    var instance: String {
        return self.rawValue
    }
    
}

enum socketListeners: String {
    case connectUserListeners = "connectUser"
    case sendMessageListeners = "sendMessage"
    case chatListingListeners = "chatListing"
    case disConnectListeners  = "disConnect"
    case getMessages          = "getMessages"
    case acceptReject         = "acceptReject"
    case callToUser           = "callToUser"
    case clearChat            = "clearChat"
    case deleteMsg            = "deleteMsg"
    case readMessage          = "readMessage"
    case mute_user            = "mute_user"
    case edit_message         = "edit_message"
    case pin_user             = "pin_user"
    case translationOnOff     = "translateOnOff"
    case callHistory          = "call_history"
    case messageRequests      = "messageRequests"
    case acceptMsgRequest     = "acceptMsgRequest"
    case block_user           = "block_user"
    case postReaction         = "postReaction"
    case postView             = "viewPost"
    case callSwitch           = "call_switch"
    case typing_display       = "typing_display"
    case checkOngoingCall     = "check_ongoing_call"
    case messageReaction      = "message_reaction"
    
    // WebRTC Socket Listeners
    case receiveOffer = "receiveOffer"
    case receiveAnswer = "receiveAnswer"
    case receiveCandidate = "receiveCandidate"
    case roleAssigned = "roleAssigned"
    case userLeft = "userLeft"
    case promoteInitiator = "promoteInitiator"
    
    // WebRTC Group Socket Listeners
    case groupMembers = "groupMembers"
    case memberJoined = "memberJoined"
    case memberLeft = "memberLeft"
    case receiveGroupOffer = "receiveGroupOffer"
    case receiveGroupAnswer = "receiveGroupAnswer"
    case receiveGroupCandidate = "receiveGroupCandidate"
    
    // WebRTC Call Socket Listeners
    case receiveOfferWebRtcCall = "receiveOfferWebrtc"
    case receiveAnswerWebRtcCall = "receiveAnswerWebrtc"
    case receiveCandidateWebRtcCall = "receiveCandidateWebrtc"
    case acceptRejectStatusWebRtcCall = "acceptRejectStatusWebrtc"
    
    // LiveKit Participant Update
    case participantUpdate = "participant_update"
    
    var instance: String {
        return self.rawValue
    }
}

