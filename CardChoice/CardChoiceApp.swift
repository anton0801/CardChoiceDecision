import SwiftUI

@main
struct CardChoiceApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}

extension Color {
    static let darkBackground = Color.black
    static let darkRed = Color(red: 0.3, green: 0.1, blue: 0.1)
    static let orangeAccent = Color.orange
    static let goldAccent = Color(red: 0.8, green: 0.6, blue: 0.2)
    
    static func background(for theme: AppData.Theme) -> LinearGradient {
        switch theme {
        case .dark:
            return LinearGradient(gradient: Gradient(colors: [.black, .gray]), startPoint: .top, endPoint: .bottom)
        case .fire:
            return LinearGradient(gradient: Gradient(colors: [.black, .red, .orange]), startPoint: .top, endPoint: .bottom)
        case .crimson:
            return LinearGradient(gradient: Gradient(colors: [.black, Color(red: 0.5, green: 0.1, blue: 0.2)]), startPoint: .top, endPoint: .bottom)
        }
    }
    
    static func accent(for theme: AppData.Theme) -> Color {
        switch theme {
        case .dark: return .white
        case .fire: return .orange
        case .crimson: return .goldAccent
        }
    }
    
    static func deckBackground(for colorTheme: String) -> LinearGradient {
        switch colorTheme {
        case "redFire":
            return LinearGradient(gradient: Gradient(colors: [.red, .black]), startPoint: .top, endPoint: .bottom)
        case "darkGold":
            return LinearGradient(gradient: Gradient(colors: [.goldAccent, .black]), startPoint: .top, endPoint: .bottom)
        case "crimson":
            return LinearGradient(gradient: Gradient(colors: [Color(red: 0.5, green: 0.1, blue: 0.2), .black]), startPoint: .top, endPoint: .bottom)
        default:
            return LinearGradient(gradient: Gradient(colors: [.gray, .black]), startPoint: .top, endPoint: .bottom)
        }
    }
}
