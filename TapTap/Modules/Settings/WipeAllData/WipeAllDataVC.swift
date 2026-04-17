//
//  WipeAllDataVC.swift
//  TapTap
//
//  Created by cqlm2 on 06/02/26.
//

import UIKit
import LocalAuthentication

class WipeAllDataVC: UIViewController {

    @IBOutlet weak var storageLbl: UILabel!
    @IBOutlet weak var titleLbl: UILabel!
    
    var titleName = String()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        titleLbl.text = titleName
        let entitySizes = CoreDataHelper.shared.storageForAllEntities()
        let total = entitySizes.values.reduce(0, +)
        storageLbl.text = ByteCountFormatter.string(fromByteCount: total, countStyle: .file)
    
    }

    @IBAction func btnBack(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    
    
    @IBAction func btnWipeAction(_ sender: UIButton) {
        let storyBoard = UIStoryboard(name: "Settings", bundle: nil)
        guard let vc = storyBoard.instantiateViewController(withIdentifier: "WipeAllDataPopupVC") as? WipeAllDataPopupVC else { return }
        vc.modalTransitionStyle = .crossDissolve
        vc.modalPresentationStyle = .overCurrentContext
        vc.callBack = { [weak self] in
            guard let self = self else { return }
            self.authenticateUser()
        }

        self.present(vc, animated: true)
        
    }
    
    private func clearAllData() {
        self.showLoadingIndicator(loadingText: NSLocalizedString("Deleting data…", comment: ""))

        DispatchQueue.main.async {
            CoreDataHelper.shared.wipeAllDataWithoutRestart()
            self.deleteMediaFiles()
          
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) {
                self.hideLoadingIndicator()
                self.navigationController?.popViewController(animated: true)
                CommonUtilities.shared.showToast(message: NSLocalizedString("Data wiped successfully", comment: ""), color: AppColors.yellowNew.value, textColor: .black)
            }
        }
    }
    
    private func formattedSize(_ bytes: Int64) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: bytes)
    }

    func authenticateUser() {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: "Confirm to wipe all local app data") { success, _ in
                if success {
                    DispatchQueue.main.async {
                        self.clearAllData()
                    }
                }
            }
        } else {
            self.clearAllData()
        }
    }
    
    func deleteMediaFiles() {
        let fm = FileManager.default
        let directories: [FileManager.SearchPathDirectory] = [.documentDirectory,.cachesDirectory]

        directories.forEach { dir in
            if let url = fm.urls(for: dir, in: .userDomainMask).first {
                if let files = try? fm.contentsOfDirectory(at: url,
                                                           includingPropertiesForKeys: nil,
                                                           options: []) {
                    files.forEach { try? fm.removeItem(at: $0) }
                }
            }
        }
    }



}
