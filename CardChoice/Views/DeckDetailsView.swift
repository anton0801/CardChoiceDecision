import SwiftUI

struct DeckDetailsView: View {
    @EnvironmentObject var appData: AppData
    @Environment(\.presentationMode) var presentationMode
    let deck: Deck
    @State private var localDeck: Deck
    @State private var showAddCard = false
    @State private var showEditDeck = false
    @State private var showDraw = false
    
    init(deck: Deck) {
        self.deck = deck
        _localDeck = State(initialValue: deck)
    }
    
    var body: some View {
        ZStack {
            Color.darkBackground.ignoresSafeArea()
            VStack {
                Text(localDeck.name)
                    .font(.title)
                    .foregroundColor(.white)
                Button("Edit") { showEditDeck = true }
                
                Text("Deck status: \(localDeck.cards.count) cards")
                Picker("Draw mode", selection: $localDeck.drawMode) {
                    Text("Random").tag(Deck.DrawMode.random)
                    Text("No repeat").tag(Deck.DrawMode.noRepeat)
                }
                .pickerStyle(SegmentedPickerStyle())
                Toggle("Include Wild Card", isOn: $localDeck.includeWildCard)
                
                List {
                    ForEach(localDeck.cards) { card in
                        CardRowView(deck: $localDeck, card: card)
                    }
                    .onDelete { indexSet in
                        localDeck.cards.remove(atOffsets: indexSet)
                    }
                }
                
                Button("Draw from this deck") {
                    showDraw = true
                }
            }
            VStack {
                Spacer()
                FloatingAddButton(action: { showAddCard = true })
            }
        }
        .onDisappear {
            appData.updateDeck(localDeck)
        }
        .sheet(isPresented: $showAddCard) {
            AddCardView(onAdd: { newCard in
                localDeck.cards.append(newCard)
                showAddCard = false
            })
        }
        .sheet(isPresented: $showEditDeck) {
            EditDeckView(deck: localDeck) { updated in
                localDeck = updated
                showEditDeck = false
            }
        }
        .fullScreenCover(isPresented: $showDraw) {
            DrawView(selectedDeckId: localDeck.id)
                .environmentObject(appData)
        }
    }
}

struct CardRowView: View {
    @Binding var deck: Deck
    let card: Card
    @State private var showEdit = false
    
    var body: some View {
        Button(action: { showEdit = true }) {
            HStack {
                Text(card.text)
                    .foregroundColor(.white)
                if let tag = card.tag {
                    Text(tag).font(.caption).background(Color.gray).clipShape(RoundedRectangle(cornerRadius: 5))
                }
            }
        }
        .sheet(isPresented: $showEdit) {
            EditCardView(card: card) { updatedCard in
                if let index = deck.cards.firstIndex(where: { $0.id == updatedCard.id }) {
                    deck.cards[index] = updatedCard
                }
            }
        }
    }
}

struct EditCardView: View {
    let card: Card
    let onSave: (Card) -> Void
    @State private var text: String
    @State private var tag: String
    @State private var colorBadge: String
    @State private var enableWeight: Bool
    @State private var weight: Int
    @Environment(\.presentationMode) var presentationMode
    
    init(card: Card, onSave: @escaping (Card) -> Void) {
        self.card = card
        self.onSave = onSave
        _text = State(initialValue: card.text)
        _tag = State(initialValue: card.tag ?? "")
        _colorBadge = State(initialValue: card.colorBadge ?? "")
        _enableWeight = State(initialValue: card.weight != nil)
        _weight = State(initialValue: card.weight ?? 1)
    }
    
    private func updatedCard() -> Card {
        var newCard = card
        newCard.text = text
        newCard.tag = tag.isEmpty ? nil : tag
        newCard.colorBadge = colorBadge.isEmpty ? nil : colorBadge
        newCard.weight = enableWeight ? weight : nil
        return newCard
    }
    
    var body: some View {
        NavigationView {
            Form {
                TextField("Card text", text: $text)
                TextField("Tag/Category (optional)", text: $tag)
                TextField("Color badge (optional)", text: $colorBadge)
                Toggle("Enable weight", isOn: $enableWeight)
                if enableWeight {
                    Stepper("Weight: \(weight)", value: $weight, in: 1...5)
                }
            }
            .navigationTitle("Edit Card")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        if !text.isEmpty {
                            onSave(updatedCard())
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(text.isEmpty)
                }
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}
