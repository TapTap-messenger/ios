//
//  EmojiPopupVc.swift
//  TapTap
//
//  Created by cqlm2 on 12/11/24.
//

import UIKit

class EmojiPopupVc: UIViewController, UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    var emojiList = ["😍", "😩", "😔", "😑", "😃","👍", "❤️", "😂", "😲", "😢", "😡","🔥", "💯", "🚀", "🤯", "👏", "🙌", "🤝", "💎", "🤑", "🫶"]
    
    @IBOutlet weak var collVw: UICollectionView!
    @IBOutlet weak var collVwHeight: NSLayoutConstraint!
    var callBack: ((String)->())?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.backgroundColor = .black.withAlphaComponent(0.5)
        collVw.reloadData()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        collVw.addObserver(self, forKeyPath: "contentSize", options: .new, context: nil)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        collVw.removeObserver(self, forKeyPath: "contentSize")
    }
    override func observeValue(forKeyPath keyPath: String?, of object: Any?, change: [NSKeyValueChangeKey : Any]?, context: UnsafeMutableRawPointer?) {
        if (keyPath == "contentSize") {
            if let newvalue = change?[.newKey]{
                let newsize  = newvalue as! CGSize
                collVwHeight.constant = newsize.height
            }
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        if touches.first?.view == self.view {
            self.dismiss(animated: true)
        }
    }
 
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return emojiList.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "EmojiPopupCVC", for: indexPath) as? EmojiPopupCVC else { return UICollectionViewCell() }
        cell.imgVw.isHidden = true
        cell.lbl.text = emojiList[indexPath.item]
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 8
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 20
    }
    
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        cell.alpha = 0
        cell.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)

        UIView.animate(withDuration: 0.4, delay: 0.03 * Double(indexPath.item), usingSpringWithDamping: 0.7, initialSpringVelocity: 0.3, options: [], animations: {
            cell.alpha = 1
            cell.transform = CGAffineTransform.identity
        }, completion: nil)
    }

    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (collectionView.frame.size.width / 5) - 20, height: 70)
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        guard let cell = collectionView.cellForItem(at: indexPath) as? EmojiPopupCVC  else { return }
        UIView.animate(withDuration: 0.4, animations: {
            cell.lbl.transform = CGAffineTransform(scaleX: 1.4, y: 1.4)
        },completion: { _ in
            UIView.animate(withDuration: 0.3) {
                cell.lbl.transform = CGAffineTransform.identity
                self.dismiss(animated: true) {
                    self.callBack?(self.emojiList[indexPath.item].description)
                }
            }
        })
    }
    
}

class EmojiPopupCVC : UICollectionViewCell {
    @IBOutlet weak var imgVw: UIImageView!
    @IBOutlet weak var lbl: UILabel!
}


class LastRowCenteredLayout: UICollectionViewFlowLayout {
    override func layoutAttributesForElements(in rect: CGRect) -> [UICollectionViewLayoutAttributes]? {
        guard var elementAttributes = super.layoutAttributesForElements(in: rect) else { return nil }
        guard elementAttributes.count > 0 else { return elementAttributes }

        elementAttributes = elementAttributes.map { $0.copy() as! UICollectionViewLayoutAttributes }

        let minY = elementAttributes.last!.frame.minY
        let lastRowAttrs = elementAttributes.reversed().filter { $0.frame.minY == minY }

        guard lastRowAttrs.count < 3, let first = elementAttributes.first,
                let last = elementAttributes.last else {
            return elementAttributes
        }

        let horizontalPadding = rect.width - first.frame.minX - last.frame.maxX
        let horizontalShift = horizontalPadding / 2.0

        for attrs in lastRowAttrs {
            attrs.frame = attrs.frame.offsetBy(dx: horizontalShift, dy: 0)
        }

        return elementAttributes
    }
}
