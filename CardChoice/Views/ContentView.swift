import SwiftUI

struct ContentView: View {
    @StateObject private var appData = AppData()
    @State private var showSplash = true
    @State private var isFirstLaunch: Bool = UserDefaults.standard.bool(forKey: "hasLaunchedBefore") == false
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
                            showSplash = false
                            if isFirstLaunch {
                                UserDefaults.standard.set(true, forKey: "hasLaunchedBefore")
                            }
                        }
                    }
            } else if isFirstLaunch {
                OnboardingView(onFinish: { isFirstLaunch = false })
                    .environmentObject(appData)
            } else {
                MainView()
                    .environmentObject(appData)
            }
        }
        .preferredColorScheme(.dark)
    }
}

#Preview {
    ContentView()
}
