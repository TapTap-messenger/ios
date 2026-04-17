//
//  AudioRouteManager.swift
//  TapTap
//
//  Created by cqlm2 on 18/03/26.
//

import AVFoundation

enum AudioOutputType: Equatable {
    case speaker
    case receiver
    case bluetooth(String) // device name
}

final class AudioRouteManager {
    
    static let shared = AudioRouteManager()
    private let session = AVAudioSession.sharedInstance()
    
    private init() {}
    
    // MARK: - Configure
    
    func configure(for callMode: LiveKitCallMode) {
        do {
            if callMode == .audio {
                try session.setCategory(
                    .playAndRecord,
                    mode: .voiceChat,
                    options: [.allowBluetooth, .allowBluetoothHFP]
                )
                try session.setActive(true)
                try session.overrideOutputAudioPort(.none) // receiver
                
            } else {
                try session.setCategory(
                    .playAndRecord,
                    mode: .videoChat,
                    options: [.allowBluetooth, .allowBluetoothHFP, .defaultToSpeaker]
                )
                try session.setActive(true)
                try session.overrideOutputAudioPort(.speaker)
            }
        } catch {
            print("Audio config error:", error)
        }
    }
    
    // MARK: - Available Routes
    
    func availableRoutes(callMode: LiveKitCallMode) -> [AudioOutputType] {
        
        var routes: [AudioOutputType] = []
        
        // Bluetooth devices
        let inputs = session.availableInputs ?? []
        
        for input in inputs {
            if [.bluetoothHFP, .bluetoothLE].contains(input.portType) {
                routes.append(.bluetooth(input.portName))
            }
        }
        
        // Speaker always available
        routes.append(.speaker)
        
        // Receiver only for audio call
        if callMode == .audio {
            routes.append(.receiver)
        }
        
        return routes
    }
    
    // MARK: - Current Route
    
    func currentRoute() -> AudioOutputType {
        let outputs = session.currentRoute.outputs
        
        if let bt = outputs.first(where: {
            [.bluetoothHFP, .bluetoothA2DP, .bluetoothLE].contains($0.portType)
        }) {
            return .bluetooth(bt.portName)
        }
        
        if outputs.contains(where: { $0.portType == .builtInSpeaker }) {
            return .speaker
        }
        
        return .receiver
    }
    
    // MARK: - Switch Route
    
    func switchTo(_ route: AudioOutputType) {
        do {
            switch route {
                
            case .speaker:
                try session.setPreferredInput(nil)
                try session.overrideOutputAudioPort(.speaker)
                
            case .receiver:
                try session.setPreferredInput(nil)
                try session.overrideOutputAudioPort(.none)
                
            case .bluetooth(let name):
                if let input = session.availableInputs?.first(where: {
                    $0.portName == name
                }) {
                    try session.setPreferredInput(input)
                    try session.overrideOutputAudioPort(.none)
                }
            }
            
            try session.setActive(true)
            
        } catch {
            print("Route switch error:", error)
        }
    }
}
