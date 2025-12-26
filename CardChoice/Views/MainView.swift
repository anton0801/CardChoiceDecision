import SwiftUI

struct MainView: View {
    @EnvironmentObject var appData: AppData
    
    var body: some View {
        TabView {
            DecksView()
                .tabItem {
                    Label("Decks", systemImage: "rectangle.stack")
                }
            
            DrawView()
                .tabItem {
                    Label("Draw", systemImage: "hand.draw")
                }
            
            HistoryView()
                .tabItem {
                    Label("History", systemImage: "clock.arrow.circlepath")
                }
            
            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
        .accentColor(.orangeAccent)
        .background(Color.darkBackground.ignoresSafeArea())
        .onAppear {
            appData.loadData()
        }
    }
}

#Preview {
    MainView()
}
