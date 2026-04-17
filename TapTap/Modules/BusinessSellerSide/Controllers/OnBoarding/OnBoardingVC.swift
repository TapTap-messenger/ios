//
//  OnBoardingVC.swift
//  TapTap
//
//  Created by cqlm2 on 08/07/25.
//

import UIKit

class OnBoardingVC: UIViewController {

    let dataArray = [OnBoardStruct(image: "OB1", title: NSLocalizedString("Security & Decentralization", comment: ""), description: NSLocalizedString("Chat freely with end-to-end encryption and decentralized nodes. With top-tier 256‑bit AES security and distributed node servers, your messages and transactions always stay private and under your control.", comment: "")),OnBoardStruct(image: "OB2", title: NSLocalizedString("Languages, Unified Communication", comment: ""), description: NSLocalizedString("Build real connections across borders with seamless automatic translations. Speak your language, converse theirs—Taptapchat unifies it all.", comment: "")),OnBoardStruct(image: "OB3", title: NSLocalizedString("In‑App Wallet & Rewards", comment: ""), description: NSLocalizedString("Use the integrated TapTap Wallet to buy, send, and receive IGSC, USDT, XRP & BNB and reward others for their Stories and public posts.", comment: ""))]
    
    var currentIndex = 0
    let themeYellow = AppColors.yellowNew.value
    
    @IBOutlet weak var pageVw: UIPageControl!
    @IBOutlet weak var collVw: UICollectionView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        pageVw.isUserInteractionEnabled = false
    }

    @IBAction func btnContinue(_ sender: UIButton) {
        sender.isEnabled = false
        
        if currentIndex + 1 < dataArray.count {
            DispatchQueue.main.async {
                self.collVw.layoutIfNeeded()
                let index = IndexPath(item: self.currentIndex + 1, section: 0)
                self.collVw.scrollToItem(at: index, at: .centeredHorizontally, animated: true)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    sender.isEnabled = true
                }
            }
        } else {
            let mainStoryBoard = UIStoryboard(name: "Main", bundle: nil)
            guard let viewController = mainStoryBoard.instantiateViewController(withIdentifier: "SelectLanguageVC") as? SelectLanguageVC else { return }
            self.navigationController?.pushViewController(viewController, animated: true)
        }
        
    }
    
}

extension OnBoardingVC: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UIScrollViewDelegate {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return dataArray.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collVw.dequeueReusableCell(withReuseIdentifier: "OnBoardingCVC", for: indexPath) as? OnBoardingCVC else {
            return UICollectionViewCell()
        }
        cell.imgVw.image = UIImage(named: dataArray[indexPath.item].image)
        
        DispatchQueue.main.async {
            switch indexPath.row {
            case 0 :
                cell.titleLbl.text = self.dataArray[indexPath.item].title
            case 1 : cell.titleLbl.setColoredText(fullText: NSLocalizedString(self.dataArray[indexPath.item].title, comment: ""), coloredParts: [(NSLocalizedString("Languages,", comment: ""),.white),(NSLocalizedString("Unified Communication", comment: ""),self.themeYellow)])
            case 2 : cell.titleLbl.setColoredText(fullText: NSLocalizedString(self.dataArray[indexPath.item].title, comment: ""), coloredParts: [(NSLocalizedString("In‑App", comment: ""),.white),(NSLocalizedString("Wallet", comment: ""),self.themeYellow),("&",.white),(NSLocalizedString("Rewards", comment: ""),self.themeYellow)])
            default: break
            }
        }
        
        
        cell.descLbl.text = dataArray[indexPath.item].description
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return  CGSize(width: collectionView.frame.size.width / 1 , height: collectionView.frame.size.height)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
         return 0
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        let width = scrollView.frame.width - (scrollView.contentInset.left*2)
        let index = scrollView.contentOffset.x / width
        pageVw.currentPage = Int(index)
        currentIndex = Int(index)
    }
    
}

struct OnBoardStruct {
    var image: String
    var title: String
    var description: String
    
}

