//
//  WebRTCChatVC+UITableView.swift
//  TapTap
//
//  Created by cqlm2 on 26/09/25.
//

import AVKit
import Foundation
import EmojisReactionKit
import UIKit
import QuickLook
import Photos

//MARK: Tableview delegate & datasource
extension WebRTCChatVC: UITableViewDelegate, UITableViewDataSource, UIDocumentInteractionControllerDelegate {
    
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return self
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.messageEntity.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if self.messageEntity[indexPath.row].senderId == String(Store.userDetails?.id ?? 0) {
            if self.messageEntity[indexPath.row].messageType == ChatMessageType.plainText.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCMsgSenderTVC") as? WebRTCMsgSenderTVC else { return UITableViewCell() }
                cell.listing = self.messageEntity[indexPath.row]
                cell.onSeeMoreTapped = { [weak self] in
                    guard let self = self else { return }
                    DispatchQueue.main.async {
                        self.toggleExpansion(at: indexPath)
                    }
                }
                return cell
                
            } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.image.rawValue || self.messageEntity[indexPath.row].messageType == ChatMessageType.video.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCMediaSenderTVC") as? WebRTCMediaSenderTVC else { return UITableViewCell() }
                cell.listing = self.messageEntity[indexPath.row]
                return cell
                
            } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.audio.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCAudioSenderTVC") as? WebRTCAudioSenderTVC else { return UITableViewCell() }
                cell.listing = self.messageEntity[indexPath.row]
                return cell
                
            } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.pdf.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCDocSenderTVC") as? WebRTCDocSenderTVC else { return UITableViewCell() }
                cell.listing = self.messageEntity[indexPath.row]
                return cell
            } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.postImage.rawValue || self.messageEntity[indexPath.row].messageType == ChatMessageType.postVideo.rawValue || self.messageEntity[indexPath.row].messageType == ChatMessageType.storyImage.rawValue || self.messageEntity[indexPath.row].messageType == ChatMessageType.storyVideo.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCPostSenderTVC") as? WebRTCPostSenderTVC else { return UITableViewCell() }
                cell.listing = self.messageEntity[indexPath.row]
                return cell
            } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.callLogs.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "CallLogsSenderTVC") as? CallLogsSenderTVC else { return UITableViewCell() }
                cell.listing = self.messageEntity[indexPath.row]
                return cell
            }
        } else {
            if self.messageEntity[indexPath.row].messageType == ChatMessageType.plainText.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCMsgReceiverTVC") as? WebRTCMsgReceiverTVC else { return UITableViewCell() }
                cell.userImgURL = self.userImage
                cell.isTranslationOn = self.isTranslationOn
                cell.btnTranslate.tag = indexPath.row
                cell.btnTranslate.addTarget(self, action: #selector(self.translateText(_:)), for: .touchUpInside)
                cell.listing = self.messageEntity[indexPath.row]
                cell.onSeeMoreTapped = { [weak self] in
                    guard let self = self else { return }
                    DispatchQueue.main.async {
                        self.toggleExpansion(at: indexPath)
                    }
                }
                return cell
                
            } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.image.rawValue || self.messageEntity[indexPath.row].messageType == ChatMessageType.video.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCMediaReceiverTVC") as? WebRTCMediaReceiverTVC else { return UITableViewCell() }
                cell.userImgURL = self.userImage
                cell.listing = self.messageEntity[indexPath.row]
                return cell
                
            } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.audio.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCAudioReceiverTVC") as? WebRTCAudioReceiverTVC else { return UITableViewCell() }
                cell.userImgURL = self.userImage
                cell.listing = self.messageEntity[indexPath.row]
                return cell
                
            } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.pdf.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCDocReceiverTVC") as? WebRTCDocReceiverTVC else { return UITableViewCell() }
                cell.userImgURL = self.userImage
                cell.listing = self.messageEntity[indexPath.row]
                return cell
            } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.postImage.rawValue || self.messageEntity[indexPath.row].messageType == ChatMessageType.postVideo.rawValue || self.messageEntity[indexPath.row].messageType == ChatMessageType.storyImage.rawValue || self.messageEntity[indexPath.row].messageType == ChatMessageType.storyVideo.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCPostReceiverTVC") as? WebRTCPostReceiverTVC else { return UITableViewCell() }
                cell.userImgURL = self.userImage
                cell.listing = self.messageEntity[indexPath.row]
                return cell
            } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.callLogs.rawValue {
                guard let cell = tableView.dequeueReusableCell(withIdentifier: "CallLogsReceiverTVC") as? CallLogsReceiverTVC else { return UITableViewCell() }
                cell.userImgURL = self.userImage
                cell.listing = self.messageEntity[indexPath.row]
                return cell
            }
        }
        return UITableViewCell()
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        
        if let replyId = self.messageEntity[indexPath.row].replyToId, !replyId.trimmingCharacters(in: .whitespaces).isEmpty {
            if let index = self.messageEntity.firstIndex(where: {$0.id == (replyId)}) {
                let newIndexPath = IndexPath(row: index, section: 0)
                tableView.scrollToRow(at: newIndexPath, at: .middle, animated: false)
                guard let cell = tableView.cellForRow(at: newIndexPath) else { return }
                cell.contentView.backgroundColor = .systemGray2
                UIView.animate(withDuration: 0.4, delay: 0.3,options: .curveEaseInOut) {
                    cell.contentView.backgroundColor = .clear
                }
            }
            
        } else {
            
            switch self.messageEntity[indexPath.row].messageType {
                
            case 1:
                self.toggleExpansion(at: indexPath)
            case 2:
                self.previewImage(isFromCurrentUser: self.messageEntity[indexPath.row].senderId == String(Store.userDetails?.id ?? 0), indexPath: indexPath)
            case 3:
                self.playVideo(self.messageEntity[indexPath.row])
            case 5:
                self.openPDF(for: self.messageEntity[indexPath.row])
            case 6, 8 :
                self.previewUrlImage(imageURL: self.messageEntity[indexPath.row].mediaPostUrl)
            case 7,9:
                self.playUrlVideo(videoUrl: self.messageEntity[indexPath.row].mediaPostUrl)
            case 10:
                self.showCallAgainPopup(self.messageEntity[indexPath.row])
            default:
                break
            }
        }
    }
    
    
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        let identifier = NSString(string: "\(indexPath.row)")
        return UIContextMenuConfiguration(identifier: identifier, previewProvider: nil) { [weak self] _ in
            guard let self = self, let cell = tableView.cellForRow(at: indexPath) else { return nil }
            let chatData = self.messageEntity[indexPath.row]
            
            if chatData.messageType == 10 {
                return nil
            }
            
            let menu = self.createContextMenu(with: chatData, at: indexPath.row)
            
            let reactConfig = ReactionConfig(
                itemIdentifier: identifier,emojis: Store.defaultEmoji,menu: menu,startFrom: (chatData.senderId == String(Store.userDetails?.id ?? 0)) ? .trailing : .leading ,enableFeedbackGeneration: false)
            
            self.reactionPreview = cell.contentView.react(with: reactConfig, delegate: self)
            return UIMenu()
        }
    }
    
    
    func showCallAgainPopup(_ message: OneToOneChat) {
        
        if AppCallManager.shared.isCallActive {
            return
        }
        
        let sb = UIStoryboard(name: "GroupChat", bundle: nil)
        guard let message = message.message, let vc = sb.instantiateViewController(withIdentifier: String(describing: CallAgainPopupVC.self)) as? CallAgainPopupVC else { return }
        vc.calleName = self.userName
        vc.callData = message
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.callback = { [weak self] callType in
            guard let self = self else { return }
            self.checkCameraAndMicPermissions { granted in
                guard granted else {
                    self.showPermissionAlert()
                    return
                }
                
                self.shouldStartCall = true
                
                self.runWhenAppIsActiveChatVC {
                    guard self.shouldStartCall else { return }
                    self.startCall(callType: callType)
                    self.shouldStartCall = false
                }
            }
        }
        self.present(vc, animated: true)
    }
    
    
    func openPDF(for message: OneToOneChat) {
        guard let fileName = message.chatDocument,
              let fileURL = DocumentHelper.url(for: fileName) else {
            CommonUtilities.shared.showAlert(message: "File not found.")
            return
        }

        let docController = UIDocumentInteractionController(url: fileURL)
        docController.delegate = self
        docController.presentPreview(animated: true)
    }
    
    @objc private func translateText(_ sender: UIButton) {
        self.view.endEditing(true)
        if let txt = self.messageEntity[sender.tag].message {
            self.showLoadingIndicator()
            TranslationService.shared.translateTextForChat(textToTranslate: txt) { translatedText, error in
                DispatchQueue.main.async {
                    self.hideLoadingIndicator()
                    if let translatedText {
                        self.showTranslationPopup(text: translatedText)
                    }
                }
            }
        }
    }
    
    
    // MARK: - Playing Video
    func playVideo(_ message: OneToOneChat) {
        guard let videoFileName = message.chatVideo,
              let videoURL = VideoHelper.url(for: videoFileName) else {
            print("Video file not found")
            return
        }
        
        // Use AVPlayer or your player
        currentVideoURL = videoURL
        let player = AVPlayer(url: videoURL)
        let playerVC = AVPlayerViewController()
        playerVC.allowsPictureInPicturePlayback = false
        playerVC.showsPlaybackControls = true
        playerVC.modalPresentationStyle = .overCurrentContext
        playerVC.setValue(false, forKey: "canHidePlaybackControls")
        playerVC.player = player
        present(playerVC, animated: true) {
            player.play()
            self.addDownloadButton(to: playerVC)
        }
    }
    
    private func addDownloadButton(to playerViewController: AVPlayerViewController) {
        
        let downloadButton = UIButton(type: .custom)
        downloadButton.tintColor = .white
        downloadButton.setImage(UIImage(systemName: "square.and.arrow.down"), for: .normal)
        downloadButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        downloadButton.layer.cornerRadius = 10
        downloadButton.addTarget(self, action: #selector(downloadVideo(_:)), for: .touchUpInside)
        downloadButton.translatesAutoresizingMaskIntoConstraints = false
        
        playerViewController.view.addSubview(downloadButton)
        playerViewController.view.bringSubviewToFront(downloadButton)
        
        NSLayoutConstraint.activate([
            downloadButton.bottomAnchor.constraint(equalTo: playerViewController.view.safeAreaLayoutGuide.bottomAnchor, constant: -110),
            downloadButton.centerXAnchor.constraint(equalTo: playerViewController.view.trailingAnchor,constant: -40),
            downloadButton.widthAnchor.constraint(equalToConstant: 40),
            downloadButton.heightAnchor.constraint(equalToConstant: 40)
        ])
    }
    
    @objc private func downloadVideo(_ sender: UIButton) {
        guard let videoURL = currentVideoURL else { return }
        saveVideoHandlingRemoteURL(videoURL: videoURL, albumName: "\(appName) Videos")
    }
    
    private func showTranslationPopup(text: String) {
        let storyBoard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "ChatTranslationPopupVC") as? ChatTranslationPopupVC
        else { return }
        vc.translatedText = text
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overFullScreen
        self.present(vc, animated: true)
    }
    
    private func previewImage(isFromCurrentUser: Bool, indexPath: IndexPath) {
        self.view.endEditing(true)
        
        if isFromCurrentUser {
            if let cell = self.chatTableView.cellForRow(at: indexPath) as? WebRTCMediaSenderTVC,
               let image = cell.img.image {
                self.previewImage(image: image)
            }
        } else {
            if let cell = self.chatTableView.cellForRow(at: indexPath) as? WebRTCMediaReceiverTVC,
               let image = cell.img.image {
                self.previewImage(image: image)
            }
        }
    }

    private func previewUrlImage(imageURL: String?) {
        guard let imageUrl = imageURL, imageUrl != "" else {
            print("image Url error")
            return
        }
        let sb = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = sb.instantiateViewController(withIdentifier: "ImagePreviewerVC") as? ImagePreviewerVC else { return }
        vc.imageUrl = imageUrl
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        self.present(vc, animated: true)
    }
    
    
    private func previewImage(image: UIImage) {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = sb.instantiateViewController(withIdentifier: "ImagePreviewerVC") as? ImagePreviewerVC else { return }
        vc.image = image
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        self.present(vc, animated: true)
    }
    
    
    func playUrlVideo(videoUrl: String?) {
        guard let video = videoUrl , let videoURL = URL(string: video) else {
            print("Video Url error")
            return
        }
        currentVideoURL = videoURL
        // Use AVPlayer or your player
        let player = AVPlayer(url: videoURL)
        let playerVC = AVPlayerViewController()
        playerVC.allowsPictureInPicturePlayback = false
        playerVC.showsPlaybackControls = true
        playerVC.modalPresentationStyle = .overCurrentContext
        playerVC.setValue(false, forKey: "canHidePlaybackControls")
        playerVC.player = player
        present(playerVC, animated: true) {
            player.play()
            self.addDownloadButton(to: playerVC)
        }
    }
    
    private func toggleExpansion(at indexPath: IndexPath) {
        let originalOffset = chatTableView.contentOffset
            self.chatTableView.performBatchUpdates({
                self.messageEntity[indexPath.row].isExpanded.toggle()
                self.chatTableView.reloadRows(at: [indexPath], with: .fade)
            }, completion: { [weak self] _ in
                self?.chatTableView.setContentOffset(originalOffset, animated: false)
            })
    }
    
    
    private func saveVideoToAlbum(videoURL: URL, albumName: String) {
        
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        
        guard status == .authorized || status == .limited else {
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { newStatus in
                DispatchQueue.main.async {
                    if newStatus == .authorized || newStatus == .limited {
                        self.saveVideoToAlbum(videoURL: videoURL, albumName: albumName)
                    } else {
                        self.showPhotoPermissionAlert()
                    }
                }
            }
            return
        }
        
        var album: PHAssetCollection?
        
        // Fetch album if exists
        let fetchOptions = PHFetchOptions()
        fetchOptions.predicate = NSPredicate(format: "title = %@", albumName)
        let collections = PHAssetCollection.fetchAssetCollections(
            with: .album,
            subtype: .any,
            options: fetchOptions
        )
        album = collections.firstObject
        
        // Create album if needed
        if album == nil {
            PHPhotoLibrary.shared().performChanges({
                PHAssetCollectionChangeRequest.creationRequestForAssetCollection(
                    withTitle: albumName
                )
            }) { _, _ in
                self.saveVideoToAlbum(videoURL: videoURL, albumName: albumName)
            }
            return
        }
        
        // Save video & add to album
        PHPhotoLibrary.shared().performChanges({
            let assetRequest = PHAssetChangeRequest.creationRequestForAssetFromVideo(
                atFileURL: videoURL
            )
            
            if let albumChangeRequest =
                PHAssetCollectionChangeRequest(for: album!),
               let placeholder = assetRequest?.placeholderForCreatedAsset {
                
                albumChangeRequest.addAssets([placeholder] as NSArray)
            }
            
        }) { success, error in
            DispatchQueue.main.async {
                if success {
                    CommonUtilities.shared.showAlert(message: "Video saved to \(albumName)")
                } else {
                    print(error?.localizedDescription ?? "Save failed")
                }
            }
        }
    }
    
    
    func saveVideoHandlingRemoteURL(videoURL: URL, albumName: String) {
        
        if videoURL.isFileURL {
            // Local file → save directly
            saveVideoToAlbum(videoURL: videoURL, albumName: albumName)
        } else {
            // Remote file → download first
            startVideoDownload(from: videoURL)
        }
    }

    private func startVideoDownload(from url: URL) {
        isDownloading = true
        disablePlayerDismiss(true)
        showProgressUI()

        let config = URLSessionConfiguration.default
        let session = URLSession(configuration: config, delegate: self, delegateQueue: .main)

        downloadTask = session.downloadTask(with: url)
        downloadTask?.resume()
    }

    private func showProgressUI() {
        guard let playerVC = presentedViewController as? AVPlayerViewController else { return }

        let progressView = DownloadProgressView.loadFromNib()
        progressView.translatesAutoresizingMaskIntoConstraints = false
        progressView.update(progress: 0)

        playerVC.view.addSubview(progressView)
        playerVC.view.bringSubviewToFront(progressView)

        NSLayoutConstraint.activate([
            progressView.centerXAnchor.constraint(equalTo: playerVC.view.centerXAnchor),
            progressView.centerYAnchor.constraint(equalTo: playerVC.view.centerYAnchor),
            progressView.widthAnchor.constraint(equalTo: playerVC.view.widthAnchor, multiplier: 0.75),
            progressView.heightAnchor.constraint(equalToConstant: 100)
        ])

        downloadProgressView = progressView
    }


    
    private func disablePlayerDismiss(_ disable: Bool) {
        if let playerVC = presentedViewController as? AVPlayerViewController {
            playerVC.isModalInPresentation = disable
        }
    }

    
}

extension WebRTCChatVC: URLSessionDownloadDelegate {

    func urlSession(_ session: URLSession,
                    downloadTask: URLSessionDownloadTask,
                    didWriteData bytesWritten: Int64,
                    totalBytesWritten: Int64,
                    totalBytesExpectedToWrite: Int64) {

        let progress = Float(totalBytesWritten) / Float(totalBytesExpectedToWrite)
        downloadProgressView?.update(progress: progress)
    }

    func urlSession(_ session: URLSession,
                    downloadTask: URLSessionDownloadTask,
                    didFinishDownloadingTo location: URL) {

        let destinationURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("mp4")

        do {
            try FileManager.default.moveItem(at: location, to: destinationURL)
            downloadedVideoURL = destinationURL

            saveVideoToAlbum(videoURL: destinationURL, albumName: "\(appName) Videos")

        } catch {
            print("Move error:", error.localizedDescription)
        }
    }

    func urlSession(_ session: URLSession,
                    task: URLSessionTask,
                    didCompleteWithError error: Error?) {

        isDownloading = false
        disablePlayerDismiss(false)
        UIView.animate(withDuration: 0.25, animations: {
                self.downloadProgressView?.alpha = 0
            }) { _ in
                self.downloadProgressView?.removeFromSuperview()
                self.downloadProgressView = nil
            }

        if let error = error {
            print("Download failed:", error.localizedDescription)
        }
    }
}
