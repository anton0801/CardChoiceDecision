import SwiftUI

struct DecksView: View {
    @EnvironmentObject var appData: AppData
    @State private var showCreateDeck = false
    @State private var showTemplates = false
    @State private var searchText = ""
    @State private var sortBy: SortOption = .name
    @State private var showEditDeck: Deck?
    @State private var showDuplicateDeck: Deck?
    
    enum SortOption {
        case name
        case lastActivity
    }
    
    var filteredDecks: [Deck] {
        var decks = appData.decks
        if !searchText.isEmpty {
            decks = decks.filter { $0.name.lowercased().contains(searchText.lowercased()) }
        }
        switch sortBy {
        case .name:
            return decks.sorted { $0.name < $1.name }
        case .lastActivity:
            return decks.sorted { ($0.lastActivity ?? Date.distantPast) > ($1.lastActivity ?? Date.distantPast) }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.darkBackground.ignoresSafeArea()
                List {
                    ForEach(filteredDecks) { deck in
                        DeckCardView(deck: deck)
                            .contextMenu {
                                Button("Rename") {
                                    showEditDeck = deck
                                }
                                Button("Duplicate") {
                                    var newDeck = deck
                                    newDeck.id = UUID()
                                    newDeck.name += " Copy"
                                    newDeck.lastActivity = Date()
                                    appData.addDeck(newDeck)
                                }
                                Button("Delete", role: .destructive) {
                                    appData.deleteDeck(deck)
                                }
                            }
                    }
                    .onDelete { indexSet in
                        let toDelete = indexSet.map { filteredDecks[$0] }
                        for deck in toDelete {
                            appData.deleteDeck(deck)
                        }
                    }
                }
                .listStyle(.plain)
                .background(Color.clear)
                
                VStack {
                    Spacer()
                    FloatingAddButton(action: { showCreateDeck = true })
                }
            }
            .navigationTitle("Decks")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    HStack {
                        TextField("Search", text: $searchText)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        Button(action: {
                            sortBy = sortBy == .name ? .lastActivity : .name
                        }) {
                            Image(systemName: "arrow.up.arrow.down")
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Templates") {
                        showTemplates = true
                    }
                }
            }
            .sheet(isPresented: $showCreateDeck) {
                CreateDeckView(onCreate: { newDeck in
                    appData.addDeck(newDeck)
                    showCreateDeck = false
                })
            }
            .sheet(isPresented: $showTemplates) {
                TemplatesView()
            }
            .sheet(item: $showEditDeck) { deck in
                EditDeckView(deck: deck) { updated in
                    appData.updateDeck(updated)
                    showEditDeck = nil
                }
            }
        }
    }
}

struct DeckCardView: View {
    let deck: Deck
    @State private var showDetails = false
    
    var status: String {
        deck.cards.isEmpty ? "Need cards" : "Ready"
    }
    
    var iconSystemName: String {
        switch deck.iconStyle {
        case "card": return "suit.club.fill"
        case "fire": return "flame.fill"
        case "star": return "star.fill"
        case "lightning": return "bolt.fill"
        default: return "questionmark"
        }
    }
    
    var body: some View {
        Button(action: { showDetails = true }) {
            HStack {
                Image(systemName: iconSystemName)
                    .foregroundColor(.white)
                VStack(alignment: .leading) {
                    Text(deck.name)
                        .font(.headline)
                        .foregroundColor(.white)
                    Text("\(deck.cards.count) cards")
                        .foregroundColor(.gray)
                    Text(status)
                        .foregroundColor(deck.cards.isEmpty ? .red : .green)
                }
                Spacer()
                if !deck.cards.isEmpty {
                    HStack(spacing: 2) {
                        ForEach(deck.cards.prefix(3)) { card in
                            Text(card.text.prefix(1))
                                .font(.caption)
                                .padding(4)
                                .background(Color.gray)
                                .clipShape(Circle())
                        }
                    }
                }
            }
            .padding()
            .background(Color.deckBackground(for: deck.colorTheme))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .shadow(color: .orangeAccent.opacity(0.5), radius: 5)
        }
        .sheet(isPresented: $showDetails) {
            DeckDetailsView(deck: deck)
        }
    }
}

struct FloatingAddButton: View {
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Image(systemName: "plus")
                .font(.title)
                .padding(20)
                .background(Color.orangeAccent)
                .foregroundColor(.black)
                .clipShape(Circle())
                .shadow(radius: 10)
        }
        .padding()
    }
}

struct EditDeckView: View {
    let deck: Deck
    let onUpdate: (Deck) -> Void
    @State private var name: String
    @State private var iconStyle: String
    @State private var colorTheme: String
    @Environment(\.presentationMode) var presentationMode
    
    init(deck: Deck, onUpdate: @escaping (Deck) -> Void) {
        self.deck = deck
        self.onUpdate = onUpdate
        _name = State(initialValue: deck.name)
        _iconStyle = State(initialValue: deck.iconStyle)
        _colorTheme = State(initialValue: deck.colorTheme)
    }
    
    var body: some View {
        NavigationView {
            Form {
                TextField("Deck name", text: $name)
                Picker("Icon style", selection: $iconStyle) {
                    Text("Card").tag("card")
                    Text("Fire").tag("fire")
                    Text("Star").tag("star")
                    Text("Lightning").tag("lightning")
                }
                Picker("Color theme", selection: $colorTheme) {
                    Text("Red Fire").tag("redFire")
                    Text("Dark Gold").tag("darkGold")
                    Text("Crimson").tag("crimson")
                }
            }
            .navigationTitle("Edit Deck")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Update") {
                        var updatedDeck = deck
                        updatedDeck.name = name
                        updatedDeck.iconStyle = iconStyle
                        updatedDeck.colorTheme = colorTheme
                        onUpdate(updatedDeck)
                        presentationMode.wrappedValue.dismiss()
                    }
                    .disabled(name.isEmpty)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .background(Color.darkBackground)
        }
    }
}
