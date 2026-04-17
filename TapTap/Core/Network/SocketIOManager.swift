import UIKit
import SocketIO

class SocketIOManager : NSObject {
    
    static let sharedInstance = SocketIOManager()
    let manager = SocketManager(socketURL:URL(string:appURL)!, config:[.log(false),.compress, .reconnects(true)])
    var socket: SocketIOClient!
    var socketConnectedCallBack: (()->())?
    
    override init() {
        super.init()
        socket = manager.defaultSocket
        self.loadListeners()
    }
    
    //MARK: socket isConnected
    func isConnected() -> Bool {
        return self.socket.status == .connected ? true : false
    }
    
    //MARK: connectMySocket
    func connectMySocket() {
        if socket.status != .connected {
            socket.connect()
        }
    }
    
    //MARK: loadListeners
    func loadListeners() {
        socket.on(clientEvent: .statusChange) { data, ack in
            self.socket.on(clientEvent: .reconnect) {data, ack in
                print("Reconnected")
            }
        }
        
        socket.on(clientEvent: .connect) { data, ack in
            print("socket connected")
            AppCallManager.shared.clearStaleActiveCallIfNeeded(context: "socketConnected")
            self.socketConnectedCallBack?()
            if Store.userDetails != nil {
                self.connect_user()
            }
        }
        
        socket.on(clientEvent: .reconnectAttempt) { data, ack in
            print("ReConnect Attempt")
        }
        
        socket.on(clientEvent: .error) { data, ack in
            print("error")
        }
        
        socket.on(clientEvent: .disconnect) { data, ack in
            if Store.userDetails != nil {
                self.connectMySocket()
            }
            print("Disconnect")
        }
        
        self.connect_user_listen {}
        socket.on("group_call_ended") { arrofAny , ack  in
            print("group_call_ended",arrofAny, ack)
        }
    }
    
    //MARK: close socket connection
    func closeConnection() {
        socket.disconnect()
    }
}

//MARK:- custom functions
extension SocketIOManager {
    
    //MARK: - connect_user(emiiter)
    func connect_user() {
        let params:parameter = [socketKeys.userId.instance: Store.userDetails?.id  ?? 0]
        socket.emit(socketEmitters.connect_user.instance, params)
    }
    
    //MARK: - connect_user(lisner)
    func connect_user_listen(onSuccess: @escaping(()->())) {
        socket.on(socketListeners.connectUserListeners.instance) { arrOfAny, ack in
            onSuccess()
        }
    }
    
    //   MARK: - Send Messsage(emitter)
    func send_message_emitter(user2Id:[String],messageType:Int,message:String,isForword:Int,quoteMsgId:Int,thumbnail:String? = nil,postId: Int? = nil,storyId: Int? = nil) {
        var param: parameter = ["userId":Store.userDetails?.id ?? 0,"user2Id":user2Id,"messageType":messageType,"isForword":isForword,"message":message,"quoteMsgId":quoteMsgId,"thumbnail":thumbnail ?? ""]
        
        if let postId {
            param["postId"] = postId
        }
        
        if let storyId {
            param["storyId"] = storyId
        }
        //socket.emit(socketEmitters.send_message.instance,param)
    }
    
    
    //cancel_call_status
    func cancelCallStatus(receiverId: Int) {
        let params = ["senderId": Store.userDetails?.id ?? 0,"receiverId":receiverId]
        socket.emit(socketEmitters.cancelCallStatus.instance,params)
    }
    
    //   MARK: - Send File_emitter(emitter)
    func send_messageFile_emitter(user2Id:[String],messageType:Int,message:String,isForword:Int,kextension:String) {
        let param:parameter = ["userId":Store.userDetails?.id ?? 0,"user2Id":user2Id,"messageType":messageType,"isForword":isForword,"message":message,"extension":kextension]
        socket.emit(socketEmitters.send_message.instance,param)
    }
    
    
    
    //   MARK: - Chat List(emitter)
    func messageListemitter(user2Id:[String],page:Int) {
        let parm:parameter = ["userId":Store.userDetails?.id ?? 0, "user2Id": user2Id,"page":page]
        socket.emit(socketEmitters.get_messages.instance,parm)
    }
    
    //  MARK: -  Chat List(lisner)
    func messageListlisner(onSucuss:@escaping(ChatHistoryModel)->()) {
        socket.off(socketListeners.getMessages.instance)
        socket.on(socketListeners.getMessages.instance) { arrofAny , ack in
            do {
                if let message = arrofAny.first as? String {
                    print(message)
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                    let listData = try JSONDecoder().decode(ChatHistoryModel.self, from: jsonData)
                    onSucuss(listData)
                }
            } catch {
                print("Error \(error)")
            }
        }
    }
    
    // MARK: Block User (Emitter)
    func blockUnblockUser(type:Int,user2Id:Int) {
        let params : parameter  = ["userId":Store.userDetails?.id ?? 0,"type":type,"user2Id":user2Id]
        socket.emit(socketEmitters.block_user.instance,params)
    }
    
    // MARK: Block User (Listener)
    func blockUnblockUserListener(onSuccess:@escaping((BlockUserModel)->())) {
        socket.on(socketListeners.block_user.instance){
            arrofAny , ack in
            do {
                if let _ = arrofAny.first as? String {
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode(BlockUserModel.self, from: jsonData)
                    onSuccess(listData)
                }
            } catch {
                print("Error \(error)")
            }
        }
    }
    
    // MARK: -  Message(listner)
    func chatListLisner(onSucess:@escaping([MessageListModelElement])->()) {
        socket.on(socketListeners.chatListingListeners.instance){
            arrofAny , ack in
            do {
                if let _ = arrofAny.first as? String {
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject: arrofAny[0], options: [.prettyPrinted])
                    let listData = try JSONDecoder().decode([MessageListModelElement].self, from: jsonData)
                    onSucess(listData)
                }
            } catch {
                print("Error \(error)")
            }
        }
    }
    
    
    func chatListEmitter() {
        let param = ["userId":Store.userDetails?.userID ?? 0]
        socket.emit(socketEmitters.chat_listing.instance,param)
    }
    
    //MARK: Clear chat(Emitter)
    func clearChat(user2Id:Int) {
        let param = ["userId":Store.userDetails?.userID ?? 0,"user2Id": user2Id]
        socket.emit(socketEmitters.clearChat.instance,param)
    }
    
    //MARK: Translation on/off in chat(Emitter)
    func translateChatEmitter(user2Id: Int,status: Int) {
        let param = ["user2Id": user2Id,"status":status]
        socket.emit(socketEmitters.translationOnOff.instance,param)
    }
    
    //MARK: Translation on/off in chat(lisner)
    func translateChatLisner(onSucess:@escaping()->()) {
        socket.off(socketListeners.translationOnOff.instance)
        socket.on(socketListeners.translationOnOff.instance) {
            arrofAny , ack in
            onSucess()
        }
    }
    
    // MARK: -  clearChat(lisner)
    func clearChatLisner(onSucess:@escaping()->()) {
        socket.on(socketListeners.clearChat.instance){
            arrofAny , ack in
            onSucess()
        }
    }
    
    //MARK: Delete Msg (Emitter)
    func deleteMsg(msgId:Int,userId:Int,type:Int) {
        let param = ["userId": Store.userDetails?.id ?? 0,"msgId":msgId,"user2Id": userId,"type":type]
        socket.emit(socketEmitters.delete_msg.instance,param)
    }
    
    // MARK: -  Delete Msg(lisner)
    func deleteMsgLisner(onSuccess:@escaping(DeleteMsgModel)->()) {
        socket.on(socketListeners.deleteMsg.instance){
            arrofAny , ack in
            do {
                if let _ = arrofAny.first as? String {
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode(DeleteMsgModel.self, from: jsonData)
                        onSuccess(listData)
                }
            } catch {
                print("Error \(error)")
            }
        }
    }
    
    
    //MARK: ReadUnreadMsg(Emitter)
    func ReadUnreadMsg(user2Id: Int,isRead: Int){
        let param = ["userId":Store.userDetails?.id ?? 0,"user2Id": user2Id,"is_read":isRead]
        socket.emit(socketEmitters.read_message.instance,param)
    }
    // MARK: -  ReadUnreadMsg(lisner)
    func ReadUnreadMsgLisner(onSucess:@escaping()->()) {
        socket.on(socketListeners.readMessage.instance){
            arrofAny , ack in
            onSucess()
        }
    }
    
    //MARK: PinUser(Emitter)
    func pinUser(user2Id:Int) {
        let params = ["user2Id":user2Id,"userId":Store.userDetails?.id ?? 0]
        socket.emit(socketEmitters.pin_user.instance,params)
    }
    
    //MARK: PinUser(Listner)
    func pinUserListner(onSucess:@escaping()->()) {
        socket.on(socketListeners.pin_user.instance){
            arrofAny , ack in
            onSucess()
        }
    }
    
    
    //MARK: MuteUser(Emitter)
    func muteUser(user2Id:Int){
        let params = ["user2Id":user2Id,"userId":Store.userDetails?.id ?? 0]
        socket.emit(socketEmitters.mute_user.instance,params)
    }
    
    //MARK: MuteUser(Listner)
    func muteUserListner(onSucess:@escaping()->()) {
        socket.on(socketListeners.mute_user.instance){
            arrofAny , ack in
            onSucess()
        }
    }
    
    //MARK: EditMsg(Emitter)
    func editMsgEmit(msgId:Int,message:String){
        let params : parameter = ["message":message,"msgId":msgId]
        socket.emit(socketEmitters.edit_message.instance,params)
    }
    
    //    MARK: - Send Messsage(lisner)
    func sendMessageLisner(onSucuss:@escaping(GetMessageModelElement)->()) {
        socket.off(socketListeners.sendMessageListeners.instance)
        socket.on(socketListeners.sendMessageListeners.instance) { arrofAny , ack in
            
            do {
                if let _ = arrofAny.first as? String {
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode(GetMessageModelElement?.self, from: jsonData)
                    if let data = listData {
                        onSucuss(data)
                    }
                }
            } catch {
                print("Error \(error)")
            }
        }
    }
    
    
    //MARK: Edit Msg (Listener)
    func EditMsgListner(onSuccess: @escaping((GetMessageModelElement)->())){
        socket.off(socketListeners.edit_message.instance)
        socket.on(socketListeners.edit_message.instance){
            arrofAny , ack in
            do {
                if let _ = arrofAny.first as? String {
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode(GetMessageModelElement?.self, from: jsonData)
                    if let data = listData {
                        onSuccess(data)
                    }
                    
                }
            } catch {
                print("Error \(error)")
            }
        }
    }
    
    
    //MARK: Call Logs Emitter
    func callLogsEmitter() {
        let params = ["userId": Store.userDetails?.id ?? 0]
        socket.emit(socketEmitters.call_history.instance, params)
    }
    //MARK: Call Logs listener
    func callLogsListener(onSucuss:@escaping([CallLogsModel]?)->()) {
        socket.off(socketListeners.callHistory.instance)
        socket.on(socketListeners.callHistory.instance) { arrofAny , ack in
            do {
                if let _ = arrofAny.first as? String {
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode([CallLogsModel].self, from: jsonData)
                        onSucuss(listData)
                    
                }
            } catch {
                print("Error \(error)")
                //CommonUtilities.shared.showAlert(message: error.localizedDescription)
            }
        }
    }
    
    //MARK: Get message requests
    func getMsgRequestEmitter(){
        let params = ["userId":Store.userDetails?.id ?? 0]
        socket.emit(socketEmitters.messageRequests.rawValue, params)
    }
    
    //MARK: Get message requests
    func getMsgRequestListener(onSuccuss: @escaping(([GetMessageModelElement])->())){
       
        socket.off(socketListeners.messageRequests.instance)
        socket.on(socketListeners.messageRequests.instance) { arrofAny , ack in
            do {
                if let _ = arrofAny.first as? String {
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode([GetMessageModelElement].self, from: jsonData)
                    onSuccuss(listData)
                }
            } catch {
                print("Error \(error)")
              //  CommonUtilities.shared.showAlert(message: error.localizedDescription)
            }
        }
    }
    
    // MARK: Accept/Reject message requests
    func acceptRejectMsgReqEmitter(user2Id:Int,status:Int) {
        //1 for accept   2 for reject
        let params = ["userId":Store.userDetails?.id ?? 0,"user2Id":user2Id,"status":status]
        socket.emit(socketEmitters.acceptMsgRequest.rawValue, params)
    }
    
    // MARK: Accept/Reject message requests
    func acceptRejectMsgReqListener(user2Id:Int,status:Int) {
        socket.off(socketListeners.messageRequests.instance)
        socket.on(socketListeners.messageRequests.instance) { arrofAny , ack in
        }
    }
    
    //MARK: Add Post Reaction
    func addPostReactionEmitter(postId: Int,reaction: String,type: Int = 1) {
        let params : parameter = ["userId":Store.userDetails?.id ?? 0,"postId":postId,"reaction":reaction,"type": type]
        socket.emit(socketEmitters.postReaction.rawValue, params)
    }
    
    //MARK: Post View
    func postViewEmitter(postId: Int,type: Int = 1,reaction: String = "") { //type 1 for post and 2 for story
        var params : parameter = ["userId":Store.userDetails?.id ?? 0,"postId":postId,"type": type]
        if reaction != "" {
            params["reaction"] = reaction
        }
       socket.emit(socketEmitters.postView.rawValue, params)
    }
    func postViewListener(onSuccuss: @escaping((ViewPostBody?)->())){
        socket.off(socketListeners.postView.instance)
        socket.on(socketListeners.postView.instance) { arrofAny , ack in
            do {
                if let _ = arrofAny.first as? String {
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode(ViewPostModel.self, from: jsonData)
                    onSuccuss(listData.body)
                }
            } catch {
                print("Error \(error)")
               // CommonUtilities.shared.showAlert(message: error.localizedDescription)
            }
        }
    }
    //MARK: Typing Emitter
    func typingEmitter(user2Id: Int,type: Int = 1,isShow: Bool) { //type 1 for typing and 2 for recording
        let params : parameter = ["userId":Store.userDetails?.id ?? 0,"type": type,"user2Id":user2Id,"isShow": isShow]
       socket.emit(socketEmitters.typing.rawValue, params)
    }
    
    //MARK: Typing Listener
    func typingListener(onSuccuss: @escaping((TypingStatusModel)->())){
        socket.off(socketListeners.typing_display.instance)
        socket.on(socketListeners.typing_display.instance) { arrofAny , ack in
            do {
                if let _ = arrofAny.first as? String {
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode(TypingStatusModel.self, from: jsonData)
                    onSuccuss(listData)
                }
            } catch {
                print("typingListener Error \(error)")
            }
        }
    }
    
    //MARK: Check onGoing Call // make user free of call
    func changeCallStatusEmitter(){
        let params = ["userId": Store.userDetails?.id]
        socket.emit(socketEmitters.checkOngoingCall.rawValue, params)
    }
    
    func changeCallStatusListener(onSuccuss: @escaping(()->())){
        socket.off(socketListeners.checkOngoingCall.instance)
        socket.on(socketListeners.checkOngoingCall.instance) { arrofAny , ack in
            
                if let _ = arrofAny.first as? String {
                } else {
                    onSuccuss()
                }
        }
    }
    
    
    func messageReactionEmitter(receiverId: Int,messageId: Int,reaction: String) {
        let params : parameter = ["senderId": Store.userDetails?.id ?? 0,"receiverId":receiverId,"messageId": messageId,"reaction": reaction]
        socket.emit(socketEmitters.messageReaction.rawValue, params)
    }
    
    
    func messageReactionListener(onSuccuss: @escaping((Result<ReactionResponse,Error>)->())) {
        socket.off(socketListeners.checkOngoingCall.instance)
        socket.on(socketListeners.messageReaction.instance) { arrofAny , ack in
            do {
                if let _ = arrofAny.first as? String {
                    onSuccuss(.failure(NSError(domain: "Reaction error", code: 400)))
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode(ReactionResponse.self, from: jsonData)
                    onSuccuss(.success(listData))
                }
            } catch {
                print("Error \(error)")
                onSuccuss(.failure(error))
            }
        }
    }
    
}

extension SocketIOManager {
    //MARK: Audio Video calling socket emitters
    func callToUserEmitter(user2Id: Int,callType:Int) {
        let params : parameter = ["senderId": Store.userDetails?.id ?? 0, "receiverId": user2Id,"callType": callType]
        socket.emit(socketEmitters.call_to_user.instance, params)
    }
    
    func callToUserListener(onSucuss:@escaping(CallToUserModel?)->()) {
        socket.off(socketListeners.callToUser.instance)
        socket.on(socketListeners.callToUser.instance) { arrofAny , ack in
            
            do {
                if let _ = arrofAny.first as? String {
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode(CallToUserModel.self, from: jsonData)
                        onSucuss(listData)
                }
            } catch {
                print("Error \(error)")
               // CommonUtilities.shared.showAlert(message: error.localizedDescription)
            }
        }
    }
    
    
    func callStatusEmitter(recieverId:Int,channelName:String,status:Int,videoToken:String,duration:String) {
        let dict: parameter = ["senderId":Store.userDetails?.id ?? 0,"receiverId":recieverId,"channelName":channelName,"status":status,"videoToken":videoToken,"callDuration":duration]
        socket.emit(socketEmitters.call_status.instance, dict)
        
    }
    
    func callStatusListener(onSucuss:@escaping(CallStatusModel?)->()) {
        socket.off(socketListeners.acceptReject.instance)
        socket.on(socketListeners.acceptReject.instance) { arrofAny , ack in
            
            do {
                if let _ = arrofAny.first as? String {
                   // CommonUtilities.shared.showAlert(message: message)
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode(CallStatusModel.self, from: jsonData)
                        onSucuss(listData)
                }
            } catch {
                print("Error \(error)")
               // CommonUtilities.shared.showAlert(message: error.localizedDescription)
            }
        }
    }
    
    
    func callSwitchEmitter(videoToken:String, callType:Int, userId:Int) {
        let dict: parameter = ["videoToken":videoToken,"callType":callType,"userId":userId]
        socket.emit(socketEmitters.callSwitch.instance, dict)
    }

    func callSwitchListener(onSucuss:@escaping(Int)->()) {
        socket.off(socketListeners.callSwitch.instance)
        socket.on(socketListeners.callSwitch.instance) { arrofAny , ack in
            
            do {
                if let _ = arrofAny.first as? String {
                   // CommonUtilities.shared.showAlert(message: message)
                } else {
                    let jsonData = try JSONSerialization.data(withJSONObject:arrofAny[0], options: [])
                    let listData = try JSONDecoder().decode(CallSwitchModel.self, from: jsonData)
                    onSucuss(listData.callType ?? 1)
                }
            } catch {
                print("Error \(error)")
                //CommonUtilities.shared.showAlert(message: error.localizedDescription)
            }
        }
    }
    
}






