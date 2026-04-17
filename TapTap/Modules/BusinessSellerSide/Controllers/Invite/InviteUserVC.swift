//
//  InviteUserVC.swift
//  TapTap
//
//  Created by CQL on 07/08/23.

import Contacts
import UIKit
import ContactsUI
import MessageUI

class InviteUserVC: UIViewController,CNContactPickerDelegate {
       
    // MARK: - OUTLETS
    @IBOutlet weak var tvlView: UITableView!
    @IBOutlet weak var searchTF: UITextField!
    
    // MARK: - VARIABLES
    var contacts : [ContactModel] = []
    var filterContacts : [ContactModel] = []
    let contactStore = CNContactStore()
    
    // MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        searchTF.delegate = self
        searchTF.autocorrectionType = .no
        setup()
        isContactsAuthorized()
        NotificationCenter.default.addObserver(self, selector: #selector(appEnterForGround), name: UIApplication.willEnterForegroundNotification, object: nil)
    }
    
    deinit{
        NotificationCenter.default.removeObserver(self)
    }
    
    
    
    private func setup() {
        tvlView.delegate = self
        tvlView.dataSource  = self
    }
    
    @objc func appEnterForGround(){
        print("appEnterForGround")
        isContactsAuthorized()
    }
    

    fileprivate func isContactsAuthorized() {
        
        let status = CNContactStore.authorizationStatus(for: .contacts)
        let store = CNContactStore()
        
        switch status {
        case .notDetermined:
            store.requestAccess(for: .contacts) { (granted, error) in
                if granted {
                    // If access is granted, fetch contacts
                    self.loadContacts()
                } else {
                    // If access is denied, show an alert to inform the user
                    self.showContactAccessDeniedAlert()
                }
            }
        case .authorized:
            self.loadContacts()
            break
        case .denied, .restricted:
            self.showContactAccessDeniedAlert()
            break
        case .limited:
            self.loadContacts()
        @unknown default:
            break
        }
    }
    
    func showContactAccessDeniedAlert() {
        CommonUtilities.shared.showAlert(title: NSLocalizedString("No Access to get the contacts", comment: ""), message: NSLocalizedString("Please approve access to your contact list to use this feature", comment: ""), actionTitles: ["Ok","Settings"], actions: [{ action in
            
        },{ action in
            if let settingsURL = URL(string: UIApplication.openSettingsURLString) {
                        UIApplication.shared.open(settingsURL, options: [:], completionHandler: nil)
                    }
        },nil])
    }
    
    func loadContacts() {
        let contactStore = CNContactStore()
        let keys = [CNContactGivenNameKey, CNContactFamilyNameKey, CNContactPhoneNumbersKey]
        let request = CNContactFetchRequest(keysToFetch: keys as [CNKeyDescriptor])
        DispatchQueue.global().async {
            do {
                try contactStore.enumerateContacts(with: request) { (contact, stop) in
                    for object:CNLabeledValue in contact.phoneNumbers {
                        let mobileObject  = object.value
                        var givenName = contact.givenName
                        if givenName.isEmpty == true {
                            givenName = "Unknown"
                        }
                        if let mobile = mobileObject.value(forKey: "digits") as? String {
                            let cmodel = ContactModel.init(name: givenName, phone: mobile)
                            self.contacts.append(cmodel)
                            self.filterContacts.append(cmodel)
                            print(cmodel)
                        }
                    }
                    DispatchQueue.main.async {
                        self.tvlView.reloadData()
                    }
                }
            }catch {
                print("Error fetching contacts-------: \(error)")
            }

        }
                
        
    }
    
    @objc func btnInvite(_ sender :UIButton) {
        
        guard MFMessageComposeViewController.canSendText() else {
            print("This device cannot send text messages.")
            return
        }
        
        let messageComposeVC = MFMessageComposeViewController()
        messageComposeVC.messageComposeDelegate = self
        messageComposeVC.recipients = [(contacts[sender.tag].phone)]
        messageComposeVC.body = "https://apps.apple.com/in/app/taptap-messenger/id6473171245"
        self.present(messageComposeVC, animated: true, completion: nil)
        
    }
    
    // MARK: - ACTION
    @IBAction func btnBackAction(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }

}


extension InviteUserVC : UITextFieldDelegate {
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if let text = textField.text,
           let textRange = Range(range, in: text) {
            let updatedText = text.replacingCharacters(in: textRange,with: string)
            let trimmedString = updatedText.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "\n", with: "")
            if trimmedString == "" {
               contacts = filterContacts
            } else {
                contacts = self.filterContacts.filter({ val in
                   let name = val.name.lowercased().contains(trimmedString.lowercased())
                   let number = val.phone.lowercased().contains(trimmedString.lowercased())
                    return name || number
                })
            }
            self.tvlView.reloadData()
        }
        return true
    }
}

// MARK: - TBL DELEGATE DATASOURCE
extension InviteUserVC: UITableViewDelegate, UITableViewDataSource {
    
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return contacts.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = self.tvlView.dequeueReusableCell(withIdentifier: "InviteUserTVC") as! InviteUserTVC
        
        cell.lblName.text = contacts[indexPath.row].name
        cell.lblNumber.text = (contacts[indexPath.row].phone)
        cell.btnInvite.setTitle(NSLocalizedString("INVITE", comment: ""), for: .normal)
        cell.btnInvite.tag = indexPath.row
        cell.btnInvite.addTarget(self, action: #selector(btnInvite(_:)), for: .touchUpInside)
        
        return cell
    }
    

}
extension InviteUserVC: MFMessageComposeViewControllerDelegate {
    func messageComposeViewController(_ controller: MFMessageComposeViewController, didFinishWith result: MessageComposeResult) {
            switch result {
            case .sent:
                print("Message sent successfully!")
            case .cancelled:
                print("Message sending cancelled.")
            case .failed:
                print("Failed to send message.")
            @unknown default:
                print("Unknown result.")
            }
            
            controller.dismiss(animated: true, completion: nil)
        }
    
}



struct ContactModel: Codable {
    var name:String = ""
    var phone:String = ""
}
