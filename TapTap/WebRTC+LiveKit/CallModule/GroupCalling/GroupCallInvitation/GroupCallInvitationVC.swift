//
//  GroupCallInvitationVC.swift
//  TapTap
//
//  Created by cqlm2 on 08/01/26.
//

import UIKit
import AudioToolbox
import AVFoundation
import Combine

class GroupCallInvitationVC: UIViewController {
    
    @IBOutlet weak var groupImgVw: UIImageView!
    @IBOutlet weak var groupNameLbl: UILabel!
    @IBOutlet weak var callerNameLbl: UILabel!
    @IBOutlet weak var groupInfoContainerView: UIView!
    @IBOutlet weak var callTypeLbl: UILabel!
    
    var groupCallVM = GroupCallViewModel()
    private var cancellables = Set<AnyCancellable>()
    let rippleLayer = CAShapeLayer()
    let ringtone = "callInvitation.mp3"
    var bombSoundEffect: AVAudioPlayer?
    var callId: String?
    var roomId: String?
    var callerName: String?
    var callType = "video"
    var groupImgUrl = String()
    var groupName = String()
    var acceptCallBack: ((_ liveKitURL: String, _ liveKitToken: String, _ callType: String, _ groupName: String, _ groupImgUrl: String, _ callId: String) -> Void)?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if AppCallManager.shared.isCallActive {
            CommonUtilities.shared.showToast(message: NSLocalizedString("Already in a call", comment: ""), color: AppColors.yellowNew.value,textColor: .black)
            self.navigationController?.popViewController(animated: true)
            return
        }
        
        self.checkActiveCallStatus()
        self.bindViewModel()
        self.groupNameLbl.text = self.groupName
        self.groupImgVw.imageLoadGroup(imageUrl: self.groupImgUrl)
        self.callTypeLbl.text = "Incoming group \(callType) call"
        if let callerName = self.callerName, !callerName.isEmpty {
            self.callerNameLbl.text = "\(callerName) is ringing you..."
        } else {
            self.callerNameLbl.text = ""
        }
        
        guard let callId = self.callId, let roomId = self.roomId else {
            self.navigationController?.popViewController(animated: true)
            return
        }
        print("CallId:", callId, "RoomId:", roomId)
    }
    
    deinit {
        self.cancellables.forEach({$0.cancel()})
        self.cleanUp()
    }
    
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        self.addRippleToCallIcon(diameterOffset: 110.0, opacity: 0.4)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.cleanUp()
    }
    
    
    @IBAction func btnIgnoreAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnAcceptAction(_ sender: UIButton) {
        
        if AppCallManager.shared.isCallActive {
            return
        }
        
        guard let callId = callId, let roomId = roomId, let userId = Store.userDetails?.id, userId != 0 else {
            self.navigationController?.popViewController(animated: true)
            return
        }
        self.groupCallVM.acceptGroupCall(callId: callId, roomId: roomId, userId: "\(userId)")
    }
    
}

extension GroupCallInvitationVC {
    
    private func bindViewModel() {
        
        self.groupCallVM.$acceptGroupCallState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleAcceptState(state)
            }.store(in: &cancellables)
        
    }
    
    
    private func handleAcceptState(_ state: AppState<GroupCallingBody>) {
        switch state {
        case .loading:
            self.showLoadingIndicator()
        case .success(let response):
            self.hideLoadingIndicator()
            self.cleanUp()
            guard let liveKitUrl = response?.liveKitURL,
                  let liveKitToken = response?.liveKitToken else {
                self.navigationController?.popViewController(animated: true)
                return
            }
            self.acceptCallBack?(liveKitUrl, liveKitToken, self.callType, self.groupName, self.groupImgUrl, self.callId ?? "")
            self.navigationController?.popViewController(animated: true)
            
            
        case .failure(let error):
            self.hideLoadingIndicator()
            self.cleanUp()
            self.navigationController?.popViewController(animated: true)
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
            
            
        default:
            self.hideLoadingIndicator()
            break
        }
    }

    
    private func checkActiveCallStatus() {
        if AppCallManager.shared.isCallActive {
            self.navigationController?.popViewController(animated: true)
        } else {
            self.playRingTone()
        }
    }
    
    private func addRippleToCallIcon(diameterOffset: CGFloat, opacity: Float) {
        guard self.groupInfoContainerView.bounds.width > 0 else { return }
        
        let diameter = self.groupInfoContainerView.bounds.width
        let maxDiameter = diameter + diameterOffset
        let scale = maxDiameter / diameter
        
        self.rippleLayer.frame = self.groupInfoContainerView.bounds
        self.rippleLayer.path = UIBezierPath(ovalIn: CGRect(origin: .zero, size: self.groupInfoContainerView.bounds.size)).cgPath
        self.rippleLayer.fillColor = UIColor.white.cgColor
        self.rippleLayer.opacity = opacity
        
        self.groupInfoContainerView.layer.addSublayer(self.rippleLayer)
        
        let animation = CABasicAnimation(keyPath: "transform.scale")
        animation.fromValue = 1.0
        animation.toValue = scale
        animation.duration = 1.0
        animation.repeatCount = .infinity
        animation.autoreverses = true
        animation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        animation.beginTime = CACurrentMediaTime()
        animation.timeOffset = 0.4
        
        self.rippleLayer.add(animation, forKey: "ripple")
    }
    
    private func removeRipple() {
        self.rippleLayer.removeFromSuperlayer()
    }
    
    
    func playRingTone() {
        guard let path = Bundle.main.path(forResource: ringtone, ofType: nil) else {
            return
        }
        let url = URL(fileURLWithPath: path)
        
        do {
            self.bombSoundEffect = try AVAudioPlayer(contentsOf: url)
            self.bombSoundEffect?.numberOfLoops = -1
            self.bombSoundEffect?.prepareToPlay()
            self.bombSoundEffect?.volume = 1.0
            self.bombSoundEffect?.play()
        } catch {
            print("Could not load ringtone: \(error.localizedDescription)")
        }
    }
    
    
    private func cleanUp() {
        self.bombSoundEffect?.stop()
        self.removeRipple()
    }
}
