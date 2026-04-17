//
//  WebRTCAudioPlayManager.swift
//  TapTap
//
//  Created by cqlm2 on 13/10/25.
//

import Foundation

final class WebRTCAudioPlayManager {
    static let shared = WebRTCAudioPlayManager()
    
    private weak var currentSenderCell: WebRTCAudioSenderTVC?
    private weak var currentReceiverCell: WebRTCAudioReceiverTVC?
    
    private init() {}
    
    // MARK: - Manage Sender Cell Playback
    func setCurrentCell(_ cell: WebRTCAudioSenderTVC) {
        // Stop any receiver currently playing
        currentReceiverCell?.stopAudioPlayback()
        
        // Stop previous sender if different
        if currentSenderCell != cell {
            currentSenderCell?.stopAudioPlayback()
        }
        currentSenderCell = cell
    }
    
    // MARK: - Manage Receiver Cell Playback
    func setCurrentCell(_ cell: WebRTCAudioReceiverTVC) {
        // Stop any sender currently playing
        currentSenderCell?.stopAudioPlayback()
        
        // Stop previous receiver if different
        if currentReceiverCell != cell {
            currentReceiverCell?.stopAudioPlayback()
        }
        currentReceiverCell = cell
    }
    
    // MARK: - Stop all audio
    func stopCurrentAudio() {
        currentSenderCell?.stopAudioPlayback()
        currentReceiverCell?.stopAudioPlayback()
        currentSenderCell = nil
        currentReceiverCell = nil
    }
}

