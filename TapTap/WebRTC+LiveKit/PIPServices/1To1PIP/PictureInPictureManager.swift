//
//  PictureInPictureManager.swift
//  TapTap
//
//  Created by cqlm2 on 09/12/25.
//


import UIKit
import AVFoundation
import AVKit
import WebRTC

protocol PictureInPictureManagerDelegate: AnyObject {
    func willStartPictureInPicture()
    func willStopPictureInPicture()
}

extension PictureInPictureManagerDelegate {
    func willStartPictureInPicture() {}
    func willStopPictureInPicture() {}
}

class PictureInPictureManager: NSObject {
    
    var isActive: Bool {
        get {
            return pipVC?.isPictureInPictureActive ?? false
        }
    }
    var placeHolderName: String?
    var callVC: WebRTCVideoCallVC?
    var pipVC: AVPictureInPictureController?
    weak var delegate: PictureInPictureManagerDelegate?
    private var pipContainerView: PiPContainerView?
    
    static let shared = PictureInPictureManager()
    
    func setupPip(sourceView: UIView) {
        if let _ = pipVC {
            destroy()
        }
        
        if AVPictureInPictureController.isPictureInPictureSupported() {
            let callViewController = AVPictureInPictureVideoCallViewController()
            
            callViewController.preferredContentSize = CGSize(width: 130, height: 160)
            
            let pipContentSource = AVPictureInPictureController.ContentSource(activeVideoCallSourceView: sourceView, contentViewController: callViewController)
            
            let pipController = AVPictureInPictureController(contentSource: pipContentSource)
            pipController.canStartPictureInPictureAutomaticallyFromInline = true
            pipController.delegate = self
            pipVC = pipController
            
            NotificationCenter.default.addObserver(self, selector: #selector(handleNotification), name: UIApplication.didBecomeActiveNotification, object: nil)
            NotificationCenter.default.addObserver(self, selector: #selector(handleNotification), name: UIApplication.didEnterBackgroundNotification, object: nil)
        } else {
            print("PIP not available")
        }
    }
    
    @objc func handleNotification(notification: NSNotification) {
        if notification.name == UIApplication.didBecomeActiveNotification {
            if !isActive {
                stopPiP()
            }
        }
    }
    
    private func startPIPWithView(view: UIView) {
        pipContainerView?.removeFromSuperview()
        
        let container = PiPContainerView(frame: .zero)
        pipContainerView = container
        
        view.addSubview(container)
        container.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            container.topAnchor.constraint(equalTo: view.topAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
        
        // Attach live WebRTC remote track
        container.updateVideoTracks(remote: WebRtcCallManager.shared.webRtcClient?.remoteVideoTrack)

    }
    
    func updateGroupPiPTrack(_ track: RTCVideoTrack?) {
        DispatchQueue.main.async {
            self.pipContainerView?.updateVideoTracks(remote: track)
        }
    }

    
    
    func stopPiP() {
        if AVPictureInPictureController.isPictureInPictureSupported() {
            guard let pipVC = pipVC else { return }
            if pipVC.isPictureInPictureActive {
                pipVC.stopPictureInPicture()
            }
        }
    }
    
    func startPip() {
        if AVPictureInPictureController.isPictureInPictureSupported() {
            guard let pipVC = pipVC else { return }
            pipVC.startPictureInPicture()
        }
    }
    
    func destroy() {
        stopPiP()
        pipContainerView?.removeFromSuperview()
        pipContainerView = nil
        pipVC?.contentSource = nil
        pipVC = nil
    }
    
}

extension PictureInPictureManager: AVPictureInPictureControllerDelegate {
    func pictureInPictureControllerWillStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        if AVPictureInPictureController.isPictureInPictureSupported() {
            let vc = pictureInPictureController.contentSource?.activeVideoCallContentViewController
            guard let vc = vc else { return }
            startPIPWithView(view: vc.view)
        }
        delegate?.willStartPictureInPicture()
    }
    
    func pictureInPictureControllerDidStartPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        debugPrint("pictureInPictureControllerDidStartPictureInPicture")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) { [weak self] in
                self?.pipContainerView?.updateVideoTracks(remote: WebRtcCallManager.shared.webRtcClient?.remoteVideoTrack)
        }
        
    }
    
    func pictureInPictureControllerWillStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        delegate?.willStopPictureInPicture()
        debugPrint("pictureInPictureControllerWillStopPictureInPicture")
    }
    
    func pictureInPictureControllerDidStopPictureInPicture(_ pictureInPictureController: AVPictureInPictureController) {
        pipContainerView?.removeFromSuperview()
        pipContainerView = nil
        debugPrint("pictureInPictureControllerDidStopPictureInPicture")
    }
    
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, failedToStartPictureInPictureWithError error: Error) {
        debugPrint("failedToStartPictureInPictureWithError")
    }
    
    func pictureInPictureController(_ pictureInPictureController: AVPictureInPictureController, restoreUserInterfaceForPictureInPictureStopWithCompletionHandler completionHandler: @escaping (Bool) -> Void) {
        debugPrint("restoreUserInterfaceForPictureInPictureStopWithCompletionHandler")
        completionHandler(true)
    }
}


class PiPContainerView: UIView {
    private let remoteVideoView: PiPVideoView
    private var remoteTrack: RTCVideoTrack?
    
    override init(frame: CGRect) {
        remoteVideoView = PiPVideoView(frame: .zero)
        super.init(frame: frame)
        
        setupViews()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupViews() {
        // Add video views with remote first (as background)
        addSubview(remoteVideoView)
        
        // Configure views
        remoteVideoView.translatesAutoresizingMaskIntoConstraints = false
        
        // Set up constraints
        NSLayoutConstraint.activate([
            // Remote video view (full screen)
            remoteVideoView.leadingAnchor.constraint(equalTo: leadingAnchor),
            remoteVideoView.trailingAnchor.constraint(equalTo: trailingAnchor),
            remoteVideoView.topAnchor.constraint(equalTo: topAnchor),
            remoteVideoView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
        ])
        
        // Set background colors
        backgroundColor = .black
        remoteVideoView.backgroundColor = .black
    }
    
    func forceShowPlaceholder() {
        remoteVideoView.showPlaceholder()
    }
    
    func updateVideoTracks(remote: RTCVideoTrack?) {
        DispatchQueue.main.async {
            if let remote = remote {
                self.remoteTrack = remote
                self.remoteVideoView.addVideoTrack(remote)
            } else {
                self.remoteVideoView.showPlaceholder()
            }
        }
    }

    
    
    deinit {
        remoteVideoView.removeCurrentTrack()
    }
}

class PiPVideoView: UIView {
    private var frameProcessor: PiPFrameProcessor?
    private var currentTrack: RTCVideoTrack?
    private var displayLayer: AVSampleBufferDisplayLayer?
    
    private var isRendering = false
    private var isActive = true
    
    var pipView: VideoPipView?
    
    override class var layerClass: AnyClass {
        return AVSampleBufferDisplayLayer.self
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        
        displayLayer = layer as? AVSampleBufferDisplayLayer
        displayLayer?.videoGravity = .resizeAspectFill
        displayLayer?.backgroundColor = CGColor(gray: 0, alpha: 1)
        
        setupPlaceholder()
        if let displayLayer = displayLayer {
            displayLayer.videoGravity = .resizeAspectFill
            displayLayer.flushAndRemoveImage()
            
            // Set real-time properties
            if #available(iOS 13.0, *) {
                displayLayer.preventsDisplaySleepDuringVideoPlayback = true
            }
            
            // Create frame processor immediately
            frameProcessor = PiPFrameProcessor(displayLayer: displayLayer)
            frameProcessor?.onVideoStateChanged = { [weak self] isVideoOn in
                self?.setPlaceholderVisible(!isVideoOn)
            }
        }
        
        backgroundColor = .black
        isOpaque = true
    }
    
    func showPlaceholder() {
        displayLayer?.flushAndRemoveImage()
        pipView?.isHidden = false
    }
    
    private func setPlaceholderVisible(_ visible: Bool) {
        DispatchQueue.main.async {
            self.pipView?.isHidden = !visible

            if visible {
                self.displayLayer?.flushAndRemoveImage()
            }
        }
    }

    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    
    private func setupPlaceholder() {
        pipView?.removeFromSuperview()

        let view = VideoPipView(frame: .zero, placeHolderName: PictureInPictureManager.shared.placeHolderName ?? "")
        view.isEnablePreview = false
        view.translatesAutoresizingMaskIntoConstraints = false
        view.contentMode = .scaleAspectFill
        view.clipsToBounds = true
        view.isHidden = true
        
        addSubview(view)
        var transform = CGAffineTransform(rotationAngle: .pi/2)
        transform = transform.scaledBy(x: 1, y: -1)
        view.transform = transform
        NSLayoutConstraint.activate([
            view.leadingAnchor.constraint(equalTo: leadingAnchor),
            view.trailingAnchor.constraint(equalTo: trailingAnchor),
            view.topAnchor.constraint(equalTo: topAnchor),
            view.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])

        self.pipView = view
        self.layoutIfNeeded()
    }


    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        
        displayLayer?.frame = bounds
        displayLayer?.videoGravity = .resizeAspectFill
        
        displayLayer?.setAffineTransform(.identity)
        
        
        let transform = CGAffineTransform(rotationAngle: .pi / 2)
                .scaledBy(x: 1, y: -1)

        displayLayer?.setAffineTransform(transform)
        CATransaction.commit()
        pipView?.frame = bounds
        
        // Re-enable track after layout
        if let currentTrack = currentTrack {
            currentTrack.isEnabled = true
        }
    }
    
    
    func addVideoTrack(_ track: RTCVideoTrack) {
        removeCurrentTrack()
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }
            
            self.isActive = true
            track.isEnabled = true
            
            if let frameProcessor = self.frameProcessor {
                track.add(frameProcessor)
                self.currentTrack = track
            }
        }
    }
    
    func removeCurrentTrack() {
        guard !isRendering else { return }
        isRendering = true
        
        DispatchQueue.main.async { [weak self] in
            guard let self = self else {
                self?.isRendering = false
                return
            }
            
            if let currentTrack = self.currentTrack,
               let frameProcessor = self.frameProcessor {
                currentTrack.remove(frameProcessor)
                self.currentTrack = nil
            }
            
            self.displayLayer?.flushAndRemoveImage()
            self.isRendering = false
        }
    }
    
    deinit {
        removeCurrentTrack()
    }
}


class PiPFrameProcessor: NSObject, RTCVideoRenderer {
    private weak var sampleBufferDisplayLayer: AVSampleBufferDisplayLayer?
    private var pixelBufferPool: CVPixelBufferPool?
    private var currentSize: CGSize = .zero
    private let maxFrameRate: Int32 = 20
    
    private let frameQueue = DispatchQueue(label: "com.TapTap.rtc.frame", qos: .userInteractive)
    private let processingQueue = DispatchQueue(label: "com.TapTap.rtc.processing", qos: .userInteractive)
    private var frameBuffer: RTCVideoFrame?
    private var isProcessing = false
    
    var onVideoStateChanged: ((Bool) -> Void)?
    private var identicalFrameCount = 0
    private var lastLumaChecksum: UInt32 = 0
    private var isVideoOffNotified = false
    private let offThreshold = 10
    
    init(displayLayer: AVSampleBufferDisplayLayer) {
        super.init()
        self.sampleBufferDisplayLayer = displayLayer
    }
    
    func setSize(_ size: CGSize) {
        currentSize = size
        setupPixelBufferPool(with: size)
    }
    
    private func transformForRotation(_ rotation: RTCVideoRotation) -> CGAffineTransform {
        switch rotation {
        case ._90:
            return CGAffineTransform(rotationAngle: .pi / 2)
        case ._180:
            return CGAffineTransform(rotationAngle: .pi)
        case ._270:
            return CGAffineTransform(rotationAngle: -.pi / 2)
        default:
            return .identity
        }
    }

    
    
    private func setupPixelBufferPool(with size: CGSize) {
        let width = Int(size.width)
        let height = Int(size.height)
        
        let poolAttributes = [kCVPixelBufferPoolMinimumBufferCountKey as String: 3]
        let pixelAttributes = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferWidthKey as String: width,
            kCVPixelBufferHeightKey as String: height,
            kCVPixelBufferIOSurfacePropertiesKey as String: [:],
            kCVPixelBufferMetalCompatibilityKey as String: true
        ] as [String : Any]
        
        CVPixelBufferPoolCreate(kCFAllocatorDefault,
                                poolAttributes as CFDictionary,
                                pixelAttributes as CFDictionary,
                                &pixelBufferPool)
    }
    
    
    
    
    func renderFrame(_ frame: RTCVideoFrame?) {
        guard let frame = frame else { return }
       
        frameQueue.async { [weak self] in
            self?.processNewFrame(frame)
        }
    }
    
    
    private func processNewFrame(_ frame: RTCVideoFrame) {
        frameBuffer = frame

        if let buffer = getPixelBuffer(from: frame) {
            let checksum = lumaChecksum(pixelBuffer: buffer)

            if checksum == lastLumaChecksum {
                identicalFrameCount += 1
            } else {
                identicalFrameCount = 0
                lastLumaChecksum = checksum

                // Video resumed
                if isVideoOffNotified {
                    isVideoOffNotified = false
                    DispatchQueue.main.async {
                        self.onVideoStateChanged?(true)
                    }
                }
            }

            if identicalFrameCount > offThreshold, !isVideoOffNotified {
                isVideoOffNotified = true
                DispatchQueue.main.async {
                    self.onVideoStateChanged?(false)
                }
            }
        }

        if !isProcessing {
            processNextFrame()
        }
    }

    
    func lumaChecksum(pixelBuffer: CVPixelBuffer) -> UInt32 {
        CVPixelBufferLockBaseAddress(pixelBuffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(pixelBuffer, .readOnly) }

        let width = CVPixelBufferGetWidth(pixelBuffer)
        let height = CVPixelBufferGetHeight(pixelBuffer)
        let bytesPerRow = CVPixelBufferGetBytesPerRow(pixelBuffer)

        let base = CVPixelBufferGetBaseAddress(pixelBuffer)!.assumingMemoryBound(to: UInt8.self)

        var sum: UInt32 = 0
        for y in stride(from: 0, to: height, by: 4) {
            for x in stride(from: 0, to: width * 4, by: 16) {
                sum += UInt32(base[y * bytesPerRow + x])
            }
        }
        return sum
    }

    
    
    private func processNextFrame() {
        guard !isProcessing,
              let frame = frameBuffer,
              let displayLayer = sampleBufferDisplayLayer else { return }
        
        isProcessing = true
        
        processingQueue.async { [weak self] in
            guard let self = self else { return }
            
            autoreleasepool {
                if let pixelBuffer = self.getPixelBuffer(from: frame),
                   let sampleBuffer = self.createSampleBuffer(from: pixelBuffer) {
                    DispatchQueue.main.async {
                        
                        CATransaction.begin()
                        CATransaction.setDisableActions(true)
                        displayLayer.enqueue(sampleBuffer)
                        CATransaction.commit()
                        
                        self.isProcessing = false
                        
                        // Process next frame if available
                        if self.frameBuffer !== frame {
                            self.processNextFrame()
                        }
                    }
                } else {
                    self.isProcessing = false
                }
            }
        }
    }
    
    
    private func createSampleBuffer(from pixelBuffer: CVPixelBuffer) -> CMSampleBuffer? {
        var sampleBuffer: CMSampleBuffer?
        
        // Use more precise timing
        var timing = CMSampleTimingInfo()
        timing.presentationTimeStamp = CMTime(seconds: CACurrentMediaTime(), preferredTimescale: 90000)
        timing.duration = CMTime(value: 1, timescale: Int32(maxFrameRate))
        timing.decodeTimeStamp = .invalid
        
        var formatDesc: CMFormatDescription?
        CMVideoFormatDescriptionCreateForImageBuffer(allocator: kCFAllocatorDefault,
                                                     imageBuffer: pixelBuffer,
                                                     formatDescriptionOut: &formatDesc)
        
        if let formatDesc = formatDesc {
            CMSampleBufferCreateForImageBuffer(allocator: kCFAllocatorDefault,
                                               imageBuffer: pixelBuffer,
                                               dataReady: true,
                                               makeDataReadyCallback: nil,
                                               refcon: nil,
                                               formatDescription: formatDesc,
                                               sampleTiming: &timing,
                                               sampleBufferOut: &sampleBuffer)
        }
        
        return sampleBuffer
    }
    
    private func getPixelBuffer(from frame: RTCVideoFrame) -> CVPixelBuffer? {
        if let cvBuffer = frame.buffer as? RTCCVPixelBuffer {
            return cvBuffer.pixelBuffer
        }
        
        else if let i420Buffer = frame.buffer as? RTCI420Buffer {
            return createPixelBuffer(from: i420Buffer, width: Int(frame.width), height: Int(frame.height))
           
        }
        return nil
    }
    
    private func createPixelBuffer(from i420Buffer: RTCI420Buffer, width: Int, height: Int) -> CVPixelBuffer? {
        var pixelBuffer: CVPixelBuffer?
        let attrs = [
            kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_32BGRA,
            kCVPixelBufferMetalCompatibilityKey as String: true,
            kCVPixelBufferIOSurfacePropertiesKey as String: [:]
        ] as [String: Any]
        
        let status = CVPixelBufferCreate(kCFAllocatorDefault,
                                         width,
                                         height,
                                         kCVPixelFormatType_32BGRA,
                                         attrs as CFDictionary,
                                         &pixelBuffer)
        
        guard status == kCVReturnSuccess, let buffer = pixelBuffer else {
            return nil
        }
        
        CVPixelBufferLockBaseAddress(buffer, [])
        
        let yData = i420Buffer.dataY
        let uData = i420Buffer.dataU
        let vData = i420Buffer.dataV
        let yStride = Int(i420Buffer.strideY)
        let uStride = Int(i420Buffer.strideU)
        _ = Int(i420Buffer.strideV)
        
        guard let baseAddress = CVPixelBufferGetBaseAddress(buffer) else {
            CVPixelBufferUnlockBaseAddress(buffer, [])
            return nil
        }
        
        let bytesPerRow = CVPixelBufferGetBytesPerRow(buffer)
        let bgraBuffer = baseAddress.assumingMemoryBound(to: UInt8.self)
        
        for row in 0..<height {
            for col in 0..<width {
                let yIndex = row * yStride + col
                let uvIndex = (row / 2) * uStride + (col / 2)
                
                let y = Int(yData[yIndex])
                let u = Int(uData[uvIndex]) - 128
                let v = Int(vData[uvIndex]) - 128
                
                // YUV to RGB conversion
                var r = (y * 298 + v * 409 + 128) >> 8
                var g = (y * 298 - u * 100 - v * 208 + 128) >> 8
                var b = (y * 298 + u * 516 + 128) >> 8
                
                // Clamp values
                r = max(0, min(255, r))
                g = max(0, min(255, g))
                b = max(0, min(255, b))
                
                let pixelOffset = row * bytesPerRow + col * 4
                
                // BGRA format
                bgraBuffer[pixelOffset + 0] = UInt8(b)     // B
                bgraBuffer[pixelOffset + 1] = UInt8(g)     // G
                bgraBuffer[pixelOffset + 2] = UInt8(r)     // R
                bgraBuffer[pixelOffset + 3] = 255          // A
            }
        }
        
        CVPixelBufferUnlockBaseAddress(buffer, [])
        return buffer
    }
    
    deinit {
        pixelBufferPool = nil
        sampleBufferDisplayLayer?.flushAndRemoveImage()
    }
}
