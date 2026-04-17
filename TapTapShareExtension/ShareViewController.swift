//
//  ShareViewController.swift
//  TapTapShareExtension
//

import UIKit
import Social
import CoreServices
import UniformTypeIdentifiers

class ShareViewController: UIViewController {
    
    private let appURL = "ShareExtensionTapTapMessenger://share"
    private let groupName = "group.TapTapMessenger"
    
    private let typeText = UTType.text.identifier
    private let typeURL = UTType.url.identifier
    private let typeImage = UTType.image.identifier
    private let typeVideo = UTType.movie.identifier
    

    private let urlDefaultName = "incomingURL"
    private let imagePathKey = "incomingImagePath"
    private let videoPathKey = "incomingVideoPath"
    private let textKey = "incomingText"

    private let maxVideoSizeBytes: Int = 10 * 1024 * 1024 // 10 MB
    private let maxImageSizeBytes: Int = 5 * 1024 * 1024 // 5 MB

    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        guard let extensionItem = extensionContext?.inputItems.first as? NSExtensionItem,
              let itemProvider = extensionItem.attachments?.first else {
            print("ShareViewController failed: No attachments")
            self.extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
            return
        }
        
        print("Item provider types: \(itemProvider.registeredTypeIdentifiers)")
        
        if itemProvider.hasItemConformingToTypeIdentifier(typeVideo) {
            print("Handling Video type")
            handleIncomingVideo(itemProvider: itemProvider)
        } else if itemProvider.hasItemConformingToTypeIdentifier(typeImage) {
            print("Handling Image type")
            handleIncomingImage(itemProvider: itemProvider)
            
        }  else if itemProvider.hasItemConformingToTypeIdentifier(typeURL) {
            print("Handling URL type")
            handleIncomingURL(itemProvider: itemProvider)
        } else if itemProvider.hasItemConformingToTypeIdentifier(typeText) {
            print("Handling Text type")
            handleIncomingText(itemProvider: itemProvider)
        } 
    }
    
    private func handleIncomingVideo(itemProvider: NSItemProvider) {
        
        itemProvider.loadItem(forTypeIdentifier: typeVideo, options: nil) { [weak self] item, error in
            if let error = error {
                print("Video load error: \(error.localizedDescription)")
                return
            }
            
            guard let self = self else { return }
            
            var shouldOpenApp = false
            
            if let videoURL = item as? URL {
                shouldOpenApp = self.copyVideoToAppGroup(from: videoURL)
            }
            
            DispatchQueue.main.async {
                if shouldOpenApp {
                    self.openMainApp()
                }
            }
        }
    }
    
    
    
    @discardableResult
    private func copyVideoToAppGroup(from sourceURL: URL) -> Bool {
        
        do {
            let values = try sourceURL.resourceValues(forKeys: [.fileSizeKey])
            let fileSize = values.fileSize ?? 0
            
            if fileSize > maxVideoSizeBytes {
                print("Video too large: \(fileSize) bytes")
                showVideoSizeError()
                return false
            }
            
            guard let dir = appGroupDirectory() else { return false }
            
            let fileName = "shared_video_\(UUID().uuidString).\(sourceURL.pathExtension)"
            let destinationURL = dir.appendingPathComponent(fileName)
            
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            
            try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
            saveSharedVideoPath(destinationURL.path)
            
            print("Video saved: \(destinationURL)")
            return true
            
        } catch {
            print("Video copy error: \(error.localizedDescription)")
            return false
        }
    }
    
    
    private func saveSharedVideoPath(_ path: String) {
        guard let defaults = UserDefaults(suiteName: groupName) else { return }
        defaults.set(path, forKey: videoPathKey)
        defaults.synchronize()
    }
    
    
    private func showVideoSizeError() {
        DispatchQueue.main.async {
            let alert = UIAlertController(
                title: "Video Too Large",
                message: "Please select a video smaller than 10 MB.",
                preferredStyle: .alert
            )
            
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                self.extensionContext?.completeRequest(returningItems: nil)
            })
            
            self.present(alert, animated: true)
        }
    }
    
    private func handleIncomingText(itemProvider: NSItemProvider) {

        itemProvider.loadItem(forTypeIdentifier: typeText, options: nil) { [weak self] item, error in
            if let error = error {
                print("Text load error: \(error.localizedDescription)")
                return
            }

            guard let self = self else { return }

            if let text = item as? String {
                print("Plain text received: \(text)")
                self.saveSharedText(text)

                DispatchQueue.main.async {
                    self.openMainApp()
                }
            } else {
                print("Text item is not String: \(String(describing: item))")
            }
        }
    }

    private func saveSharedText(_ text: String) {
        guard let defaults = UserDefaults(suiteName: groupName) else { return }
        defaults.set(text, forKey: textKey)
        defaults.synchronize()
    }

    
    private func handleIncomingImage(itemProvider: NSItemProvider) {
        
        itemProvider.loadItem(forTypeIdentifier: typeImage, options: nil) { [weak self] item, error in
            if let error = error {
                print("Image load error: \(error.localizedDescription)")
                return
            }
            
            guard let self = self else { return }
            
            var shouldOpenApp = false
            
            // Case 1: UIImage
            if let image = item as? UIImage {
                shouldOpenApp = self.saveImageToAppGroup(image)
            }
            // Case 2: File URL
            else if let imageURL = item as? URL {
                shouldOpenApp = self.copyImageToAppGroup(from: imageURL)
            }
            else {
                print("Unsupported image item: \(String(describing: item))")
            }
            
            DispatchQueue.main.async {
                if shouldOpenApp {
                    self.openMainApp()
                }
            }
        }
    }
    
    
    @discardableResult
    private func saveImageToAppGroup(_ image: UIImage) -> Bool {
        
        guard let data = compressedImageData(image) else {
            showImageSizeError()
            return false
        }
        
        if data.count > maxImageSizeBytes {
            print("Image too large: \(data.count) bytes")
            showImageSizeError()
            return false
        }
        
        guard let dir = appGroupDirectory() else { return false }
        
        let fileName = "shared_image_\(UUID().uuidString).jpg"
        let fileURL = dir.appendingPathComponent(fileName)
        
        do {
            try data.write(to: fileURL)
            saveSharedImagePath(fileURL.path)
            print("Image saved: \(fileURL)")
            return true
        } catch {
            print("Image save error: \(error.localizedDescription)")
            return false
        }
    }
    
    
    
    
    private func appGroupDirectory() -> URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupName)
    }
    
    
    @discardableResult
    private func copyImageToAppGroup(from sourceURL: URL) -> Bool {
        
        do {
            let values = try sourceURL.resourceValues(forKeys: [.fileSizeKey])
            let fileSize = values.fileSize ?? 0
            
            if fileSize > maxImageSizeBytes {
                print("Image too large: \(fileSize) bytes")
                showImageSizeError()
                return false
            }
            
            guard let dir = appGroupDirectory() else { return false }
            
            let destinationURL = dir.appendingPathComponent(sourceURL.lastPathComponent)
            
            if FileManager.default.fileExists(atPath: destinationURL.path) {
                try FileManager.default.removeItem(at: destinationURL)
            }
            
            try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
            saveSharedImagePath(destinationURL.path)
            print("Image copied: \(destinationURL)")
            return true
            
        } catch {
            print("Image size check failed: \(error.localizedDescription)")
            return false
        }
    }
    
    
    
    private func compressedImageData(_ image: UIImage) -> Data? {
        var quality: CGFloat = 0.9
        
        while quality > 0.1 {
            if let data = image.jpegData(compressionQuality: quality),
               data.count <= maxImageSizeBytes {
                return data
            }
            quality -= 0.1
        }
        return nil
    }
    
    
    private func showImageSizeError() {
        DispatchQueue.main.async {
            let alert = UIAlertController(
                title: "Image Too Large",
                message: "Please select an image smaller than 5 MB.",
                preferredStyle: .alert
            )
            
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in
                self.extensionContext?.completeRequest(returningItems: nil)
            })
            
            self.present(alert, animated: true)
        }
    }
    
    
    private func saveSharedImagePath(_ path: String) {
        guard let sharedDefaults = UserDefaults(suiteName: groupName) else { return }
        sharedDefaults.set(path, forKey: imagePathKey)
        sharedDefaults.synchronize()
    }
    
    
    private func handleIncomingURL(itemProvider: NSItemProvider) {
        itemProvider.loadItem(forTypeIdentifier: typeURL, options: nil) { [weak self] (item, error) in
            if let error = error {
                print("URL-Error: \(error.localizedDescription)")
            }
            
            print("URL item: \(String(describing: item))")
            
            if let url = item as? URL {
                self?.saveURLString(url.absoluteString)
            } else if let urlString = item as? String {
                self?.saveURLString(urlString)
            } else if let nsurl = item as? NSURL, let urlString = nsurl.absoluteString {
                self?.saveURLString(urlString)
            } else {
                print("Could not extract URL from: \(String(describing: item))")
            }
            
            DispatchQueue.main.async {
                self?.openMainApp()
            }
        }
    }
    
    
    private func saveURLString(_ urlString: String) {
        guard let sharedDefaults = UserDefaults(suiteName: groupName) else {
            print("Failed to get UserDefaults for suite: \(groupName)")
            return
        }
        
        print("Saving URL to UserDefaults: \(urlString)")
        sharedDefaults.set(urlString, forKey: urlDefaultName)
        sharedDefaults.synchronize()
        
        // Verify it was saved
        if let saved = sharedDefaults.string(forKey: urlDefaultName) {
            print("Successfully saved URL: \(saved)")
        } else {
            print("Failed to verify saved URL")
        }
    }
    
    private func openMainApp() {
        print("Attempting to open main app")
        
        // Method 1: Try with new API
        guard let url = URL(string: appURL) else {
            print("Failed to create URL from: \(appURL)")
            self.extensionContext?.completeRequest(returningItems: nil, completionHandler: nil)
            return
        }
        
        print("Opening URL: \(url)")
        
        // Use the modern API
        let selector = NSSelectorFromString("openURL:options:completionHandler:")
        var responder: UIResponder? = self
        
        while responder != nil {
            if responder?.responds(to: selector) == true {
                // Cast to UIApplication
                if let application = responder as? UIApplication {
                    application.perform(selector, with: url, afterDelay: 0, inModes: [])
                    
                } else {
                    responder?.perform(selector, with: url, with: nil)
                }
                break
            }
            responder = responder?.next
        }
        
        // Alternative: Direct method call
        let extensionContext = self.extensionContext
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            extensionContext?.completeRequest(returningItems: nil, completionHandler: { _ in
                print("Share extension closed")
            })
        }
    }
}
