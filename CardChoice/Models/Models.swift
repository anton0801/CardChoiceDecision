import SwiftUI

struct Deck: Identifiable, Codable, Hashable, Equatable {
    var id: UUID
    var name: String
    var iconStyle: String // e.g., "card", "fire", "star", "lightning"
    var colorTheme: String // e.g., "redFire", "darkGold", "crimson"
    var cards: [Card]
    var drawMode: DrawMode = .random
    var includeWildCard: Bool = false
    var lastActivity: Date?
    
    enum DrawMode: String, Codable {
        case random = "Random"
        case noRepeat = "No repeat"
    }
    
    static func == (lhs: Deck, rhs: Deck) -> Bool {
        lhs.id == rhs.id
    }
}

struct Card: Identifiable, Codable, Hashable {
    let id: UUID
    var text: String
    var tag: String?
    var colorBadge: String?
    var weight: Int? // 1-5, optional
}

struct DrawHistory: Identifiable, Codable, Hashable {
    let id: UUID
    let date: Date
    let deckName: String
    let cardText: String
    var isDone: Bool = false
    var note: String?
}
