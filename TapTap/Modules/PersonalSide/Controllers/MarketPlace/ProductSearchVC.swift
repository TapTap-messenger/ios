//
//  ProductSearchVC.swift
//  TapTap
//
//  Created by cqlm2 on 27/06/24.
//

import UIKit

class ProductSearchVC: UIViewController {
    
    @IBOutlet weak var searchTF: UITextField!
    @IBOutlet weak var tblVw: UITableView!
    
    var viewModel = ProductDetailsOrListViewModel()
    private var searchWorkItem: DispatchWorkItem?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tblVw.delegate = self
        tblVw.dataSource = self
        searchTF.delegate = self
        searchTF.returnKeyType = .done
        searchTF.clearButtonMode = .whileEditing
        self.tblVw.register(UINib(nibName: "AllCategoryTVC", bundle: nil), forCellReuseIdentifier: "AllCategoryTVC")
        if let clearButton = searchTF.value(forKeyPath: "_clearButton") as? UIButton {
            clearButton.setImage(UIImage(named:"tfClearButtonIcon"), for: .normal)
        }
        self.tblVw.setNoDataMessage(NSLocalizedString("Search for Product",comment: ""), txtColor: .white)
        searchTF.becomeFirstResponder()
    }
    
    private func getSearchData(searchKeywork:String) {
        searchWorkItem?.cancel()
        searchWorkItem = DispatchWorkItem {
            if searchKeywork.isEmpty {
                self.viewModel.searchListBody?.removeAll()
                self.tblVw.reloadData()
            } else {
                self.viewModel.searchProductAPI(searchKeywork: searchKeywork) {
                    self.tblVw.reloadData()
                }
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5, execute: searchWorkItem!)
    }
    
    
    @IBAction func btnBackAction(_ sender: UIButton){
        self.navigationController?.popViewController(animated: true)
    }
}


extension ProductSearchVC : UITextFieldDelegate {
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if let currentText = (textField.text as NSString?)?.replacingCharacters(in: range, with: string) {
            getSearchData(searchKeywork: currentText)
        }
        return true
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    
    func textFieldShouldClear(_ textField: UITextField) -> Bool {
        viewModel.searchListBody?.removeAll()
        tblVw.reloadData()
        textField.text = ""
        return true
    }
}

extension ProductSearchVC :  UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if viewModel.searchListBody?.count == 0 {
            self.tblVw.setNoDataMessage(NSLocalizedString("Search for Product",comment: ""), txtColor: .white)
        } else {
            self.tblVw.backgroundView = nil
        }
        return viewModel.searchListBody?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tblVw.dequeueReusableCell(withIdentifier: "AllCategoryTVC", for: indexPath) as? AllCategoryTVC else { return UITableViewCell() }
        cell.favBtn.isHidden = true
        cell.listing = viewModel.searchListBody?[indexPath.row]
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if let productId = viewModel.searchListBody?[indexPath.row].id {
            let stry = UIStoryboard(name: "PersonalUse", bundle: nil)
            guard let vc = stry.instantiateViewController(withIdentifier: "ProductDetailsVC") as? ProductDetailsVC else { return }
            vc.productId = productId
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
}
