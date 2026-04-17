////
////  CustomViewPIPService.swift
////  TapTap
////
////  Created by cqlm2 on 21/01/25.
////
//
//import Foundation
//import AgoraRtcKit
//
//class CustomViewCallService: NSObject {
//    var rtcEngineDelegate: AgoraRtcEngineDelegate?
//    var videoFrameDelegte: AgoraVideoFrameDelegate?
//    var rtcEngine: AgoraRtcEngineKit?
//    weak var localView: UIView?
//    weak var remoteView: UIView?
//    var channelId: String
//    var token: String
//    var isChannelJoined = false
//    var isRemoteJoin = false
//    var dataModel : CallToUserModel?
//    var needChannelUpdate = false
//    private var networkWarningCounters: [String: Int] = [:]
//    private let warningThreshold = 5 // Agora quality value (5=bad, 6=very bad)
//    private let requiredConsecutiveBadReports = 3
//    private var callStartTime: Date?
//    
//    init(localView: UIView, remoteView: UIView, channelId: String,token: String,dataModel:CallToUserModel,needChannelUpdate: Bool) {
//        
//        self.localView = localView
//        self.remoteView = remoteView
//        self.channelId = channelId
//        self.token = token
//        self.dataModel = dataModel
//        self.needChannelUpdate = needChannelUpdate
//        super.init()
//        self.setupRtcEngine()
//    }
//    
//    
//    private lazy var rtcConfig: AgoraRtcEngineConfig = {
//        let config = AgoraRtcEngineConfig()
//        config.appId = agoraAppId
//        config.areaCode = .global
//        config.channelProfile = .communication
//        return config
//    }()
//    
//    lazy var rtcVideoEngine: AgoraRtcEngineKit = {
//        let engine = AgoraRtcEngineKit.sharedEngine(with: rtcConfig, delegate: self)
//        engine.setClientRole(.broadcaster)
//        engine.enableAudio()
//        engine.enableVideo()
//        engine.setVideoEncoderConfiguration(AgoraVideoEncoderConfiguration(size: CGSize(width: 960, height: 540),
//                                                                           frameRate: .fps30,
//                                                                           bitrate: AgoraVideoBitrateStandard,
//                                                                           orientationMode: .adaptative,
//                                                                           mirrorMode: .disabled))
//        engine.setVideoFrameDelegate(self)
//        return engine
//    }()
//    
//    lazy var rtcAudioEngine: AgoraRtcEngineKit = {
//        let engine = AgoraRtcEngineKit.sharedEngine(with: rtcConfig, delegate: self)
//        engine.setClientRole(.broadcaster)
//        engine.enableAudio()
//        engine.disableVideo()
//        rtcEngine?.setVideoFrameDelegate(self)
//        return engine
//    }()
//    
//    
//    private func setCustomEncryption() {
//        guard let encryptionKey = dataModel?.key, encryptionKey != "" else { return }
//        guard let encryptionKdfSalt = dataModel?.salt, encryptionKdfSalt != "" else { return }
//        let encryptionConfig = AgoraEncryptionConfig()
//        encryptionConfig.encryptionMode = .AES256GCM2
//        encryptionConfig.encryptionKey = encryptionKey
//        if let saltData = Data(base64Encoded: encryptionKdfSalt) {
//            encryptionConfig.encryptionKdfSalt = saltData
//        } else {
//            print("Invalid base64 salt")
//        }
//        
//        self.rtcEngine?.enableEncryption(true, encryptionConfig: encryptionConfig)
//        
//    }
//    
//    
//    private func setupRtcEngine() {
//        let option = AgoraRtcChannelMediaOptions()
//        
//        let videoCanvas = AgoraRtcVideoCanvas()
//        videoCanvas.uid = UInt(Store.userDetails?.id ?? 0)
//        videoCanvas.view = localView
//        videoCanvas.renderMode = .hidden
//        
//        self.rtcEngine = rtcVideoEngine
//        rtcEngine?.setupLocalVideo(videoCanvas)
//        rtcEngine?.startPreview()
//        rtcEngine?.setDefaultAudioRouteToSpeakerphone(true)
//        rtcEngine?.setVideoFrameDelegate(self)
//        option.publishCameraTrack = true
//        option.publishMicrophoneTrack = true
//        
//        
//        setCustomEncryption()
//        option.clientRoleType = .broadcaster
//        if needChannelUpdate {
//            self.rtcEngine?.updateChannel(with: option)
//        }
//        
//        self.rtcEngine?.setParameters("{\"che.video.enable_bg_hw_decodec\": true}")
//        self.rtcEngine?.joinChannel(byToken: token, channelId: self.channelId, uid: UInt(Store.userDetails?.id ?? 0), mediaOptions: option,joinSuccess: { [weak self] channel, uid, elapsed in
//            guard let self = self else { return }
//            self.callStartTime = Date()
//            self.isChannelJoined = true
//            UIApplication.shared.isIdleTimerDisabled = true
//        })
//        
//    }
//    
//    
//    //    private func adjustAudioQuality(txQuality: Int, rxQuality: Int) {
//    //        guard let rtcEngine = self.rtcEngine else { return }
//    //        switch (txQuality, rxQuality) {
//    //        case (..<3, ..<3):
//    //            rtcEngine.setParameters("{\"che.audio.bitrate\": 8000}")
//    //        case (..<4, ..<4):
//    //            rtcEngine.setParameters("{\"che.audio.bitrate\": 16000}")
//    //        default:
//    //            rtcEngine.setParameters("{\"che.audio.bitrate\": 32000}")
//    //        }
//    //    }
//    
//    
//    // MARK: - Local Video Quality Adjustment
//    private func adjustVideoQuality(rtcEngine: AgoraRtcEngineKit, txQuality: Int, rxQuality: Int) {
//        switch (txQuality, rxQuality) {
//        case (..<3, ..<3):
//            rtcEngine.setVideoEncoderConfiguration(
//                AgoraVideoEncoderConfiguration(size: CGSize(width: 960, height: 540),
//                                               frameRate: .fps30,
//                                               bitrate: AgoraVideoBitrateStandard,
//                                               orientationMode: .adaptative,
//                                               mirrorMode: .disabled)
//            )
//        case (..<4, ..<4):
//            rtcEngine.setVideoEncoderConfiguration(
//                AgoraVideoEncoderConfiguration(size: CGSize(width: 960, height: 540),
//                                               frameRate: .fps24,
//                                               bitrate: AgoraVideoBitrateCompatible,
//                                               orientationMode: .adaptative,
//                                               mirrorMode: .disabled)
//            )
//        default:
//            rtcEngine.setVideoEncoderConfiguration(
//                AgoraVideoEncoderConfiguration(size: CGSize(width: 640, height: 360),
//                                               frameRate: .fps10,
//                                               bitrate: AgoraVideoBitrateCompatible,
//                                               orientationMode: .adaptative,
//                                               mirrorMode: .disabled)
//            )
//        }
//    }
//    
//    
//    // MARK: - Remote User Network Warning
//    private func handleNetworkWarning(uid: UInt, isLocal: Bool, txQuality: Int, rxQuality: Int) {
//        // 1️⃣ Warm-up: skip first 5 seconds
//        guard let startTime = callStartTime,
//              Date().timeIntervalSince(startTime) > 5 else {
//            return
//        }
//        
//        // 2️⃣ Find worst quality between TX and RX
//        let worstQuality = max(txQuality, rxQuality)
//        let key = "\(isLocal ? "local" : "remote")_\(uid)"
//        
//        if worstQuality >= warningThreshold {
//            // Increment bad quality count
//            let currentCount = (networkWarningCounters[key] ?? 0) + 1
//            networkWarningCounters[key] = currentCount
//            
//            if currentCount >= requiredConsecutiveBadReports {
//                networkWarningCounters[key] = 0 // reset after alert
//                DispatchQueue.main.async {
//                    let message = isLocal
//                    ? "Your network is low"
//                    : "\(self.getUserName(for: uid)) network is low"
//                    CommonUtilities.shared.showAlert(message: message, isSuccess: .warning)
//                }
//            }
//        } else {
//            // Reset counter if quality improves
//            networkWarningCounters[key] = 0
//        }
//    }
//    
//    private func getUserName(for uid: UInt) -> String {
//        if uid == 0 {
//            return dataModel?.senderName ?? appName
//        } else {
//            return dataModel?.receiverName ?? appName
//        }
//    }
//    
//    
//    func disable() {
//        rtcEngine?.disableAudio()
//        rtcEngine?.disableVideo()
//    }
//    
//    func leave() {
//        isChannelJoined = false
//        isRemoteJoin = false
//        rtcEngine?.stopPreview()
//        rtcEngine?.leaveChannel(nil)
//    }
//    
//}
//
//extension CustomViewCallService: AgoraRtcEngineDelegate {
//    
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit,networkQuality uid: UInt, txQuality: AgoraNetworkQuality,rxQuality: AgoraNetworkQuality) {
//        
//        let tx = Int(txQuality.rawValue)
//        let rx = Int(rxQuality.rawValue)
//        if uid == 0 {
//            // Local user → Adjust quality & warn if bad
//            adjustVideoQuality(rtcEngine: engine, txQuality: tx, rxQuality: rx)
//            handleNetworkWarning(uid: uid, isLocal: true, txQuality: tx, rxQuality: rx)
//        } else {
//            // Remote user → Warn if bad
//            if isRemoteJoin {
//                handleNetworkWarning(uid: uid, isLocal: false, txQuality: tx, rxQuality: rx)
//            }
//        }
//    }
//    
//    
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit, didOccur errorType: AgoraEncryptionErrorType) {
//        rtcEngineDelegate?.rtcEngine?(engine, didOccur: errorType)
//    }
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit, didJoinChannel channel: String, withUid uid: UInt, elapsed: Int) {
//        rtcEngineDelegate?.rtcEngine?(engine, didJoinChannel: channel, withUid: uid, elapsed: elapsed)
//    }
//    
//    
//    /// callback when a remote user is joinning the channel, note audience in live broadcast mode will NOT trigger this event
//    /// @param uid uid of remote joined user
//    /// @param elapsed time elapse since current sdk instance join the channel in ms
//    func rtcEngine(_ engine: AgoraRtcEngineKit, didJoinedOfUid uid: UInt, elapsed: Int) {
//        // Only one remote video view is available for this
//        // tutorial. Here we check if there exists a surface
//        // view tagged as this uid.
//        isRemoteJoin = true
//        // if self.dataModel?.callType == 2 {
//        let videoCanvas = AgoraRtcVideoCanvas()
//        videoCanvas.uid = uid
//        // the view to be binded
//        videoCanvas.view = remoteView
//        videoCanvas.renderMode = .hidden
//        rtcEngine?.setupRemoteVideo(videoCanvas)
//        //        } else {
//        //            let videoCanvas = AgoraRtcVideoCanvas()
//        //            videoCanvas.uid = uid
//        //            // the view to be binded
//        //            videoCanvas.view = nil
//        //            videoCanvas.renderMode = .hidden
//        //            rtcEngine?.setupRemoteVideo(videoCanvas)
//        //        }
//        
//        
//        rtcEngineDelegate?.rtcEngine?(engine, didJoinedOfUid: uid, elapsed: elapsed)
//    }
//    
//    /// callback when a remote user is leaving the channel, note audience in live broadcast mode will NOT trigger this event
//    /// @param uid uid of remote joined user
//    /// @param reason reason why this user left, note this event may be triggered when the remote user
//    /// become an audience in live broadcasting profile
//    func rtcEngine(_ engine: AgoraRtcEngineKit, didOfflineOfUid uid: UInt, reason: AgoraUserOfflineReason) {
//        let videoCanvas = AgoraRtcVideoCanvas()
//        videoCanvas.uid = uid
//        // the view to be binded
//        videoCanvas.view = nil
//        videoCanvas.renderMode = .hidden
//        rtcEngine?.setupRemoteVideo(videoCanvas)
//        isChannelJoined = false
//        isRemoteJoin = false
//        rtcEngineDelegate?.rtcEngine?(engine, didOfflineOfUid: uid, reason: reason)
//        
//    }
//    
//    
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit, connectionChangedTo state: AgoraConnectionState, reason: AgoraConnectionChangedReason) {
//        rtcEngineDelegate?.rtcEngine?(engine, connectionChangedTo: state, reason: reason)
//        switch state {
//        case .reconnecting:
//            CommonUtilities.shared.showAlert(message: "Call Reconnecting", isSuccess: .warning,duration: 2.0)
//           
//        case .disconnected:
//            print("AgoraRtcEngineKit connection disconnected")
//        case .connecting: print("AgoraRtcEngineKit connection connecting")
//        case .connected: print("AgoraRtcEngineKit connection connected")
//        case .failed:
//            CommonUtilities.shared.showAlert(message: "Call failed", isSuccess: .warning,duration: 2.0)
//        @unknown default: break  //AgoraRtcEngineKit connection default
//        }
//    }
//    
//    /// Reports the statistics of the current call. The SDK triggers this callback once every two seconds after the user joins the channel.
//    /// @param stats stats struct
//    func rtcEngine(_ engine: AgoraRtcEngineKit, reportRtcStats stats: AgoraChannelStats) {
//        rtcEngineDelegate?.rtcEngine?(engine, reportRtcStats: stats)
//    }
//    
//    /// Reports the statistics of the uploading local audio streams once every two seconds.
//    /// @param stats stats struct
//    func rtcEngine(_ engine: AgoraRtcEngineKit, localAudioStats stats: AgoraRtcLocalAudioStats) {
//        rtcEngineDelegate?.rtcEngine?(engine, localAudioStats: stats)
//    }
//    
//    /// Reports the statistics of the video stream from each remote user/host.
//    /// @param stats stats struct
//    func rtcEngine(_ engine: AgoraRtcEngineKit, remoteVideoStats stats: AgoraRtcRemoteVideoStats) {
//        rtcEngineDelegate?.rtcEngine?(engine, remoteVideoStats: stats)
//    }
//    
//    
//    /// Reports the statistics of the audio stream from each remote user/host.
//    /// @param stats stats struct for current call statistics
//    func rtcEngine(_ engine: AgoraRtcEngineKit, remoteAudioStats stats: AgoraRtcRemoteAudioStats) {
//        rtcEngineDelegate?.rtcEngine?(engine, remoteAudioStats: stats)
//    }
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit, remoteVideoStateChangedOfUid uid: UInt, state: AgoraVideoRemoteState, reason: AgoraVideoRemoteReason, elapsed: Int) {
//        rtcEngineDelegate?.rtcEngine?(engine,remoteVideoStateChangedOfUid: uid,state: state,reason: reason,elapsed: elapsed)
//    }
//    
//    func rtcEngine(_ engine: AgoraRtcEngineKit, didVideoMuted muted: Bool, byUid uid: UInt) {
//        rtcEngineDelegate?.rtcEngine?(engine, didVideoMuted: muted, byUid: uid)
//    }
//    
//    
//}
//
//extension CustomViewCallService: AgoraVideoFrameDelegate {
//    func onCapture(_ videoFrame: AgoraOutputVideoFrame, sourceType: AgoraVideoSourceType) -> Bool {
//        return true
//    }
//    
//    func onRenderVideoFrame(_ videoFrame: AgoraOutputVideoFrame, uid: UInt, channelId: String) -> Bool {
//        return true
//    }
//}
//
