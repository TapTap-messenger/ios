import UIKit
import AVFoundation
import MediaToolbox
import MediaPlayer

class MusicPlayerManager: NSObject, AVAudioPlayerDelegate {
    
    static let shared = MusicPlayerManager() // Singleton instance
       
       var player: AVAudioPlayer?
       var isPlaying: Bool = false // Track whether audio is currently playing
       
       private override init() {
           super.init()
       }
       
       func playMusic(_ musicUrl: String?, fromTime currentTime: TimeInterval = 0) {
           guard let musicUrl = musicUrl, let url = URL(string: musicUrl) else {
                print("Invalid URL")
                return
            }
            
            let audioSession = AVAudioSession.sharedInstance()
            do {
                try audioSession.setCategory(.playback, mode: .default, options: [])
                try audioSession.setActive(true)
            } catch {
                print("Error setting audio session category for playback: \(error.localizedDescription)")
                return
            }
            
            URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
                guard let self = self else { return }
                
                if let error = error {
                    print("Error loading music: \(error.localizedDescription)")
                    return
                }
                
                guard let data = data else {
                    print("No data received for music URL: \(url)")
                    return
                }
                
                do {
                    // Check if player is already playing
                    if self.isPlaying {
                        // If already playing, stop the player
                        self.player?.stop()
                    }
                    
                    // Create new AVAudioPlayer instance
                    self.player = try AVAudioPlayer(data: data)
                    self.player?.delegate = self
                    self.player?.prepareToPlay()
                    self.player?.currentTime = currentTime // Set the current time if provided
                    self.player?.volume = 1.0
                    self.player?.play()
                    self.isPlaying = true // Update isPlaying status
                    NotificationCenter.default.post(name: .handleAudioPlayerDidStartedPlaying, object: nil)
                } catch {
                    print("Error creating AVAudioPlayer: \(error.localizedDescription)")
                }
            }.resume()
       }
       
       func pauseMusic() {
           player?.pause()
           isPlaying = false
       }
       
       func resumeMusic() {
           player?.play()
           isPlaying = true
       }
       
       func stopMusic() {
           player?.stop()
           isPlaying = false
       }
       
       func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
           print("Audio player did finish playing: \(flag)")
           NotificationCenter.default.post(name: .audioPlayerDidFinishPlaying, object: nil)
           isPlaying = false // Update isPlaying status
       }
}


class AudioPlayerManager {
    static let shared = AudioPlayerManager()
    var player: AVPlayer?
    
    func playAudioFromURL(url: URL) {
        let playerItem = AVPlayerItem(url: url)
        player = AVPlayer(playerItem: playerItem)
        player?.play()
    }
    
    func stopAudio() {
        player?.pause()
    }
}

class AudioPlayerManagerClass: NSObject, AVAudioPlayerDelegate {
    
    var audioPlayer: AVAudioPlayer?

       func configureAudioSession() {
           do {
               try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
               try AVAudioSession.sharedInstance().setActive(true)
           } catch {
               print("Failed to set audio session category: \(error)")
           }
       }

       func downloadAndSaveAudio(from url: URL, completion: @escaping (Error?, String) -> Void) {
           let documentsDirectoryURL = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
           let finalFilename = "\(UUID().uuidString).mp3"
           let destinationUrl = documentsDirectoryURL.appendingPathComponent(finalFilename)

           if FileManager.default.fileExists(atPath: destinationUrl.path) {
               print("File already exists at: \(destinationUrl.path)")
               completion(nil, destinationUrl.path)
               return
           }

           let task = URLSession.shared.downloadTask(with: url) { location, response, error in
               guard let location = location, error == nil else {
                   completion(error, "")
                   return
               }

               do {
                   try FileManager.default.moveItem(at: location, to: destinationUrl)
                   print("File downloaded and saved at: \(destinationUrl.path)")
                   completion(nil, destinationUrl.path)
               } catch {
                   print("Error saving file: \(error)")
                   completion(error, "")
               }
           }
           task.resume()
       }
    
    
    func saveAudio(urlString: String, fileName: String, completion: @escaping (Error?, URL?) -> Void) {
            DispatchQueue.global().async {
                let url = URL(string: urlString)
                let resourceDocPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).last!
                let pdfNameFromUrl = "\(appName+dateFormat.fullDate.rawValue)-\(fileName)"
                let actualPath = resourceDocPath.appendingPathComponent(pdfNameFromUrl)
                
                if FileManager.default.fileExists(atPath: actualPath.path) {
                    DispatchQueue.main.async {
                        completion(nil, actualPath)
                    }
                } else {
                    do {
                        let pdfData = try Data(contentsOf: url!)
                        try pdfData.write(to: actualPath, options: .atomic)
                        print("audio successfully saved!")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
                            completion(nil, actualPath)
                        }
                    } catch {
                        completion(error, nil)
                        print("audio could not be saved")
                    }
                }
            }
        }
    
    
    func playLocalAudio(from url: URL) {
        configureAudioSession()
        
        do {
            let fileAttributes = try FileManager.default.attributesOfItem(atPath: url.path)
            let fileSize = fileAttributes[.size] as? UInt64 ?? 0
            print("File size: \(fileSize) bytes")
        } catch {
            print("Error retrieving file attributes: \(error)")
        }
        
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer?.delegate = self
            try audioPlayer?.prepareToPlay()
            audioPlayer?.play()
            print("Audio is playing from: \(url)")
        } catch {
            print("Error initializing AVAudioPlayer: \(error)")
        }
    }
}
