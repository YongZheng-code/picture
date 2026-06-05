import SwiftUI
import GoogleMobileAds

@main
struct ImageToolApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @State private var showAd = true
    
    var body: some Scene {
        WindowGroup {
            ZStack {
                ContentView()
                    .opacity(showAd ? 0 : 1)
                
                if showAd {
                    AppOpenAdView(isPresented: $showAd)
                        .transition(.opacity)
                }
            }
        }
    }
}

// MARK: - App Delegate
class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // 初始化 AdMob
        MobileAds.shared.start()
        print("AppDelegate: AdMob 初始化完成")
        
        return true
    }
}
