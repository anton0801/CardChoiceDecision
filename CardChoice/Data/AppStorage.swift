import Foundation

class AppData: ObservableObject {
    @Published var decks: [Deck] = []
    @Published var history: [DrawHistory] = []
    @Published var selectedTheme: Theme = .dark
    @Published var soundOn: Bool = true
    @Published var vibrationOn: Bool = true
    @Published var noRepeatDefault: Bool = false
    @Published var favorites: [String] = [] // card texts
    @Published var usedCardsByDeck: [UUID: [UUID]] = [:]
    @Published var lastDeckId: UUID?
    
    enum Theme: String, Codable {
        case dark = "Dark"
        case fire = "Fire"
        case crimson = "Crimson"
    }
    
    init() {
        loadData()
    }
    
    func saveData() {
        if let encodedDecks = try? JSONEncoder().encode(decks) {
            UserDefaults.standard.set(encodedDecks, forKey: "decks")
        }
        if let encodedHistory = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(encodedHistory, forKey: "history")
        }
        UserDefaults.standard.set(selectedTheme.rawValue, forKey: "theme")
        UserDefaults.standard.set(soundOn, forKey: "soundOn")
        UserDefaults.standard.set(vibrationOn, forKey: "vibrationOn")
        UserDefaults.standard.set(noRepeatDefault, forKey: "noRepeatDefault")
        if let encodedFavorites = try? JSONEncoder().encode(favorites) {
            UserDefaults.standard.set(encodedFavorites, forKey: "favorites")
        }
        if let encodedUsed = try? JSONEncoder().encode(usedCardsByDeck) {
            UserDefaults.standard.set(encodedUsed, forKey: "usedCardsByDeck")
        }
        if let lastId = lastDeckId {
            UserDefaults.standard.set(lastId.uuidString, forKey: "lastDeckId")
        }
    }
    
    func loadData() {
        if let data = UserDefaults.standard.data(forKey: "decks"),
           let decoded = try? JSONDecoder().decode([Deck].self, from: data) {
            decks = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "history"),
           let decoded = try? JSONDecoder().decode([DrawHistory].self, from: data) {
            history = decoded
        }
        if let themeRaw = UserDefaults.standard.string(forKey: "theme"),
           let theme = Theme(rawValue: themeRaw) {
            selectedTheme = theme
        }
        soundOn = UserDefaults.standard.bool(forKey: "soundOn")
        vibrationOn = UserDefaults.standard.bool(forKey: "vibrationOn")
        noRepeatDefault = UserDefaults.standard.bool(forKey: "noRepeatDefault")
        if let data = UserDefaults.standard.data(forKey: "favorites"),
           let decoded = try? JSONDecoder().decode([String].self, from: data) {
            favorites = decoded
        }
        if let data = UserDefaults.standard.data(forKey: "usedCardsByDeck"),
           let decoded = try? JSONDecoder().decode([UUID: [UUID]].self, from: data) {
            usedCardsByDeck = decoded
        }
        if let lastStr = UserDefaults.standard.string(forKey: "lastDeckId"),
           let uuid = UUID(uuidString: lastStr) {
            lastDeckId = uuid
        }
    }
    
    func addDeck(_ deck: Deck) {
        var newDeck = deck
        newDeck.lastActivity = Date()
        decks.append(newDeck)
        saveData()
    }
    
    func updateDeck(_ updatedDeck: Deck) {
        if let index = decks.firstIndex(where: { $0.id == updatedDeck.id }) {
            var newDeck = updatedDeck
            newDeck.lastActivity = Date()
            decks[index] = newDeck
            saveData()
        }
    }
    
    func deleteDeck(_ deck: Deck) {
        decks.removeAll { $0.id == deck.id }
        usedCardsByDeck.removeValue(forKey: deck.id)
        if lastDeckId == deck.id {
            lastDeckId = nil
        }
        saveData()
    }
    
    func addHistory(_ entry: DrawHistory) {
        history.append(entry)
        saveData()
    }
    
    func updateHistory(_ updated: DrawHistory) {
        if let index = history.firstIndex(where: { $0.id == updated.id }) {
            history[index] = updated
            saveData()
        }
    }
    
    func deleteHistory(_ entry: DrawHistory) {
        history.removeAll { $0.id == entry.id }
        saveData()
    }
    
    func resetData() {
        decks = []
        history = []
        favorites = []
        usedCardsByDeck = [:]
        lastDeckId = nil
        saveData()
    }
    
    func exportCSV() -> String {
        var csv = "Date,Deck,Card,Done,Note\n"
        for entry in history {
            let dateStr = entry.date.ISO8601Format()
            let doneStr = entry.isDone ? "Yes" : "No"
            let noteStr = entry.note?.replacingOccurrences(of: ",", with: ";") ?? ""
            csv += "\(dateStr),\(entry.deckName),\(entry.cardText),\(doneStr),\(noteStr)\n"
        }
        return csv
    }
}

let templates: [Deck] = [
    Deck(id: UUID(), name: "What to do today", iconStyle: "star", colorTheme: "redFire", cards: [
        Card(id: UUID(), text: "Go for a walk"),
        Card(id: UUID(), text: "Read a book"),
        Card(id: UUID(), text: "Call a friend"),
        Card(id: UUID(), text: "Exercise"),
        Card(id: UUID(), text: "Cook something new"),
        Card(id: UUID(), text: "Watch a movie"),
        Card(id: UUID(), text: "Learn a skill"),
        Card(id: UUID(), text: "Meditate"),
        Card(id: UUID(), text: "Clean the house"),
        Card(id: UUID(), text: "Go shopping")
    ], lastActivity: nil),
    Deck(id: UUID(), name: "What to eat", iconStyle: "fire", colorTheme: "darkGold", cards: [
        Card(id: UUID(), text: "Pizza"),
        Card(id: UUID(), text: "Salad"),
        Card(id: UUID(), text: "Sushi"),
        Card(id: UUID(), text: "Burger"),
        Card(id: UUID(), text: "Pasta"),
        Card(id: UUID(), text: "Soup"),
        Card(id: UUID(), text: "Steak"),
        Card(id: UUID(), text: "Tacos"),
        Card(id: UUID(), text: "Sandwich"),
        Card(id: UUID(), text: "Curry"),
        Card(id: UUID(), text: "Stir fry"),
        Card(id: UUID(), text: "Fruit")
    ], lastActivity: nil),
    Deck(id: UUID(), name: "Weekend plans", iconStyle: "card", colorTheme: "crimson", cards: [
        Card(id: UUID(), text: "Hiking"),
        Card(id: UUID(), text: "Beach day"),
        Card(id: UUID(), text: "Movie night"),
        Card(id: UUID(), text: "Visit museum"),
        Card(id: UUID(), text: "Barbecue"),
        Card(id: UUID(), text: "Shopping spree"),
        Card(id: UUID(), text: "Game night"),
        Card(id: UUID(), text: "Spa day"),
        Card(id: UUID(), text: "Road trip"),
        Card(id: UUID(), text: "Stay in and relax")
    ], lastActivity: nil),
    Deck(id: UUID(), name: "Workout", iconStyle: "lightning", colorTheme: "redFire", cards: [
        Card(id: UUID(), text: "Run 5km"),
        Card(id: UUID(), text: "Yoga session"),
        Card(id: UUID(), text: "Weight lifting"),
        Card(id: UUID(), text: "Swimming"),
        Card(id: UUID(), text: "Cycling"),
        Card(id: UUID(), text: "Pilates"),
        Card(id: UUID(), text: "HIIT"),
        Card(id: UUID(), text: "Stretching")
    ], lastActivity: nil),
    Deck(id: UUID(), name: "Yes/No", iconStyle: "star", colorTheme: "darkGold", cards: [
        Card(id: UUID(), text: "Yes"),
        Card(id: UUID(), text: "No"),
        Card(id: UUID(), text: "Maybe"),
        Card(id: UUID(), text: "Absolutely"),
        Card(id: UUID(), text: "No way"),
        Card(id: UUID(), text: "Try again")
    ], lastActivity: nil)
]
