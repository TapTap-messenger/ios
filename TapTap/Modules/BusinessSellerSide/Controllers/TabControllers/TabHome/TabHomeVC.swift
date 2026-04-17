//
//  TabHomeVC.swift
//  TapTap
//
//  Created by cql136 on 02/08/22.
//

import UIKit
import SkeletonView
import Combine
import collection_view_layouts
import Instructions

class TabHomeVC: UIViewController , UITabBarDelegate ,LayoutDelegate, UIPopoverPresentationControllerDelegate {
    
    func cellSize(indexPath: IndexPath) -> CGSize {
        return cellSizes[indexPath.section][indexPath.row]
    }
    
    func adaptivePresentationStyle(for controller: UIPresentationController) -> UIModalPresentationStyle {
        return .none
    }
    
    //MARK: - OUTLETS
    @IBOutlet weak var btnPublicVideo: UIButton!
    @IBOutlet weak var btnShows: UIButton!
    @IBOutlet weak var exploreCollectionview: UICollectionView!
    @IBOutlet weak var privateShowVw: UIView!
    @IBOutlet weak var publicTrendVw: UIView!
    @IBOutlet weak var searchTF: UITextField!
    @IBOutlet weak var addPostBtn: UIButton!
    
    //MARK: - VARIABLES
    enum ListType {
        case publicTrends
        case privateShow
    }
    private var viewModel = HomeListViewModel()
    private var listType : ListType = .publicTrends
    private var cellSizes = [[CGSize]]()
    private var cancellables = Set<AnyCancellable>()
    var coachMarksController = CoachMarksController()
    var highlightGlowLayer: CALayer?
    weak var overlayViewRef: UIView?
    
    //MARK: - LIFE CYCLE
    override func viewDidLoad() {
        super.viewDidLoad()
        self.setUpView()
        self.bindViewModel()
    }
 
    override func viewWillAppear(_ animated: Bool) {
        self.searchTF.text = ""
        
        self.setButtonUI(activeBtn: self.btnPublicVideo,activeVw: self.publicTrendVw, inActiveBtn: self.btnShows,inActiveVw: self.privateShowVw)
        
        self.listType = .publicTrends
        self.viewModel.getPublicTrends()
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.videoCallStatus(notification:)), name: Notification.Name("videoCallStatus"), object: nil)
        if RTMServices.shared.isInCall == false {
            SocketIOManager.sharedInstance.changeCallStatusEmitter()
        }
                
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.stopInstruction()
        NotificationCenter.default.removeObserver(self, name: Notification.Name("videoCallStatus"), object: nil)
    }
 
    
    deinit {
        print("TabHomeVC deinitialized")
        self.cancellables.forEach({$0.cancel()})
    }
    
    //MARK: - ACTION
    @IBAction func btnAddPostAction(_ sender: UIButton) {
        self.searchTF.text = ""
        self.view.endEditing(true)
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "UploadFileVC") as? UploadFileVC else { return }
        vc.modalPresentationStyle = .overFullScreen
        vc.modalTransitionStyle = .crossDissolve
        self.present(vc, animated: true, completion: nil)
    }
    
    @IBAction func btnShowsAction(_ sender: UIButton) {
        self.searchTF.text = ""
        self.view.endEditing(true)
        self.listType = .privateShow
        self.viewModel.getPrivateShows()
        self.setButtonUI(activeBtn: self.btnShows,activeVw: self.privateShowVw, inActiveBtn: self.btnPublicVideo,inActiveVw: self.publicTrendVw)
    }
    
    @IBAction func btnPublicVideoAction(_ sender: UIButton) {
        self.searchTF.text = ""
        self.view.endEditing(true)
        self.listType = .publicTrends
        self.viewModel.getPublicTrends()
        self.setButtonUI(activeBtn: self.btnPublicVideo,activeVw: self.publicTrendVw, inActiveBtn: self.btnShows,inActiveVw: self.privateShowVw)
    }
    
}

//MARK: - COLLECTIONVIEW DELEGATE, DATASOURCE, FLOWLAYOUT
extension TabHomeVC: SkeletonCollectionViewDelegate, SkeletonCollectionViewDataSource , UICollectionViewDelegateFlowLayout  {
    
    func collectionSkeletonView(_ skeletonView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 12
    }
    
    func collectionSkeletonView(_ skeletonView: UICollectionView, cellIdentifierForItemAt indexPath: IndexPath) -> ReusableCellIdentifier {
        return "TabHomeCVC"
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 4
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 4
    }
    
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if listType == .publicTrends {
            return viewModel.trendsBody.count
        } else {
            return viewModel.showsBody.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        guard  let cell = exploreCollectionview.dequeueReusableCell(withReuseIdentifier: "TabHomeCVC", for: indexPath) as? TabHomeCVC else {
            return UICollectionViewCell()
        }
        if listType == .publicTrends {
            cell.postsListing = viewModel.trendsBody[indexPath.row]
        } else {
            cell.storyListing =  viewModel.showsBody[indexPath.row]
        }
        return cell
    }
    
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.searchTF.text = ""
        self.view.endEditing(true)
        if listType == .publicTrends {
            let storyBoard = UIStoryboard(name: "Main", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "ScrollVideoAndImageVC") as? ScrollVideoAndImageVC else { return }
            vc.index = indexPath.row
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        } else {
            let storyBoard = UIStoryboard(name: "PersonalUse", bundle: nil)
            guard let vc = storyBoard.instantiateViewController(withIdentifier: "NewStoryViewVC") as? NewStoryViewVC else { return }
            vc.index = indexPath.row
            vc.hidesBottomBarWhenPushed = true
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
}

//MARK: - API
extension TabHomeVC {
    
    // MARK: Instagram layout
    private func setupCollectionViewLayout() {
        let layout = InstagramLayout()
        layout.delegate = self
        layout.contentPadding = ItemsPadding(horizontal: 4, vertical: 4)
        layout.cellsPadding = ItemsPadding(horizontal: 10, vertical: 10)
        self.exploreCollectionview.collectionViewLayout = layout
        self.exploreCollectionview.setContentOffset(CGPoint.zero, animated: true)
    }
    
    @objc func videoCallStatus(notification: Notification) {
        if let data = notification.object as? [String:Any] {
            if let result = data["videoCallStatus"] as? Bool {
                if result == false {
                    SocketIOManager.sharedInstance.changeCallStatusEmitter()
                }
            }
        }
    }
    
    func setNoData(count:Int) {
        if count == 0 {
            self.exploreCollectionview.setNoDataMessage(NSLocalizedString("Not available", comment: ""), txtColor: .white)
        } else {
            self.exploreCollectionview.backgroundView = nil
        }
    }
    
    //MARK: - FUNCTION
    private func setUpView() {
        self.searchTF.addTarget(self, action: #selector(searchTextChanged(_:)), for: .editingChanged)
        self.exploreCollectionview.delegate = self
        self.exploreCollectionview.dataSource = self
        self.setupCollectionViewLayout()
        let btnPublicVideo = NSLocalizedString("Public trends", comment: "")
        let btnShows = NSLocalizedString("Private shows", comment: "")
        self.btnPublicVideo.setTitle(btnPublicVideo, for: .normal)
        self.btnShows.setTitle(btnShows, for: .normal)
        self.setButtonUI(activeBtn: self.btnPublicVideo,activeVw: self.publicTrendVw, inActiveBtn: self.btnShows,inActiveVw: self.privateShowVw)
        self.exploreCollectionview.isSkeletonable = true
        
    }
    
    private func setAndStartInstrcution() {
        let isShown = UserDefaults.standard.object(forKey: "isShowHomeInstruction") as? Bool ?? false
        if !isShown {
            self.setUpInstruction { [weak self] in
                self?.startInstruction()
            }
        }
    }    
    
    func setButtonUI(activeBtn: UIButton,activeVw:UIView, inActiveBtn: UIButton,inActiveVw: UIView) {
        
        activeBtn.setTitleColor(AppColors.yellowNew.value, for: .normal)
        activeVw.backgroundColor = AppColors.viewBGGrey.value
        inActiveBtn.setTitleColor(AppColors.textColor.value, for: .normal)
        inActiveVw.backgroundColor = .clear

    }
    
    private func bindViewModel() {
        self.viewModel.$trendsState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleTrendsState(state)
            }.store(in: &cancellables)
        
        self.viewModel.$trendsBody
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.exploreCollectionview.reloadData()
                self.setNoData(count: self.viewModel.trendsBody.count)
            }
            .store(in: &cancellables)
        
        
        self.viewModel.$showsState
            .receive(on: DispatchQueue.main)
            .sink { [weak self] state in
                guard let self = self else { return }
                self.handleShowsState(state)
            }.store(in: &cancellables)
        
        
        self.viewModel.$showsBody
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.exploreCollectionview.reloadData()
                self.setNoData(count: self.viewModel.showsBody.count)
            }
            .store(in: &cancellables)
        
    }
    
    
    private func handleTrendsState(_ state: AppState<HomeListModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.exploreCollectionview.showAnimatedGradientSkeleton()
        case .success:
            self.exploreCollectionview.hideSkeleton()
            self.exploreCollectionview.reloadData()
            self.setNoData(count: self.viewModel.trendsBody.count)
            self.setAndStartInstrcution()
        case .failure(let error):
            print("error",error)
            self.setNoData(count:0)
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    
    private func handleShowsState(_ state: AppState<StoryListingModel>) {
        switch state {
            
        case .loading:
            print("Loading stated")
            self.exploreCollectionview.showAnimatedGradientSkeleton()
        case .success(_):
            self.exploreCollectionview.hideSkeleton()
            self.exploreCollectionview.reloadData()
            self.setNoData(count: self.viewModel.showsBody.count)
        case .failure(let error):
            print("error",error)
            self.setNoData(count:0)
            CommonUtilities.shared.showAlert(message: error.localizedDescription)
        default: break
            
        }
    }
    
    
    @objc private func searchTextChanged(_ textField: UITextField) {
        if self.listType == .publicTrends {
            self.viewModel.searchTrends(query: textField.text ?? "")
        } else {
            self.viewModel.searchShows(query: textField.text ?? "")
        }
    }
    
}


struct StoryModelLocal {
    var id: Int?
    var media,videoDuration: String?
    var type, created: Int?
    var user: User?
    var storyCount: Int?
    var storyIndex: Int?
}
