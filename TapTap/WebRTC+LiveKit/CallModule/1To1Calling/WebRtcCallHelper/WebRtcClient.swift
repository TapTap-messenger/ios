//
//  WebRtcClient.swift
//  TapTap
//
//  Created by cqlm2 on 12/12/25.
//

import Foundation
import WebRTC
import AVFoundation
import UIKit
import AVKit

class WebRtcClient: NSObject {
    
    private var callType: WebRtcCallType
    private var localUserId: String
    private var remoteUserId: String
    private var callId: String
    
    private var localRenderer: RTCVideoRenderer
    private var remoteRenderer: RTCVideoRenderer
    
    private var onConnected: () -> Void
    private var onDisconnected: () -> Void
    
    private var isPeerReady = false
    private var queuedRemoteOffer: String?
    private var videoTransceiverAdded = false

    private var peerConnectionFactory: RTCPeerConnectionFactory!
    private var peerConnection: RTCPeerConnection?
    
    private var localAudioTrack: RTCAudioTrack?
    private var localVideoTrack: RTCVideoTrack?
    var remoteVideoTrack: RTCVideoTrack?
    private var audioSource: RTCAudioSource?
    private var videoSource: RTCVideoSource?
    private var videoCapturer: RTCVideoCapturer?

    private var pendingIce: [RTCIceCandidate] = []
    let audioSession = RTCAudioSession.sharedInstance()
    private let xirsysViewModel = XirsysIceServerViewModel()
    private var iceServers: [RTCIceServer] = []

    private let STREAM_ID = "LOCAL_STREAM"
    private let audioQueue = DispatchQueue(label: "audio")
    var iceRestartInProgress = false
    
    init(callType: WebRtcCallType, localUserId: String, remoteUserId: String, callId: String, localRenderer: RTCVideoRenderer, remoteRenderer: RTCVideoRenderer, onConnected: @escaping () -> Void, onDisconnected: @escaping () -> Void) {
        
        self.callType = callType
        self.localUserId = localUserId
        self.remoteUserId = remoteUserId
        self.callId = callId
        self.localRenderer = localRenderer
        self.remoteRenderer = remoteRenderer
        self.onConnected = onConnected
        self.onDisconnected = onDisconnected
        
        super.init()
        
        initializeFactory()
    }

    private func initializeFactory() {
     
        RTCInitializeSSL()
     
        // ----------------------------
        // VIDEO CODEC (H264 BASELINE)
        // ----------------------------
        let encoderFactory = RTCDefaultVideoEncoderFactory()
        let decoderFactory = RTCDefaultVideoDecoderFactory()
     
        let h264Baseline = RTCVideoCodecInfo(name: kRTCH264CodecName, parameters: ["profile-level-id": "42e01f","packetization-mode": "1","level-asymmetry-allowed": "1"])
     
        encoderFactory.preferredCodec = h264Baseline
     
        self.peerConnectionFactory = RTCPeerConnectionFactory(encoderFactory: encoderFactory, decoderFactory: decoderFactory )
        
        
        audioSession.lockForConfiguration()
        do {
            try audioSession.setCategory(AVAudioSession.Category.playAndRecord.rawValue,with: [.allowBluetoothHFP, .allowBluetoothA2DP])
            
            if self.callType == .audio {
                try audioSession.setMode(AVAudioSession.Mode.voiceChat.rawValue)
                try? self.audioSession.overrideOutputAudioPort(.none)
            } else {
                try audioSession.setMode(AVAudioSession.Mode.videoChat.rawValue)
            }
            
            try audioSession.setActive(true)
        } catch {
            print("RTCAudioSession config failed:", error)
        }
        audioSession.unlockForConfiguration()
     
        print("WebRTC factory + audio session initialized (stable)")
    }
    
    // MARK: - START
    func start() {
        DispatchQueue.main.async { [weak self] in
            self?.initRenderers()
        }
        
        getIceServersAndStart()
    }
    
    // MARK: - RENDERERS
    private func initRenderers() {
        if let localView = localRenderer as? RTCMTLVideoView {
            localView.videoContentMode = .scaleAspectFill
            localView.isHidden = false
        } else if let localView = localRenderer as? RTCEAGLVideoView {
            localView.contentMode = .scaleAspectFill
            localView.isHidden = false
        }
        
        if let remoteView = remoteRenderer as? RTCMTLVideoView {
            remoteView.videoContentMode = .scaleAspectFill
        } else if let remoteView = remoteRenderer as? RTCEAGLVideoView {
            remoteView.contentMode = .scaleAspectFill
        }
    }

    
    private func getIceServersAndStart() {
        xirsysViewModel.getIceServerAPI { [weak self] result in
            guard let self = self else { return }

            switch result {
            case .success(let servers):
                print("ICE servers received:", servers)
                self.iceServers = servers
                self.startLocalAndPeer()

            case .failure(let error):
                print("ICE fetch failed:", error)
                
                // fallback
                self.iceServers = xirsysViewModel.optionalIceServer
                self.startLocalAndPeer()
            }
        }
    }

    private func startLocalAndPeer() {
        DispatchQueue.global().async { [weak self] in
            guard let self = self else { return }

            self.startLocalMedia()
            self.initPeerConnection()
            print("WebRTC start complete (ICE ready)")
        }
    }

    private func startLocalMedia() {
        
        // AUDIO
        audioSource = peerConnectionFactory.audioSource(with: RTCMediaConstraints(mandatoryConstraints: nil, optionalConstraints: nil))
       
        localAudioTrack = peerConnectionFactory.audioTrack(with: audioSource!, trackId: "AUDIO_TRACK")
        
        // VIDEO
        videoSource = peerConnectionFactory.videoSource()
        
        let capturer = RTCCameraVideoCapturer(delegate: videoSource!)
        
        if #available(iOS 16.0, *) {
            if capturer.captureSession.isMultitaskingCameraAccessSupported {
                capturer.captureSession.isMultitaskingCameraAccessEnabled = true
                print("MultiTasking Camera Access Enabled")
            }
        }
        
        videoCapturer = capturer
        
        guard let camera = RTCCameraVideoCapturer.captureDevices().first(where: { $0.position == .front}) else { return }
        
        let format = RTCCameraVideoCapturer.supportedFormats(for: camera).first { format in
                let d = CMVideoFormatDescriptionGetDimensions(format.formatDescription)
                return d.width == 640 && d.height == 480
            } ?? RTCCameraVideoCapturer.supportedFormats(for: camera).first!
       
        
        capturer.startCapture(with: camera,format: format,fps: 30)
        self.mirrorLocalVideo(shouldMirror: true)
        localVideoTrack = peerConnectionFactory.videoTrack(with: videoSource!,trackId: "VIDEO_TRACK")
    
        if callType == .audio {
            localVideoTrack?.isEnabled = false
        }
        localVideoTrack?.add(localRenderer)
        
        print("iOS camera started ONCE (stable)")
        
    }

    
    // MARK: - PEER CONNECTION
    private func initPeerConnection() {
        let config = RTCConfiguration()
        
        config.iceServers = iceServers
        config.iceTransportPolicy = .all
        config.sdpSemantics = .unifiedPlan
        config.continualGatheringPolicy = .gatherContinually
        config.tcpCandidatePolicy = .enabled
        config.bundlePolicy = .maxBundle
        config.rtcpMuxPolicy = .require
        
        let constraints = RTCMediaConstraints(mandatoryConstraints: nil, optionalConstraints: ["DtlsSrtpKeyAgreement":"true"])
        peerConnection = peerConnectionFactory.peerConnection(with: config, constraints: constraints, delegate: self)
        
        if let audioTrack = localAudioTrack {
            peerConnection?.add(audioTrack, streamIds: [STREAM_ID])
        }

        
        if let videoTrack = localVideoTrack {
            peerConnection?.add(videoTrack, streamIds: [STREAM_ID])
        }
        
        isPeerReady = true
        
        // Apply queued offer if any
        if let queuedOffer = queuedRemoteOffer {
            queuedRemoteOffer = nil
            setRemoteOfferAndAnswer(offerSdp: queuedOffer)
        }
        
        // Flush pending ICE
        pendingIce.forEach { peerConnection?.add($0) }
        pendingIce.removeAll()
    }
    
    
    // MARK: - ICE
    func addIce(candidate: RTCIceCandidate) {
        if peerConnection?.remoteDescription == nil {
            pendingIce.append(candidate)
        } else {
            peerConnection?.add(candidate)
        }
    }
    
    private func flushIce() {
        pendingIce.forEach { peerConnection?.add($0) }
        pendingIce.removeAll()
    }
    
    // MARK: - SDP
    func createOffer() {
        
        ensureVideoTransceiver()
        
        let constraints = RTCMediaConstraints(
            mandatoryConstraints: ["OfferToReceiveAudio": "true", "OfferToReceiveVideo": "true"], optionalConstraints: nil )
     
        // ADD VIDEO TRANSCEIVER ONLY ONCE
        if callType == .video && !videoTransceiverAdded {
            let initDirection = RTCRtpTransceiverInit()
            initDirection.direction = .sendRecv
            peerConnection?.addTransceiver(of: .video, init: initDirection)
            videoTransceiverAdded = true
        }
     
        peerConnection?.offer(for: constraints) { [weak self] sdp, _ in
            guard let self = self, let sdp = sdp else { return }
         
            let fixedSDP = self.preferH264BaselineOnly(sdp: sdp.sdp)
            let newSDP = RTCSessionDescription(type: sdp.type, sdp: fixedSDP)
                  
            self.peerConnection?.setLocalDescription(newSDP, completionHandler: { _ in })
            SocketIOManager.sharedInstance.callSendOfferWebRtcEmtr(callId: self.callId, to: self.remoteUserId, offer: newSDP)
        }
    }
    
    func restartIceIfNeeded() {
        
        // SAFETY GUARDS (CRITICAL)
           if iceRestartInProgress { return }
           guard let peerConnection = peerConnection else { return }
           if !isPeerReady { return }

           iceRestartInProgress = true
           print("🔁 ICE restart triggered")
        
        
        let constraints = RTCMediaConstraints(mandatoryConstraints: ["IceRestart": "true"],optionalConstraints: nil)
        
        peerConnection.offer(for: constraints) { [weak self] sdp, error in
            guard let self = self else { return }
            
            if let error = error {
                print(" ICE restart offer failed: \(error.localizedDescription)")
                self.iceRestartInProgress = false
                return
            }
            
            guard let sdp = sdp else {
                self.iceRestartInProgress = false
                return
            }
            
            let fixedSDP = self.preferH264BaselineOnly(sdp: sdp.sdp)
            let newSDP = RTCSessionDescription(type: sdp.type, sdp: fixedSDP)
                  
            self.peerConnection?.setLocalDescription(newSDP) { erorr in
                
                if let error = error {
                    print("setLocalDescription failed: \(error.localizedDescription)")
                    self.iceRestartInProgress = false
                    return
                }
                
                SocketIOManager.sharedInstance.callSendOfferWebRtcEmtr(callId: self.callId, to: self.remoteUserId, offer: newSDP)
                print("ICE restart OFFER sent")
            }
        }
    }

    
    private func ensureVideoTransceiver() {
        guard callType == .video,
              let pc = peerConnection else {
            print("ensureVideoTransceiver return----")
            return
        }
     
        let hasVideoTransceiver = pc.transceivers.contains {
            $0.mediaType == .video
        }
     
        if !hasVideoTransceiver {
            let initDirection = RTCRtpTransceiverInit()
            initDirection.direction = .sendRecv
            pc.addTransceiver(of: .video, init: initDirection)
            print("iOS video transceiver added")
        }
    }
    
    
    func preferH264BaselineOnly(sdp: String) -> String {
        var lines = sdp.components(separatedBy: "\n")
     
        var baselinePayloads: [String] = []
        var allowedPayloads = Set<String>()
        var mLineIndex: Int?
     
        // 1️⃣ Find baseline H264 payloads from fmtp
        for line in lines {
            if line.hasPrefix("a=fmtp:"),
               line.contains("profile-level-id=42e") {
     
                let payload = line
                    .replacingOccurrences(of: "a=fmtp:", with: "")
                    .split(separator: " ")
                    .first!
     
                baselinePayloads.append(String(payload))
                allowedPayloads.insert(String(payload))
            }
        }
     
        if baselinePayloads.isEmpty {
            print("❌ No H264 Baseline found – SDP unchanged")
            return sdp
        }
     
        // 2️⃣ Find m=video line
        for (i, line) in lines.enumerated() {
            if line.hasPrefix("m=video") {
                mLineIndex = i
                break
            }
        }
     
        // 3️⃣ Rewrite m=video to ONLY baseline
        if let index = mLineIndex {
            let parts = lines[index].split(separator: " ")
            let header = parts.prefix(3) // m=video 9 UDP/TLS/RTP/SAVPF
            let newLine = (header + baselinePayloads.map { Substring($0) })
                .joined(separator: " ")
            lines[index] = newLine
        }
     
        // 4️⃣ Remove all other video codecs (H264 high, VP8, RTX, RED, FEC)
        lines = lines.filter { line in
            if line.hasPrefix("a=rtpmap:")
                || line.hasPrefix("a=fmtp:")
                || line.hasPrefix("a=rtcp-fb:") {
     
                let payload = line
                    .split(separator: " ")
                    .first!
                    .replacingOccurrences(of: "a=rtpmap:", with: "")
                    .replacingOccurrences(of: "a=fmtp:", with: "")
                    .replacingOccurrences(of: "a=rtcp-fb:", with: "")
     
                return allowedPayloads.contains(payload)
            }
            return true
        }
     
        return lines.joined(separator: "\n")
    }
    
    func setRemoteOfferAndAnswer(offerSdp: String) {
        guard isPeerReady, let peerConnection = peerConnection else {
            queuedRemoteOffer = offerSdp
            return
        }
     
        ensureVideoTransceiver()
        
        let offer = RTCSessionDescription(type: .offer, sdp: offerSdp)
     
        peerConnection.setRemoteDescription(offer) { [weak self] _ in
            guard let self = self else { return }
     
            self.flushIce()
     
            let constraints = RTCMediaConstraints(
                mandatoryConstraints: ["OfferToReceiveAudio": "true","OfferToReceiveVideo": "true"],
                optionalConstraints: nil)
     
            peerConnection.answer(for: constraints) { answer, _ in
                guard let answer = answer else { return }
                peerConnection.setLocalDescription(answer) { _ in }
     
                SocketIOManager.sharedInstance.callSendAnswerWebRtcEmtr(callId: self.callId, to: self.remoteUserId, answer: answer)
            }
        }
    }
    
    func setRemoteAnswer(answerSdp: String) {
        let answer = RTCSessionDescription(type: .answer, sdp: answerSdp)
        peerConnection?.setRemoteDescription(answer) { [weak self] _ in
            guard let self = self else { return }
            self.flushIce()
            self.iceRestartInProgress = false
        }
    }
    
    // MARK: - CONTROLS
    func mute(_ mute: Bool) {
        localAudioTrack?.isEnabled = !mute
    }
    
    func enableVideo(_ enable: Bool) {
        localVideoTrack?.isEnabled = enable
    }
    
    func switchCamera() {
        DispatchQueue.main.async {
            guard let capturer = self.videoCapturer as? RTCCameraVideoCapturer else { return }
            
            guard capturer.captureSession.isRunning else {
                print("Capture session not running")
                return
            }
            let session = capturer.captureSession
            
            guard let currentInput = session.inputs.first as? AVCaptureDeviceInput else { return }
            
            let newPosition: AVCaptureDevice.Position = currentInput.device.position == .front ? .back : .front
            
            guard let newDevice = RTCCameraVideoCapturer.captureDevices()
                .first(where: { $0.position == newPosition }) else { return }
            
            do {
                let newInput = try AVCaptureDeviceInput(device: newDevice)
                
                session.beginConfiguration()
                session.removeInput(currentInput)
                
                if session.canAddInput(newInput) {
                    session.addInput(newInput)
                }
                session.commitConfiguration()
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    self.mirrorLocalVideo(shouldMirror: newPosition == .front ? true : false)
                }
                
            } catch {
                print("Camera switch failed:", error)
            }
        }
    }
    
    // MARK: - RELEASE
    func releaseResources() {
        localAudioTrack?.isEnabled = false
        localVideoTrack?.isEnabled = false
        peerConnection?.close()
        peerConnection = nil
        
        videoCapturer = nil
        audioSource = nil
        videoSource = nil
        localAudioTrack = nil
        localVideoTrack = nil
        
        // Reset AVAudioSession
        let session = AVAudioSession.sharedInstance()
        try? session.setActive(false)
        try? session.setCategory(.playAndRecord, options: [.defaultToSpeaker])
    }
}

// MARK: - PeerConnection Delegate
extension WebRtcClient: RTCPeerConnectionDelegate {

    func peerConnection(_ peerConnection: RTCPeerConnection, didAdd rtpReceiver: RTCRtpReceiver, streams: [RTCMediaStream]) {
        
        if let videoTrack = rtpReceiver.track as? RTCVideoTrack {
                DispatchQueue.main.async {
                    self.remoteVideoTrack = videoTrack
                    self.remoteVideoTrack?.isEnabled = true
                    self.remoteVideoTrack?.add(self.remoteRenderer)
                    print("Remote video attached (fullscreen + PiP)")
                }
            }
    }
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didChange stateChanged: RTCSignalingState) {}
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didAdd stream: RTCMediaStream) {}
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didRemove stream: RTCMediaStream) {}
    
    func peerConnectionShouldNegotiate(_ peerConnection: RTCPeerConnection) {}
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCIceConnectionState) {
        if newState == .connected || newState == .completed {
            DispatchQueue.main.async { [weak self] in
                self?.forceSpeakerForVideoCall()
                self?.onConnected()
                self?.iceRestartInProgress = false
            }
        } else if newState == .failed || newState == .disconnected {
            self.restartIceIfNeeded()
        }
    }
   
    func peerConnection(_ peerConnection: RTCPeerConnection, didChange newState: RTCIceGatheringState) {}
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didGenerate candidate: RTCIceCandidate) {
        SocketIOManager.sharedInstance.callSendCandidateWebRtcEmtr(callId: callId, to: remoteUserId, candidate: candidate)
    }
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didChangeStandardizedIceConnectionState newState: RTCIceConnectionState) { }
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didRemove rtpReceiver: RTCRtpReceiver) {
        if rtpReceiver.track is RTCVideoTrack {
            print("Remote video track removed")
        }
    }
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didRemove candidates: [RTCIceCandidate]) {}
    
    func peerConnection(_ peerConnection: RTCPeerConnection, didOpen dataChannel: RTCDataChannel) {}
}

extension WebRtcClient {
    
    func mirrorLocalVideo(shouldMirror: Bool) {
        DispatchQueue.main.async {
            if let localView = self.localRenderer as? UIView {
                if shouldMirror {
                    localView.transform = CGAffineTransform(scaleX: -1, y: 1)
                } else {
                    localView.transform = .identity
                }
            }
        }
    }
        
    func speakerOn() {
        audioQueue.async {
            self.audioSession.lockForConfiguration()
            try? self.audioSession.overrideOutputAudioPort(.speaker)
            self.audioSession.unlockForConfiguration()
        }
    }

    func speakerOff() {
        audioQueue.async {
            self.audioSession.lockForConfiguration()
            try? self.audioSession.overrideOutputAudioPort(.none)
            self.audioSession.unlockForConfiguration()
        }
    }

    private func forceSpeakerForVideoCall() {
        guard callType == .video else { return }

        audioQueue.async {
            self.audioSession.lockForConfiguration()
            do {
                try self.audioSession.setCategory(
                    AVAudioSession.Category.playAndRecord.rawValue,
                    with: [.defaultToSpeaker, .allowBluetoothHFP, .allowBluetoothA2DP]
                )
                try self.audioSession.overrideOutputAudioPort(.speaker)
                try self.audioSession.setActive(true)
                print("Speaker forced for VIDEO call")
            } catch {
                print("Failed to force speaker:", error)
            }
            self.audioSession.unlockForConfiguration()
        }
    }

    
}
