import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var appData: AppData
    @State private var showShare = false
    @State private var showResetAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                Picker("Theme", selection: $appData.selectedTheme) {
                    Text("Dark").tag(AppData.Theme.dark)
                    Text("Fire").tag(AppData.Theme.fire)
                    Text("Crimson").tag(AppData.Theme.crimson)
                }
                Toggle("Sound", isOn: $appData.soundOn)
                Toggle("Vibration", isOn: $appData.vibrationOn)
                Toggle("No-repeat default", isOn: $appData.noRepeatDefault)
                
                Section(header: Text("Favorites")) {
                    if appData.favorites.isEmpty {
                        Text("No favorites yet")
                    } else {
                        List {
                            ForEach(appData.favorites, id: \.self) { fav in
                                Text(fav)
                            }
                            .onDelete { indexSet in
                                appData.favorites.remove(atOffsets: indexSet)
                                appData.saveData()
                            }
                        }
                    }
                }
                
//                Button("Export history (CSV)") {
//                    showShare = true
//                }
//                .sheet(isPresented: $showShare) {
//                    ActivityView(text: appData.exportCSV())
//                }
                
                Button("Reset data", role: .destructive) {
                    showResetAlert = true
                }
                .alert(isPresented: $showResetAlert) {
                    Alert(
                        title: Text("Reset Data"),
                        message: Text("Are you sure you want to reset all data?"),
                        primaryButton: .destructive(Text("Reset")) {
                            appData.resetData()
                        },
                        secondaryButton: .cancel()
                    )
                }
                
                Section(header: Text("About")) {
                    Text("Privacy Policy")
                    Text("About Card Choice")
                }
            }
            .navigationTitle("Settings")
            .onChange(of: appData.selectedTheme) { _ in appData.saveData() }
            .onChange(of: appData.soundOn) { _ in appData.saveData() }
            .onChange(of: appData.vibrationOn) { _ in appData.saveData() }
            .onChange(of: appData.noRepeatDefault) { _ in appData.saveData() }
        }
    }
}
