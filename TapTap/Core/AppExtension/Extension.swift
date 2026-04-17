//
//  Extension.swift
//  Only_Fitness
//
//  Created by Lakhan's mac mini on 17/02/21.
//  Copyright © 2021 Lakhan's mac mini. All rights reserved.
//

import Foundation
import UIKit
import MediaPlayer
import Photos
import MobileCoreServices
import AVFoundation
import SDWebImage
import Kingfisher
import CoreImage
import MBProgressHUD

extension Array {
    
    func unique<T:Hashable>(map: ((Element) -> (T)))  -> [Element] {
        var set = Set<T>() //the unique list kept in a Set for fast retrieval
        var arrayOrdered = [Element]() //keeping the unique list of elements but ordered
        for value in self {
            if !set.contains(map(value)) {
                set.insert(map(value))
                arrayOrdered.append(value)
            }
        }
        return arrayOrdered
    }
}



func applyCoreImageFilter(name: String, to image: UIImage) -> UIImage? {
    guard let ciImage = CIImage(image: image),
          let filter = CIFilter(name: name) else { return nil }
    
    filter.setValue(ciImage, forKey: kCIInputImageKey)
    
    let context = CIContext()
    guard let output = filter.outputImage,
          let cgImage = context.createCGImage(output, from: output.extent) else { return nil }
    
    return UIImage(cgImage: cgImage)
}

extension Array where Element == UInt8 {
    public func toHexStringNew() -> String {
        return `lazy`.reduce("") {
            var s = String($1, radix: 16)
            if s.count == 1 {
                s = "0" + s
            }
            return $0 + s
        }
    }
}

extension Data {
    public init(hex: String) {
        self.init(Array<UInt8>(hex: hex))
    }
    
    public var bytes: Array<UInt8> {
        return Array(self)
    }
    
    public func toHexStringNew() -> String {
        return bytes.toHexString()
    }
}

extension Character {
    var isEmoji: Bool {
        // Detects full emoji (including multi-scalar variants)
        unicodeScalars.contains { $0.properties.isEmojiPresentation } ||
        unicodeScalars.contains { $0.properties.isEmoji }
    }
}

extension Character {
    var isSimpleEmoji: Bool {
        guard let scalar = unicodeScalars.first else { return false }
        return scalar.properties.isEmojiPresentation &&
        scalar.value > 0x238C
    }
    
    var isCombinedIntoEmoji: Bool {
        unicodeScalars.count > 1 &&
        unicodeScalars.first?.properties.isEmoji == true
    }
    
    var isActuallyEmoji: Bool {
        isSimpleEmoji || isCombinedIntoEmoji
    }
}


extension String {
    
    var containsOnlyEmoji: Bool {
        guard count == 1 else { return false }
        return self.first?.unicodeScalars.count == 1
        ? self.first?.unicodeScalars.first?.properties.isEmojiPresentation == true
        : self.first?.unicodeScalars.allSatisfy { $0.properties.isEmoji } == true
    }
    
    var isSingleEmoji: Bool {
        count == 1 && first?.isActuallyEmoji == true
    }
    
    var htmlToAttributedString: NSAttributedString? {
        guard let data = data(using: .utf8) else { return NSAttributedString() }
        do {
            return try NSAttributedString(data: data, options: [.documentType: NSAttributedString.DocumentType.html, .characterEncoding:String.Encoding.utf8.rawValue], documentAttributes: nil)
        } catch {
            return NSAttributedString()
        }
    }
    
    var htmlToString: String {
        return htmlToAttributedString?.string ?? ""
    }
    
}

func convertSecondsToHMS(_ seconds: Int) -> (Int, Int, Int) {
    let hours = seconds / 3600
    let minutes = (seconds % 3600) / 60
    let remainingSeconds = (seconds % 3600) % 60
    return (hours, minutes, remainingSeconds)
}

extension Date{
    
    func convertToFormat(_ format: String) -> String?
    {
        let dateFormatter = DateFormatter()
        //        dateFormatter.locale = Locale.current
        dateFormatter.dateFormat = format
        let date = dateFormatter.string(from: self)
        return date
    }
}


func getFileSizeFromURL(_ url: URL) -> String? {
    do {
        let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
        if let size = attributes[.size] as? UInt64 {
            return ByteCountFormatter.string(fromByteCount: Int64(size), countStyle: .file)
        }
    } catch {
        print("Error retrieving file size: \(error)")
    }
    return nil
}

//MARK:- Extensions table view
extension UITableView {
    func reloadData(completion: @escaping () -> ()) {
        UIView.animate(withDuration: 0, animations: { self.reloadData()})
        {_ in completion() }
    }
    
    func setNoDataMessage(_ message: String, txtColor: UIColor) {
        let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: self.bounds.size.width, height: self.bounds.size.height))
        messageLabel.text = message
        messageLabel.textColor = txtColor
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        messageLabel.font = UIFont.systemFont(ofSize: 20, weight: .medium)
        messageLabel.sizeToFit()
        self.backgroundView = messageLabel
        self.separatorStyle = .none
    }
    
    
    
    func setNoDataImageMessage(_ message: String,txtColor : UIColor = .black,yPosition : CGFloat = -50, imageName:String? = nil) {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: self.bounds.width, height: self.bounds.height))
       // let imageOrGifName = "nodataFound"
        // if let imageOrGifURL = Bundle.main.url(forResource: imageOrGifName, withExtension: "gif") ?? Bundle.main.url(forResource: imageOrGifName, withExtension: "png") {
        let imageView = UIImageView()
        imageView.contentMode = .scaleAspectFit
        imageView.image = UIImage(named: imageName ?? "")
        //sd_setImage(with: imageOrGifURL)
        view.addSubview(imageView)
        
        let messageLabel = UILabel()
        messageLabel.text = message
        messageLabel.textColor = txtColor
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        messageLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        messageLabel.sizeToFit()
        view.addSubview(messageLabel)
        
        imageView.translatesAutoresizingMaskIntoConstraints = false
        messageLabel.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            imageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            imageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: yPosition), // Adjust this value for vertical positioning
            imageView.widthAnchor.constraint(equalToConstant: 200), // Adjust the width as needed
            imageView.heightAnchor.constraint(equalToConstant: 150), // Adjust the height as needed
            
            messageLabel.topAnchor.constraint(equalTo: imageView.bottomAnchor, constant: 10),
            messageLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            messageLabel.widthAnchor.constraint(equalToConstant: self.bounds.width - 60), // Adjust the width as needed
        ])
        
        self.backgroundView = view
        self.separatorStyle = .none
        //}
    }
    
    func restore() {
        self.backgroundView = nil
        self.separatorStyle = .singleLine
    }
    
}

//MARK:- Extensions UICollection view
extension UICollectionView {
    
    func setNoDataMessage(_ message: String,txtColor:UIColor) {
        let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: self.bounds.size.width, height: self.bounds.size.height))
        messageLabel.text = message
        messageLabel.textColor = txtColor
        messageLabel.numberOfLines = 0
        messageLabel.textAlignment = .center
        messageLabel.font = UIFont(name: "SpaceGrotesk-Medium", size: 16)
        messageLabel.sizeToFit()
        self.backgroundView = messageLabel
    }
    
    
}
extension UITableView {
    
    func setEmptyMessage(_ message: String,font : CGFloat = 20,messageColor: UIColor = .black) {
        let messageLabel = UILabel(frame: CGRect(x: 0, y: 0, width: self.bounds.size.width, height: self.bounds.size.height))
        messageLabel.text = message
        messageLabel.textColor = messageColor
        messageLabel.numberOfLines = 0;
        messageLabel.textAlignment = .center;
        messageLabel.font = UIFont.systemFont(ofSize: font)
        messageLabel.sizeToFit()
        
        self.backgroundView = messageLabel;
        self.separatorStyle = .none;
    }
    
    
}

//MARK: SHOW - IMAGE PICKER
extension UIImageView {
    
    func LoadImage(baseUrl: String,imageUrl: String,color: SDWebImageActivityIndicator = .grayLarge,placeHolder: String = "placeholder (1)") {
        self.sd_imageIndicator = SDWebImageActivityIndicator.white
        self.sd_imageIndicator?.startAnimatingIndicator()
        self.sd_setImage(with: URL(string:baseUrl + imageUrl.replacingOccurrences(of: " ", with: "%20"))) { (img, err, type, urll) in
            if img == nil {
                self.image = UIImage(named: placeHolder)
            }
            self.sd_imageIndicator?.stopAnimatingIndicator()
        }
    }
    
    func imageLoad2(imageUrl: String) {
        let url = URL(string: imageUrl.replacingOccurrences(of: " ", with: "%20"))
        self.kf.indicatorType = .activity
        self.kf.setImage(
            with: url,
            placeholder: UIImage(named: "placeholder (1)"),
            options: [
                .transition(.fade(1)),
                .cacheOriginalImage])
    }
    
    func imageLoad3(imageUrl: String, placeHolder: String = "placeholder (1)") {
        let url = URL(string: imageUrl.replacingOccurrences(of: " ", with: "%20"))
        self.kf.indicatorType = .activity
        self.kf.setImage(
            with: url,
            placeholder: UIImage(named: placeHolder),
            options: [
                .transition(.fade(1)),
                .cacheOriginalImage
            ])
    }
    
    func imageLoadGroup(imageUrl: String) {
        let url = URL(string: imageUrl.replacingOccurrences(of: " ", with: "%20"))
        self.kf.indicatorType = .activity
        self.kf.setImage(
            with: url,
            placeholder: UIImage(systemName: "person.3.fill"),
            options: [
                .transition(.fade(1)),
                .cacheOriginalImage
            ])
    }
    
    func imageLoad4(imageUrl: String) {
        let url = URL(string: imageUrl.replacingOccurrences(of: " ", with: "%20"))
        self.kf.indicatorType = .activity
        self.kf.setImage(
            with: url,
            placeholder: UIImage(named: "placeHolder"),
            options: [
                .transition(.fade(1)),
                .cacheOriginalImage
            ])
    }
    
}

extension UIColor {
    convenience init(hexString: String) {
        let hex = hexString.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int = UInt64()
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(red: CGFloat(r) / 255, green: CGFloat(g) / 255, blue: CGFloat(b) / 255, alpha: CGFloat(a) / 255)
    }
}

extension UIColor {
    convenience init?(hexStringNew: String) {
        var hexString = hexStringNew.trimmingCharacters(in: .whitespacesAndNewlines)
        hexString = hexString.replacingOccurrences(of: "#", with: "")
        
        var hexValue: UInt64 = 0
        
        guard Scanner(string: hexString).scanHexInt64(&hexValue) else {
            return nil
        }
        
        let red = CGFloat((hexValue & 0xff0000) >> 16) / 255.0
        let green = CGFloat((hexValue & 0x00ff00) >> 8) / 255.0
        let blue = CGFloat(hexValue & 0x0000ff) / 255.0
        let alpha = CGFloat(1.0)
        
        self.init(red: red, green: green, blue: blue, alpha: alpha)
    }
}


extension String {
    
    func fileExtension() -> String {
        return URL(fileURLWithPath: self).pathExtension
    }
}

//MARK:- Animations view
func showHiddenView(view: UIView, hidden: Bool) {
    UIView.transition(with: view, duration: 0.3, options: [.beginFromCurrentState,.transitionCrossDissolve], animations: {
        view.isHidden = hidden
    })
}



func downloadFromURL(url:URL) {
    URLSession.shared.downloadTask(with: url) { location, response, error in
        guard let location = location else {
            print("download error:", error ?? "")
            return
        }
        let documents = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        do {
            try FileManager.default.moveItem(at: location, to: documents.appendingPathComponent(response?.suggestedFilename ?? url.lastPathComponent))
            CommonUtilities.shared.showAlert(message: NSLocalizedString("Video downloaded successfully", comment: ""))
        } catch {
            print(error)
        }
    }.resume()
}

extension UIViewController {
    func rootPush(Index : Int,explorePopupValue: Bool) {
        let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
        let redViewController = mainStoryBoard.instantiateViewController(withIdentifier: "TabBarVC") as! TabBarVC
        redViewController.selectedIndex = Index
        explorePopup = explorePopupValue
        UIApplication.shared.windows.first?.rootViewController = redViewController
    }
    
}

func isTapOnText(label: UILabel, text: String, tapLocation: CGPoint, targetText: String) -> Bool {
    guard let attributedText = label.attributedText else { return false }
    
    let textStorage = NSTextStorage(attributedString: attributedText)
    let layoutManager = NSLayoutManager()
    let textContainer = NSTextContainer(size: label.bounds.size)
    textContainer.lineFragmentPadding = 0
    textContainer.maximumNumberOfLines = label.numberOfLines
    textContainer.lineBreakMode = label.lineBreakMode
    
    layoutManager.addTextContainer(textContainer)
    textStorage.addLayoutManager(layoutManager)
    
    guard let targetRange = text.range(of: targetText) else { return false }
    let nsRange = NSRange(targetRange, in: text)
    
    let index = layoutManager.characterIndex(for: tapLocation, in: textContainer, fractionOfDistanceBetweenInsertionPoints: nil)
    
    return NSLocationInRange(index, nsRange)
}


extension UILabel {
    func setColoredText(fullText: String, coloredParts: [(String, UIColor)]) {
        let attributedString = NSMutableAttributedString(string: fullText)
        
        // Apply font to the full string to preserve the label's current font
        attributedString.addAttribute(.font, value: self.font ?? UIFont.systemFont(ofSize: 17), range: NSRange(location: 0, length: fullText.count))
        
        for (substring, color) in coloredParts {
            if let range = fullText.range(of: substring) {
                let nsRange = NSRange(range, in: fullText)
                attributedString.addAttribute(.foregroundColor, value: color, range: nsRange)
            }
        }
        
        self.attributedText = attributedString
    }
}

func parseReactions(from json: String?) -> [String: String] {
    guard let json = json, let data = json.data(using: .utf8),
          let dict = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: String]
    else { return [:] }
    return dict
}

func configureExpand(textView: UITextView, text: String, isExpanded: Bool, font: UIFont, textColor: UIColor) {
    
    textView.isEditable = false
    textView.isScrollEnabled = false
    textView.isSelectable = true
    textView.textContainerInset = .zero
    textView.textContainer.lineFragmentPadding = 0
    textView.linkTextAttributes = [:] // Clear default link attributes
    
    let seeMoreText = "... \(NSLocalizedString("see more", comment: ""))"
    let seeLessText = " \(NSLocalizedString("see less", comment: ""))"
    let seeMoreColor = UIColor.green
    let seeLessColor = UIColor.red
    let linkColor = UIColor.blue
    
    if text.count <= 100 {
        let attributedString = createAttributedStringWithLinks(text: text, font: font, linkColor: linkColor, textColor: textColor)
        textView.attributedText = attributedString
        return
    }
    
    if isExpanded {
        let fullText = text + seeLessText
        let attributedString = createAttributedStringWithLinks(text: fullText, font: font, linkColor: linkColor, textColor: textColor)
        
        // Color the "see less" part
        let range = (fullText as NSString).range(of: seeLessText)
        attributedString.addAttribute(.foregroundColor, value: seeLessColor, range: range)
        
        textView.attributedText = attributedString
    } else {
        let truncatedText = String(text.prefix(80)) + seeMoreText
        let attributedString = createAttributedStringWithLinks(text: truncatedText, font: font, linkColor: linkColor, textColor: textColor)
        
        // Color the "see more" part
        let range = (truncatedText as NSString).range(of: seeMoreText)
        attributedString.addAttribute(.foregroundColor, value: seeMoreColor, range: range)
        
        textView.attributedText = attributedString
    }
}

private func createAttributedStringWithLinks(text: String, font: UIFont, linkColor: UIColor, textColor: UIColor) -> NSMutableAttributedString {
    let attributedString = NSMutableAttributedString(string: text)
    let entireRange = NSRange(location: 0, length: (text as NSString).length)
    
    // Apply font to entire text with default color
    attributedString.addAttribute(.font, value: font, range: entireRange)
    attributedString.addAttribute(.foregroundColor, value: textColor, range: entireRange)
    
    // Detect and style links manually
    let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue)
    detector?.enumerateMatches(in: text, options: [], range: entireRange) { (result, _, _) in
        guard let result = result, result.resultType == .link, let url = result.url else { return }
        
        // Remove any existing foreground color from link range
        attributedString.removeAttribute(.foregroundColor, range: result.range)
        
        // Add link attributes
        attributedString.addAttribute(.foregroundColor, value: linkColor, range: result.range)
        attributedString.addAttribute(.underlineStyle, value: NSUnderlineStyle.single.rawValue, range: result.range)
        attributedString.addAttribute(.link, value: url, range: result.range)
    }
    
    return attributedString
}


func configureExpand(label: UILabel, text: String, isExpanded: Bool) {
    let seeMoreText = "... \(NSLocalizedString("see more", comment: ""))"
    let seeLessText = " \(NSLocalizedString("see less", comment: ""))"
    let seeMoreColor = UIColor.green
    let seeLessColor = UIColor.red
    
    if text.count <= 100 {
        label.text = text
        return
    }
    
    if isExpanded {
        let fullText = text + seeLessText
        let attributedString = NSMutableAttributedString(string: fullText)
        let range = (fullText as NSString).range(of: seeLessText)
        attributedString.addAttribute(.foregroundColor, value: seeLessColor, range: range)
        label.attributedText = attributedString
    } else {
        let truncatedText = String(text.prefix(80)) + seeMoreText
        let attributedString = NSMutableAttributedString(string: truncatedText)
        let range = (truncatedText as NSString).range(of: seeMoreText)
        attributedString.addAttribute(.foregroundColor, value: seeMoreColor, range: range)
        label.attributedText = attributedString
    }
}


extension Data {
    init?(hexString: String) {
        let len = hexString.count / 2
        var data = Data(capacity: len)
        var index = hexString.startIndex
        for _ in 0..<len {
            let nextIndex = hexString.index(index, offsetBy: 2)
            if nextIndex > hexString.endIndex { return nil }
            let byteString = hexString[index..<nextIndex]
            if let num = UInt8(byteString, radix: 16) {
                data.append(num)
            } else {
                return nil
            }
            index = nextIndex
        }
        self = data
    }
}

extension UIImage {
    func fixedOrientation() -> UIImage {
        guard imageOrientation != .up else { return self }
        guard let cgImage = self.cgImage else { return self }
        
        var transform = CGAffineTransform.identity
        
        switch imageOrientation {
        case .down, .downMirrored:
            transform = transform.translatedBy(x: size.width, y: size.height)
            transform = transform.rotated(by: .pi)
        case .left, .leftMirrored:
            transform = transform.translatedBy(x: size.width, y: 0)
            transform = transform.rotated(by: .pi/2)
        case .right, .rightMirrored:
            transform = transform.translatedBy(x: 0, y: size.height)
            transform = transform.rotated(by: -.pi/2)
        default:
            break
        }
        
        switch imageOrientation {
        case .upMirrored, .downMirrored:
            transform = transform.translatedBy(x: size.width, y: 0)
            transform = transform.scaledBy(x: -1, y: 1)
        case .leftMirrored, .rightMirrored:
            transform = transform.translatedBy(x: size.height, y: 0)
            transform = transform.scaledBy(x: -1, y: 1)
        default:
            break
        }
        
        let width = Int(size.width)
        let height = Int(size.height)
        let colorSpace = cgImage.colorSpace ?? CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = cgImage.bitmapInfo
        
        guard let context = CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: cgImage.bitsPerComponent,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: bitmapInfo.rawValue
        ) else {
            return self
        }
        
        context.concatenate(transform)
        
        // Always use original image dimensions for drawing
        let rect = CGRect(x: 0, y: 0, width: CGFloat(width), height: CGFloat(height))
        context.draw(cgImage, in: rect)
        
        guard let newCGImage = context.makeImage() else {
            return self
        }
        
        return UIImage(cgImage: newCGImage, scale: scale, orientation: .up)
    }
}

extension UIImage.Orientation {
    var isLandscape: Bool {
        return self == .left || self == .leftMirrored || self == .right || self == .rightMirrored
    }
}


extension UIViewController {
    func showLoadingIndicator(loadingText : String? = nil) {
        DispatchQueue.main.async {
            let loader = MBProgressHUD.showAdded(to: self.view, animated: true)
            loader.label.text = loadingText
            self.view.isUserInteractionEnabled = false
        }
    }
    
    func hideLoadingIndicator() {
        DispatchQueue.main.async {
            MBProgressHUD.hide(for: self.view, animated: true)
            self.view.isUserInteractionEnabled = true
        }
    }
}



func getOrCreateDeviceId() -> String {
    let defaults = UserDefaults.standard
    let key = "deviceId"
    
    if let existingId = defaults.string(forKey: key), !existingId.isEmpty {
        return existingId
    }
    
    // Generate new unique ID once (prefix + timestamp)
    let newId = "IOS_\(Int(Date().timeIntervalSince1970 * 1000))"
    defaults.set(newId, forKey: key)
    return newId
}

// MARK: - Update or remove reaction in JSON
func putReaction(json: String?, userId: String, emoji: String) -> String {
    var dict: [String: String] = [:]
    
    // Try to decode existing JSON
    if let data = json?.data(using: .utf8),
       let existing = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: String] {
        dict = existing
    }
    
    // Update or remove emoji
    if emoji.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
        dict.removeValue(forKey: userId)
    } else {
        dict[userId] = emoji
    }
    
    // Return JSON string
    if let data = try? JSONSerialization.data(withJSONObject: dict, options: []),
       let jsonString = String(data: data, encoding: .utf8) {
        return jsonString
    }
    
    return "{}"
}


func toDictionary<T: Encodable>(_ encodable: T) -> [String: Any]? {
    guard let data = try? JSONEncoder().encode(encodable),
          let jsonObject = try? JSONSerialization.jsonObject(with: data),
          let dictionary = jsonObject as? [String: Any] else {
        return nil
    }
    return dictionary
}

func makeIconText(iconName: String, text: String, color: UIColor) -> NSAttributedString {
        let imageAttachment = NSTextAttachment()
        
        // Check if image exists
        guard let image = UIImage(named: iconName) else {
            print("⚠️ Image not found: \(iconName)")
            return NSAttributedString(string: text)
        }
        
        // Configure image
        imageAttachment.image = image.withRenderingMode(.alwaysTemplate)
        imageAttachment.bounds = CGRect(x: 0, y: -2, width: 18, height: 18)
        
        // Create attributed string with image
        let iconString = NSAttributedString(attachment: imageAttachment)
        let space = NSAttributedString(string: "  ")
        let textString = NSAttributedString(string: text, attributes: [
            .foregroundColor: color,
            .font: UIFont.systemFont(ofSize: 14, weight: .medium)
        ])
        
        // Combine everything
        let final = NSMutableAttributedString()
        final.append(iconString)
        final.append(space)
        final.append(textString)
        
        // Apply color to the entire string
        final.addAttributes([
            .foregroundColor: color,
            .font: UIFont.systemFont(ofSize: 14, weight: .medium)
        ], range: NSRange(location: 0, length: final.length))
        
        return final
    }


extension UILabel {

    func addImageWith(name: String, behindText: Bool) {

        let attachment = NSTextAttachment()
        attachment.image = UIImage(named: name)
        let attachmentString = NSAttributedString(attachment: attachment)

        guard let txt = self.text else {
            return
        }

        if behindText {
            let strLabelText = NSMutableAttributedString(string: txt)
            strLabelText.append(attachmentString)
            self.attributedText = strLabelText
        } else {
            let strLabelText = NSAttributedString(string: txt)
            let mutableAttachmentString = NSMutableAttributedString(attributedString: attachmentString)
            mutableAttachmentString.append(strLabelText)
            self.attributedText = mutableAttachmentString
        }
    }
    
    
    func imageInLabel(text:String,image:String){
               let attributedString = NSMutableAttributedString(string: "\(text)  ")
               
               // Create an NSTextAttachment to represent the image
               let imageAttachment = NSTextAttachment()
               imageAttachment.image = UIImage(named: image) // Replace with your image name
               
               // Set the image size as per your requirement
               let imageSize = CGSize(width: 20, height: 20)
               imageAttachment.bounds = CGRect(origin: .zero, size: imageSize)
               
               // Create an attributed string with the image attachment
               let imageAttributedString = NSAttributedString(attachment: imageAttachment)
               
               // Append the image to the existing attributed string
               attributedString.append(imageAttributedString)
               
               // Append more text if needed
               
               // Apply the attributed string to the label
               self.attributedText = attributedString
    }
    

    func removeImage() {
        let text = self.text
        self.attributedText = nil
        self.text = text
    }
}

func labelToImage(_ label: UILabel) -> UIImage {
    label.sizeToFit()
    let size = label.bounds.size
    
    UIGraphicsBeginImageContextWithOptions(size, false, 0)
    label.drawHierarchy(in: label.bounds, afterScreenUpdates: true)
    let image = UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
    UIGraphicsEndImageContext()
    return image
}


extension UIViewController {
    
    func showPhotoPermissionAlert() {
        
        let alert = UIAlertController(
            title: "Photo Access Required",
            message: "Please allow photo access in Settings to save images to your gallery.",
            preferredStyle: .alert
        )
        
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        
        alert.addAction(UIAlertAction(title: "Open Settings", style: .default) { _ in
            if let url = URL(string: UIApplication.openSettingsURLString) {
                UIApplication.shared.open(url)
            }
        })
        
        present(alert, animated: true)
    }
}

func formatCallDuration(_ duration: Int) -> String {
    if duration < 60 {
        return "\(duration) sec"
    }

    let minutes = duration / 60
    let seconds = duration % 60

    if seconds == 0 {
        return "\(minutes) min"
    } else {
        return "\(minutes) min \(seconds) sec"
    }
}
