//
//  GroupChatVC+MediaPick.swift
//  TapTap
//
//  Created by cqlm2 on 27/10/25.
//

import AudioToolbox
import AVFAudio
import AVFoundation
import AVKit
import IQAudioRecorderController
import MobileCoreServices
import PDFKit
import SafariServices
import UniformTypeIdentifiers
import UIKit

extension GroupChatVC: SFSafariViewControllerDelegate {
    
    func safariViewControllerDidFinish(_ controller: SFSafariViewController) {
        controller.dismiss(animated: true)
    }
    
}

extension GroupChatVC {
    
    func openMediaPicker() {
        imagePickerClass(true, false, true).showPicker(self, videoDuration: 60) { [weak self] image, type, url, mediaType, duration in
            guard let self = self,
                  let senderId = Store.userDetails?.id, let groupId = self.groupId, groupId != 0 else { return }
            
            switch type {
            case "image":
                self.sendImage(image, groupId: groupId, senderId: senderId)
            case "video":
                self.sendVideo(from: url, groupId: groupId, senderId: senderId)
            default:
                print("Unsupported media type: \(type)")
            }
        }
    }
    
    
    func openDocumentPicker() {
        let documentPicker = UIDocumentPickerViewController(forOpeningContentTypes: [UTType.pdf],asCopy: true)
        documentPicker.delegate = self
        documentPicker.modalPresentationStyle = .formSheet
        self.present(documentPicker, animated: true, completion: nil)
    }
    
    func openAudioRecorder() {
        let recorderVC = IQAudioRecorderViewController()
        recorderVC.delegate = self
        recorderVC.maximumRecordDuration = 60
        recorderVC.allowCropping = false
        recorderVC.title = NSLocalizedString("Record", comment: "")
        
        self.presentBlurredAudioRecorderViewControllerAnimated(recorderVC)
    }
    
}

extension GroupChatVC {
    private func sendVideo(from url: URL, groupId: Int,senderId: Int) {
        let maxSizeInBytes = 50 * 1024 * 1024 // 50 MB
        let fileManager = FileManager.default
        
        do {
            // Check file size
            let fileSize = try fileManager.attributesOfItem(atPath: url.path)[.size] as? NSNumber ?? 0
            if fileSize.intValue > maxSizeInBytes {
                CommonUtilities.shared.showAlert(message: NSLocalizedString("Video too large. Please select a video under 50 MB.", comment: ""))
                return
            }
            
            // Read video data
            let videoData = try Data(contentsOf: url, options: .mappedIfSafe)
            
            // Save to Documents/Videos
            guard let fileName = VideoHelper.saveVideo(data: videoData) else { return }
            
            let msgId = UUID().uuidString
            let timeStamp = Int64(Date().timeIntervalSince1970)
            
            var replyToID = ""
            
            if let replyObj = msgEditObj, let msgId = replyObj.id {
                if self.isMsgReply == true {
                    replyToID = msgId
                    self.msgEditObj = nil
                    self.isMsgReply = false
                    self.isMsgEdit = false
                    self.replyVw.isHidden = true
                    self.msgTextView.text = ""
                }
            }
            
            let messageData = GroupChatMessageModel(id: msgId, groupId: String(groupId), senderId: String(senderId), senderName: Store.userDetails?.name ?? appName, senderImage: Store.userDetails?.image ?? "", receiverId: "0", messageType: ChatMessageType.video.rawValue, message: "\u{25B6} Video", timestamp: timeStamp, deliveryStatus: 0, isFromCurrentUser: true, replyToId: replyToID)
            
            // Save message in Core Data (store filename)
            CoreDataHelper.shared.backgroundSaveGroupMessage(msgId: messageData.id, senderId: messageData.senderId, senderName: messageData.senderName, senderImage: messageData.senderImage, groupId: messageData.groupId, text: messageData.message, isSentByMe: messageData.isFromCurrentUser, msgType: messageData.messageType, timestamp: messageData.timestamp, replyToId: messageData.replyToId, groupVideo: fileName, groupMediaType: ChatMediaMsgType.video.rawValue) { [weak self] newMessage in
                guard let self = self, let newMessage = newMessage else { return }
                self.messageEntity.append(newMessage)
            }
            
            // Send via WebRTC
          //  let _ = GroupWebRtcManager.shared.sendFileBroadcast(msg: messageData, fileBytes: videoData, extensionStr: ".mp4")
            self.sendMailBoxMedia(msg: messageData, fileData: videoData, extensionStr: ".mp4", messageType: messageData.messageType)
            
        } catch {
            print("Error sending video:", error.localizedDescription)
        }
    }
    
    private func sendImage(_ image: UIImage, groupId: Int, senderId: Int) {
        let fileData = image.toData()
        let maxSizeInBytes = 10 * 1024 * 1024 //max size = 10 MB
        
        if fileData.count > maxSizeInBytes {
            print("Image size exceeds 10 MB (\(fileData.count / 1024 / 1024) MB)")
            CommonUtilities.shared.showAlert(message: NSLocalizedString("File too large please select an image under 10 MB.", comment: ""))
            return
        }
        
        let msgId = UUID().uuidString
        let timeStamp = Int64(Date().timeIntervalSince1970)
        var replyToID = ""
        
        if let replyObj = msgEditObj, let msgId = replyObj.id {
            if self.isMsgReply == true {
                replyToID = msgId
                self.msgEditObj = nil
                self.isMsgReply = false
                self.isMsgEdit = false
                self.replyVw.isHidden = true
                self.msgTextView.text = ""
            }
        }
        
        // Save in Core Data
        let messageData = GroupChatMessageModel(id: msgId, groupId: String(groupId), senderId: String(senderId), senderName: Store.userDetails?.name ?? appName, senderImage: Store.userDetails?.image ?? "", receiverId: "0", messageType: ChatMessageType.image.rawValue, message: "\u{2B12} Photo", timestamp: timeStamp, deliveryStatus: 0, isFromCurrentUser: true, replyToId: replyToID)
        
        CoreDataHelper.shared.backgroundSaveGroupMessage(msgId: messageData.id, senderId: messageData.senderId, senderName: messageData.senderName, senderImage: messageData.senderImage, groupId: messageData.groupId, text: messageData.message, isSentByMe: messageData.isFromCurrentUser, msgType: messageData.messageType , timestamp: messageData.timestamp, replyToId: messageData.replyToId, groupImage: fileData, groupMediaType: ChatMediaMsgType.image.rawValue) { [weak self] newMessage in
            guard let self = self, let newMessage = newMessage else { return }
            self.messageEntity.append(newMessage)
        }
        
        // Send via WebRTC
        
       // let _ = GroupWebRtcManager.shared.sendFileBroadcast(msg: messageData, fileBytes: fileData, extensionStr: ".png")
        self.sendMailBoxMedia(msg: messageData, fileData: fileData, extensionStr: ".png", messageType: messageData.messageType)
    }
    
    
}

//MARK: Pick Document For chat
extension GroupChatVC: UIDocumentPickerDelegate {
    
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        
        guard let fileURL = urls.first else {
            print("No file selected")
            return
        }
        
        // Access security-scoped resource (for iCloud or Files app)
        let didStartAccessing = fileURL.startAccessingSecurityScopedResource()
        defer {
            if didStartAccessing { fileURL.stopAccessingSecurityScopedResource() }
        }
        
        let fileName = fileURL.lastPathComponent
        let fileManager = FileManager.default
        let maxSizeInBytes = 10 * 1024 * 1024 // 10 MB limit
        
        do {
            // Check file size
            let fileAttributes = try fileManager.attributesOfItem(atPath: fileURL.path)
            if let fileSize = fileAttributes[.size] as? NSNumber,
               fileSize.intValue > maxSizeInBytes {
                let sizeInMB = Double(fileSize.intValue) / 1024.0 / 1024.0
                print("⚠️ File too large (\(String(format: "%.2f", sizeInMB)) MB)")
                CommonUtilities.shared.showAlert(
                    message: NSLocalizedString("File too large. Please select a document under 10 MB.", comment: "")
                )
                return
            }
            
            guard let senderId = Store.userDetails?.id, let groupId = self.groupId, groupId != 0  else { return }
            
            // Create persistent folder (Documents/PDFs)
            let docsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            let pdfsFolder = docsURL.appendingPathComponent("PDFs", isDirectory: true)
            if !fileManager.fileExists(atPath: pdfsFolder.path) {
                try fileManager.createDirectory(at: pdfsFolder, withIntermediateDirectories: true)
            }
            
            // Read and persist the document
            
            
            let originalData = try Data(contentsOf: fileURL)
            let compressedURL = pdfsFolder.appendingPathComponent(UUID().uuidString + "_compressed.pdf")
            let isCompressed = compressPDF(inputURL: fileURL, outputURL: compressedURL, jpegQuality: 0.5)
            let finalURL = isCompressed ? compressedURL : fileURL
            let finalData = try Data(contentsOf: finalURL)
            let finalSizeMB = Double(finalData.count) / 1024.0 / 1024.0
            print("📉 Final PDF size: \(String(format: "%.2f", finalSizeMB)) MB")

            
            
            
            //let pdfData = try Data(contentsOf: fileURL, options: .mappedIfSafe)
            let uniqueFileName = UUID().uuidString + ".pdf"
            let persistentURL = pdfsFolder.appendingPathComponent(uniqueFileName)
            try finalData.write(to: persistentURL, options: .atomic)
            
            let msgId = UUID().uuidString
            let timeStamp = Int64(Date().timeIntervalSince1970)
            var replyToID = ""
            
            if let replyObj = msgEditObj, let msgId = replyObj.id {
                if self.isMsgReply == true {
                    replyToID = msgId
                    self.msgEditObj = nil
                    self.isMsgReply = false
                    self.isMsgEdit = false
                    self.replyVw.isHidden = true
                    self.msgTextView.text = ""
                }
            }
            
            // Save only filename in Core Data
            let messageData = GroupChatMessageModel(id: msgId, groupId: String(groupId), senderId: String(senderId), senderName: Store.userDetails?.name ?? appName, senderImage: Store.userDetails?.image ?? "", receiverId: "0", messageType: ChatMessageType.pdf.rawValue, message: fileName, timestamp: timeStamp, deliveryStatus: 0, isFromCurrentUser: true, replyToId: replyToID)
            
            CoreDataHelper.shared.backgroundSaveGroupMessage(msgId: messageData.id, senderId: messageData.senderId, senderName: messageData.senderName, senderImage: messageData.senderImage, groupId: messageData.groupId, text: messageData.message, isSentByMe: messageData.isFromCurrentUser, msgType: messageData.messageType , timestamp: messageData.timestamp, replyToId: messageData.replyToId, groupDocument: uniqueFileName, groupMediaType: ChatMediaMsgType.pdf.rawValue) { [weak self] newMessage in
                guard let self = self, let newMessage = newMessage else { return }
                self.messageEntity.append(newMessage)
            }
            
            // Send via WebRTC
          //  let _ = GroupWebRtcManager.shared.sendFileBroadcast(msg: messageData, fileBytes: finalData, extensionStr: ".pdf")
            self.sendMailBoxMedia(msg: messageData, fileData: finalData, extensionStr: ".pdf", messageType: messageData.messageType)
            
        } catch {
            print("Error reading file: \(error.localizedDescription)")
            DispatchQueue.main.async {
                CommonUtilities.shared.showAlert(message: "Could not read the selected file.")
            }
        }
    }
    
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        controller.dismiss(animated: true, completion: nil)
    }
    
    func compressPDF(inputURL: URL, outputURL: URL, quality: CGFloat = 0.5) -> Bool {
        guard let pdf = PDFDocument(url: inputURL) else { return false }

        let pages = pdf.pageCount

        let newPDF = PDFDocument()

        for i in 0..<pages {
            guard let page = pdf.page(at: i) else { continue }
            let pageRect = page.bounds(for: .mediaBox)

            // Scale down (reduce DPI)
            let scale = quality       // 0.3 = strong compression, 0.5 = medium, 0.8 = light
            let newRect = CGRect(x: 0, y: 0, width: pageRect.width * scale, height: pageRect.height * scale)

            let renderer = UIGraphicsPDFRenderer(bounds: newRect)
            let data = renderer.pdfData { ctx in
                ctx.beginPage()
                if let cg = page.pageRef {
                    let context = ctx.cgContext
                    context.saveGState()
                    context.scaleBy(x: scale, y: scale)
                    context.drawPDFPage(cg)
                    context.restoreGState()
                }
            }

            if let compressedPagePDF = PDFDocument(data: data),
               let compPage = compressedPagePDF.page(at: 0) {
                newPDF.insert(compPage, at: newPDF.pageCount)
            }
        }

        return newPDF.write(to: outputURL)
    }

    func compressPDF(inputURL: URL, outputURL: URL, dpi: CGFloat = 110, jpegQuality: CGFloat = 0.5) -> Bool {

        guard let pdf = PDFDocument(url: inputURL) else { return false }

        // Remove old file
        try? FileManager.default.removeItem(at: outputURL)

        let pdfRenderer = UIGraphicsPDFRenderer(bounds: .zero)

        do {
            let data = pdfRenderer.pdfData { ctx in
                for i in 0..<pdf.pageCount {
                    guard let page = pdf.page(at: i) else { continue }

                    let pageRect = page.bounds(for: .mediaBox)

                    // Convert points to pixels based on DPI
                    let scale = dpi / 72.0
                    let pixelSize = CGSize(
                        width: pageRect.width * scale,
                        height: pageRect.height * scale
                    )

                    let renderer = UIGraphicsImageRenderer(size: pixelSize)
                    let img = renderer.image { imageCtx in
                        let cg = imageCtx.cgContext

                        // White background
                        cg.setFillColor(UIColor.white.cgColor)
                        cg.fill(CGRect(origin: .zero, size: pixelSize))

                        // Flip
                        cg.saveGState()
                        cg.translateBy(x: 0, y: pixelSize.height)
                        cg.scaleBy(x: 1, y: -1)

                        // Scale PDF to pixel size
                        let scaleX = pixelSize.width / pageRect.width
                        let scaleY = pixelSize.height / pageRect.height
                        cg.scaleBy(x: scaleX, y: scaleY)

                        page.draw(with: .mediaBox, to: cg)
                        cg.restoreGState()
                    }

                    // JPEG compress
                    let jpegData = img.jpegData(compressionQuality: jpegQuality)!

                    // Start new PDF page
                    ctx.beginPage(withBounds: CGRect(origin: .zero, size: pixelSize), pageInfo: [:])

                    // Draw compressed JPEG
                    UIImage(data: jpegData)?.draw(in: CGRect(origin: .zero, size: pixelSize))
                }
            }

            try data.write(to: outputURL)
            return true

        } catch {
            print("Compression error:", error)
            return false
        }
    }

    
}

extension GroupChatVC: IQAudioRecorderViewControllerDelegate {

    func audioRecorderController(_ controller: IQAudioRecorderViewController, didFinishWithAudioAtPath filePath: String) {
        controller.dismiss(animated: true)
        let audioURL = URL(fileURLWithPath: filePath)
        guard let senderId = Store.userDetails?.id, let groupId = self.groupId, groupId != 0  else { return }
        self.sendAudio(from: audioURL, groupId: groupId, senderId: senderId)
    }

    func audioRecorderControllerDidCancel(_ controller: IQAudioRecorderViewController) {
        controller.dismiss(animated: true, completion: nil)
    }

    // MARK: - Send Audio
    private func sendAudio(from url: URL, groupId: Int, senderId: Int) {
        let fileManager = FileManager.default
        let maxSizeInBytes = 5 * 1024 * 1024 // 5 MB

        do {
            // Check file size
            let fileAttributes = try fileManager.attributesOfItem(atPath: url.path)
            if let fileSize = fileAttributes[.size] as? NSNumber, fileSize.intValue > maxSizeInBytes {
                let sizeInMB = Double(fileSize.intValue) / 1024.0 / 1024.0
                print("Audio too large (\(String(format: "%.2f", sizeInMB)) MB)")
                CommonUtilities.shared.showAlert(message: "File too large. Please select an audio under 5 MB.")
                return
            }

            // Read data
            let audioData = try Data(contentsOf: url, options: .mappedIfSafe)

            // Create Documents/Audios folder
            let docsURL = fileManager.urls(for: .documentDirectory, in: .userDomainMask).first!
            let audiosFolder = docsURL.appendingPathComponent("Audios", isDirectory: true)
            if !fileManager.fileExists(atPath: audiosFolder.path) {
                try fileManager.createDirectory(at: audiosFolder, withIntermediateDirectories: true)
            }

            // Generate unique filename
            let fileName = UUID().uuidString + ".m4a"
            let destinationURL = audiosFolder.appendingPathComponent(fileName)

            // Write to destination
            try audioData.write(to: destinationURL, options: .atomic)

            // Generate metadata
            let msgId = UUID().uuidString
            let timeStamp = Int64(Date().timeIntervalSince1970)
            var replyToID = ""
            
            if let replyObj = msgEditObj, let msgId = replyObj.id {
                if self.isMsgReply == true {
                    replyToID = msgId
                    self.msgEditObj = nil
                    self.isMsgEdit = false
                    self.isMsgReply = false
                    self.replyVw.isHidden = true
                    self.msgTextView.text = ""
                }
            }
            
            // Save only filename (not full path)
            let messageData = GroupChatMessageModel(id: msgId, groupId: String(groupId), senderId: String(senderId), senderName: Store.userDetails?.name ?? appName, senderImage: Store.userDetails?.image ?? "", receiverId: "0", messageType: ChatMessageType.audio.rawValue, message: "\u{266A} Audio", timestamp: timeStamp, deliveryStatus: 0, isFromCurrentUser: true, replyToId: replyToID)
            
            CoreDataHelper.shared.backgroundSaveGroupMessage(msgId: messageData.id, senderId: messageData.senderId, senderName: messageData.senderName, senderImage: messageData.senderImage, groupId: messageData.groupId, text: messageData.message, isSentByMe: messageData.isFromCurrentUser, msgType: messageData.messageType , timestamp: messageData.timestamp, replyToId: messageData.replyToId, groupAudio: fileName, groupMediaType: ChatMediaMsgType.audio.rawValue) { [weak self] newMessage in
                guard let self = self, let newMessage = newMessage else { return }
                self.messageEntity.append(newMessage)
            }
            
            // Send via WebRTC
         //   let _ = GroupWebRtcManager.shared.sendFileBroadcast(msg: messageData, fileBytes: audioData, extensionStr: ".m4a")
            self.sendMailBoxMedia(msg: messageData, fileData: audioData, extensionStr: ".m4a", messageType: messageData.messageType)

        } catch {
            print("Error sending audio:", error.localizedDescription)
        }
    }
}
