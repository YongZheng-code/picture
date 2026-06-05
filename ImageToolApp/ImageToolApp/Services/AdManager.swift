import Foundation
import GoogleMobileAds
import SwiftUI

class AdManager: NSObject, ObservableObject {
    static let shared = AdManager()
    
    @Published var isAdLoaded = false
    @Published var showAd = false
    @Published var adDismissed = false
    
    private var appOpenAd: AppOpenAd?
    private var loadTime: Date?
    
    // 广告单元 ID（测试 ID）
    // 正式 ID: ca-app-pub-1235962462082258/1817880671
    private let adUnitID = "ca-app-pub-3940256099942544/9257395921"
    
    // 广告有效期（4小时）
    private let timeoutInterval: TimeInterval = 4 * 60 * 60
    
    override init() {
        super.init()
        // 初始化 AdMob
        MobileAds.shared.start()
        print("AdManager 初始化完成")
    }
    
    // 加载开屏广告
    func loadAppOpenAd() {
        print("开始加载开屏广告...")
        let request = Request()
        
        AppOpenAd.load(
            with: adUnitID,
            request: request
        ) { [weak self] ad, error in
            if let error = error {
                print("开屏广告加载失败: \(error.localizedDescription)")
                self?.isAdLoaded = false
                return
            }
            
            self?.appOpenAd = ad
            self?.appOpenAd?.fullScreenContentDelegate = self
            self?.loadTime = Date()
            self?.isAdLoaded = true
            print("开屏广告加载成功！")
        }
    }
    
    // 检查广告是否有效
    private func isAdValid() -> Bool {
        guard let loadTime = loadTime else { return false }
        let now = Date()
        let timeInterval = now.timeIntervalSince(loadTime)
        return timeInterval < timeoutInterval && appOpenAd != nil
    }
    
    // 尝试显示广告（带回调）
    func tryToPresentAd(from viewController: UIViewController, completion: @escaping (Bool) -> Void) {
        guard isAdValid(), let ad = appOpenAd else {
            print("广告无效或未加载，无法展示")
            completion(false)
            return
        }
        
        print("正在展示广告...")
        ad.present(from: viewController)
        completion(true)
    }
}

// MARK: - FullScreenContentDelegate
extension AdManager: FullScreenContentDelegate {
    func adDidDismissFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("广告已关闭")
        appOpenAd = nil
        isAdLoaded = false
        showAd = false
        adDismissed = true
    }
    
    func ad(_ ad: FullScreenPresentingAd, didFailToPresentFullScreenContentWithError error: Error) {
        print("广告展示失败: \(error.localizedDescription)")
        appOpenAd = nil
        isAdLoaded = false
        showAd = false
        adDismissed = true
    }
    
    func adWillPresentFullScreenContent(_ ad: FullScreenPresentingAd) {
        print("广告即将展示")
        showAd = true
    }
}

// MARK: - SwiftUI 广告视图
struct AppOpenAdView: UIViewControllerRepresentable {
    @ObservedObject var adManager = AdManager.shared
    @Binding var isPresented: Bool
    
    func makeUIViewController(context: Context) -> UIViewController {
        let viewController = AppOpenAdViewController(adManager: adManager, isPresented: $isPresented)
        return viewController
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

// MARK: - AppOpenAdViewController
class AppOpenAdViewController: UIViewController {
    let adManager: AdManager
    var isPresented: Binding<Bool>
    var skipButton: UIButton?
    var countdownTimer: Timer?
    var countdown = 5
    var checkAdTimer: Timer?
    var maxWaitTime: TimeInterval = 10 // 最多等待10秒
    var startTime: Date?
    
    init(adManager: AdManager, isPresented: Binding<Bool>) {
        self.adManager = adManager
        self.isPresented = isPresented
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 设置背景色
        view.backgroundColor = UIColor(red: 0.85, green: 0.95, blue: 0.98, alpha: 1.0)
        
        // 添加加载指示器
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.startAnimating()
        view.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: view.centerYAnchor)
        ])
        
        // 添加"跳过"按钮
        let skipBtn = UIButton(type: .system)
        skipBtn.setTitle("跳过 (5)", for: .normal)
        skipBtn.setTitleColor(.darkGray, for: .normal)
        skipBtn.titleLabel?.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        skipBtn.backgroundColor = UIColor.white.withAlphaComponent(0.8)
        skipBtn.layer.cornerRadius = 15
        skipBtn.translatesAutoresizingMaskIntoConstraints = false
        skipBtn.addTarget(self, action: #selector(skipTapped), for: .touchUpInside)
        view.addSubview(skipBtn)
        self.skipButton = skipBtn
        
        NSLayoutConstraint.activate([
            skipBtn.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            skipBtn.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            skipBtn.widthAnchor.constraint(equalToConstant: 80),
            skipBtn.heightAnchor.constraint(equalToConstant: 30)
        ])
        
        // 开始加载广告
        startTime = Date()
        adManager.loadAppOpenAd()
        
        // 开始倒计时
        startCountdown()
        
        // 开始检查广告是否加载完成
        startCheckingAd()
    }
    
    func startCountdown() {
        countdownTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.countdown -= 1
            
            DispatchQueue.main.async {
                if self.countdown <= 0 {
                    self.skipButton?.setTitle("跳过", for: .normal)
                } else {
                    self.skipButton?.setTitle("跳过 (\(self.countdown))", for: .normal)
                }
            }
        }
    }
    
    func startCheckingAd() {
        checkAdTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            // 检查广告是否已加载
            if self.adManager.isAdLoaded {
                self.checkAdTimer?.invalidate()
                self.showAd()
                return
            }
            
            // 检查是否超时
            if let startTime = self.startTime,
               Date().timeIntervalSince(startTime) > self.maxWaitTime {
                self.checkAdTimer?.invalidate()
                print("广告加载超时，进入主界面")
                self.dismissAd()
            }
        }
    }
    
    func showAd() {
        print("尝试展示广告...")
        adManager.tryToPresentAd(from: self) { [weak self] success in
            if !success {
                print("广告展示失败，进入主界面")
                self?.dismissAd()
            }
        }
        
        // 监听广告关闭
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] timer in
            guard let self = self else {
                timer.invalidate()
                return
            }
            
            if self.adManager.adDismissed {
                timer.invalidate()
                self.dismissAd()
            }
        }
    }
    
    @objc func skipTapped() {
        print("用户点击跳过")
        countdownTimer?.invalidate()
        checkAdTimer?.invalidate()
        dismissAd()
    }
    
    func dismissAd() {
        countdownTimer?.invalidate()
        checkAdTimer?.invalidate()
        
        DispatchQueue.main.async {
            self.isPresented.wrappedValue = false
        }
    }
    
    deinit {
        countdownTimer?.invalidate()
        checkAdTimer?.invalidate()
        print("AppOpenAdViewController 已释放")
    }
}
