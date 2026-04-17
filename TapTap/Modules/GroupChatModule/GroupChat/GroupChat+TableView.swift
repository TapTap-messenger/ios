//
//  GroupChat+TableView.swift
//  TapTap
//
//  Created by cqlm2 on 24/10/25.
//

import AVKit
import Foundation
import EmojisReactionKit
import UIKit
import QuickLook
import Photos

//MARK: Tableview
extension GroupChatVC: UITableViewDataSource, UITableViewDelegate {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if tableView == self.groupChatTV {
            return self.messageEntity.count
        } else {
            return self.pinnedMsgEntity.count
        }
        
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if tableView == self.groupChatTV {
            if self.messageEntity[indexPath.row].isFromCurrentUser {
                if self.messageEntity[indexPath.row].messageType == ChatMessageType.plainText.rawValue {
                    guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCMsgSenderTVC") as? WebRTCMsgSenderTVC else { return UITableViewCell() }
                    cell.groupMsgListing = self.messageEntity[indexPath.row]
                    cell.onSeeMoreTapped = { [weak self] in
                        guard let self = self else { return }
                        DispatchQueue.main.async {
                            self.toggleExpansion(at: indexPath)
                        }
                    }
                    return cell
                } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.image.rawValue || self.messageEntity[indexPath.row].messageType == ChatMessageType.video.rawValue {
                    guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCMediaSenderTVC") as? WebRTCMediaSenderTVC else { return UITableViewCell() }
                    cell.groupMsgListing = self.messageEntity[indexPath.row]
                    return cell
                } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.audio.rawValue {
                    guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCAudioSenderTVC") as? WebRTCAudioSenderTVC else { return UITableViewCell() }
                    cell.groupMsgListing = self.messageEntity[indexPath.row]
                    return cell
                    
                } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.pdf.rawValue {
                    guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCDocSenderTVC") as? WebRTCDocSenderTVC else { return UITableViewCell() }
                    cell.groupMsgListing = self.messageEntity[indexPath.row]
                    return cell
                }
                
            } else {
                if self.messageEntity[indexPath.row].messageType == ChatMessageType.plainText.rawValue {
                    guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCMsgReceiverTVC") as? WebRTCMsgReceiverTVC else { return UITableViewCell() }
                    cell.groupMsgListing = self.messageEntity[indexPath.row]
                    cell.btnTranslate.tag = indexPath.row
                    cell.btnTranslate.addTarget(self, action: #selector(self.translateText(_:)), for: .touchUpInside)
                    cell.onSeeMoreTapped = { [weak self] in
                        guard let self = self else { return }
                        DispatchQueue.main.async {
                            self.toggleExpansion(at: indexPath)
                        }
                    }
                    return cell
                } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.image.rawValue || self.messageEntity[indexPath.row].messageType == ChatMessageType.video.rawValue {
                    guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCMediaReceiverTVC") as? WebRTCMediaReceiverTVC else { return UITableViewCell() }
                    cell.groupMsgListing = self.messageEntity[indexPath.row]
                    return cell
                } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.audio.rawValue {
                    guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCAudioReceiverTVC") as? WebRTCAudioReceiverTVC else { return UITableViewCell() }
                    cell.groupMsgListing = self.messageEntity[indexPath.row]
                    return cell
                } else if self.messageEntity[indexPath.row].messageType == ChatMessageType.pdf.rawValue {
                    guard let cell = tableView.dequeueReusableCell(withIdentifier: "WebRTCDocReceiverTVC") as? WebRTCDocReceiverTVC else { return UITableViewCell() }
                    cell.groupMsgListing = self.messageEntity[indexPath.row]
                    return cell
                }
            }
        } else {
            guard let cell = tableView.dequeueReusableCell(withIdentifier: "GroupMsgPinTVC") as? GroupMsgPinTVC else { return UITableViewCell() }
            cell.pinListing = self.pinnedMsgEntity[indexPath.row]
            return cell
        }
        return UITableViewCell()
    }
    
    func tableView(_ tableView: UITableView, contextMenuConfigurationForRowAt indexPath: IndexPath, point: CGPoint) -> UIContextMenuConfiguration? {
        if tableView == self.groupChatTV {
            let identifier = NSString(string: "\(indexPath.row)")
            return UIContextMenuConfiguration(identifier: identifier, previewProvider: nil) { [weak self] _ in
                guard let self = self, let cell = tableView.cellForRow(at: indexPath) else { return nil }
                let chatData = self.messageEntity[indexPath.row]
                let menu = self.createContextMenu(with: chatData, at: indexPath.row)
                
                let reactConfig = ReactionConfig(
                    itemIdentifier: identifier,emojis: Store.defaultEmoji,menu: menu,startFrom: chatData.isFromCurrentUser ? .trailing : .leading ,enableFeedbackGeneration: false)
                
                self.reactionPreview = cell.contentView.react(with: reactConfig, delegate: self)
                return UIMenu()
            }
        }
        return nil
    }
    
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if tableView == self.groupChatTV {
            if let replyId = self.messageEntity[indexPath.row].replyToId, !replyId.isEmpty {
                if let index = self.messageEntity.firstIndex(where: {$0.id == (replyId)}) {
                    let newIndexPath = IndexPath(row: index, section: 0)
                    groupChatTV.scrollToRow(at: newIndexPath, at: .middle, animated: false)
                    guard let cell = groupChatTV.cellForRow(at: newIndexPath) else { return }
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
                    self.previewImage(isFromCurrentUser: self.messageEntity[indexPath.row].isFromCurrentUser, indexPath: indexPath)
                case 3:
                    self.playVideo(self.messageEntity[indexPath.row])
                case 5:
                    self.openPDF(for: self.messageEntity[indexPath.row])
                default:
                    break
                }
            }
        } else if tableView == pinMsgTblVw {
            guard let msgId = self.pinnedMsgEntity[indexPath.row].id else { return }
            if let index = self.messageEntity.firstIndex(where: {$0.id == (msgId)}) {
                let newIndexPath = IndexPath(row: index, section: 0)
                groupChatTV.scrollToRow(at: newIndexPath, at: .middle, animated: false)
                guard let cell = groupChatTV.cellForRow(at: newIndexPath) else { return }
                cell.contentView.backgroundColor = .systemGray2
                UIView.animate(withDuration: 0.4, delay: 0.3,options: .curveEaseInOut) {
                    cell.contentView.backgroundColor = .clear
                }
            }
            
            let count = pinnedMsgEntity.count
            guard count > 0 else { return }
            let nextRow = (indexPath.row + 1) % count
            let nextIndexPath = IndexPath(row: nextRow, section: 0)
            pinMsgTblVw.selectRow(at: nextIndexPath, animated: true, scrollPosition: .middle)
            pinMsgTblVw.scrollToRow(at: nextIndexPath, at: .middle, animated: true)
            pinPgVw.currentPage = nextRow
        }
    }
    
    func openPDF(for message: GroupMessageEntity) {
        guard let fileName = message.groupDocument,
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
    func playVideo(_ message: GroupMessageEntity) {
        guard let videoFileName = message.groupVideo,
              let videoURL = VideoHelper.url(for: videoFileName) else {
            print("Video file not found")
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
            if let cell = self.groupChatTV.cellForRow(at: indexPath) as? WebRTCMediaSenderTVC,
               let image = cell.img.image {
                self.previewImage(image: image)
            }
        } else {
            if let cell = self.groupChatTV.cellForRow(at: indexPath) as? WebRTCMediaReceiverTVC,
               let image = cell.img.image {
                self.previewImage(image: image)
            }
        }
    }

    
    private func previewImage(image: UIImage) {
        let sb = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = sb.instantiateViewController(withIdentifier: "ImagePreviewerVC") as? ImagePreviewerVC else { return }
        vc.image = image
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        self.present(vc, animated: true)
    }
    
    private func toggleExpansion(at indexPath: IndexPath) {
        let originalOffset = groupChatTV.contentOffset
            self.groupChatTV.performBatchUpdates({
                self.messageEntity[indexPath.row].isExpanded.toggle()
                self.groupChatTV.reloadRows(at: [indexPath], with: .fade)
            }, completion: { [weak self] _ in
                self?.groupChatTV.setContentOffset(originalOffset, animated: false)
            })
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
        saveVideoToAlbum(videoURL: videoURL, albumName: "\(appName) Videos")
        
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
    
    
}

extension GroupChatVC: UIDocumentInteractionControllerDelegate {
    
    func documentInteractionControllerViewControllerForPreview(_ controller: UIDocumentInteractionController) -> UIViewController {
        return self
    }
    
}

