
import SwiftUI

struct DrawView: View {
    @EnvironmentObject var appData: AppData
    @Environment(\.presentationMode) var presentationMode
    @State private var selectedDeck: Deck?
    @State private var showResult = false
    @State private var drawnCard: Card?
    @State private var shuffleRotation: Double = 0
    @State private var showAddCard = false
    let selectedDeckId: UUID?
    
    init(selectedDeckId: UUID? = nil) {
        self.selectedDeckId = selectedDeckId
    }
    
    var quickDeck: Deck? {
        if let id = appData.lastDeckId, let deck = appData.decks.first(where: { $0.id == id }) {
            return deck
        }
        return nil
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.darkBackground.ignoresSafeArea()
                Color.darkRed.opacity(0.2).ignoresSafeArea()
                
                VStack {
                    Text("Draw")
                        .font(.largeTitle)
                        .foregroundColor(.white)
                    
                    Picker("Select Deck", selection: $selectedDeck) {
                        Text("Choose a deck").tag(Deck?.none)
                        ForEach(appData.decks) { deck in
                            Text(deck.name).tag(deck as Deck?)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    if let quick = quickDeck, quick.id != selectedDeck?.id {
                        Button("Quick deck: \(quick.name)") {
                            selectedDeck = quick
                        }
                    }
                    
                    // Animation zone
                    ZStack {
                        ForEach(0..<3) { i in
                            RoundedRectangle(cornerRadius: 20)
                                .fill(Color.gray)
                                .frame(width: 120, height: 180)
                                .offset(x: CGFloat(i * 10), y: CGFloat(i * 5))
                                .rotationEffect(.degrees(shuffleRotation))
                                .shadow(color: .orangeAccent, radius: 10)
                        }
                    }
                    .animation(.easeInOut, value: shuffleRotation)
                    
                    if let deck = selectedDeck {
                        if deck.cards.count < 2 {
                            Text("Add at least 2 cards to draw")
                            Button("Add Card") {
                                showAddCard = true
                            }
                        } else {
                            let used = appData.usedCardsByDeck[deck.id] ?? []
                            let total = deck.cards.count + (deck.includeWildCard ? 1 : 0)
                            let remaining = total - used.count
                            if deck.drawMode == .noRepeat {
                                Text("No-repeat: \(remaining)/\(total) left")
                            }
                            Button("DRAW") {
                                drawCard(from: deck)
                            }
                            .padding()
                            .background(Color.orangeAccent)
                            .foregroundColor(.black)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                            
                            Button("Shuffle") {
                                withAnimation {
                                    shuffleRotation += 360
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Draw")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    if selectedDeckId != nil {
                        Button("Back to deck") {
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                }
            }
            .sheet(isPresented: $showResult) {
                if let card = drawnCard, let deck = selectedDeck {
                    ResultView(drawnCard: card, deckName: deck.name)
                }
            }
            .sheet(isPresented: $showAddCard) {
                if let deck = selectedDeck {
                    AddCardView(onAdd: { newCard in
                        if let index = appData.decks.firstIndex(where: { $0.id == deck.id }) {
                            appData.decks[index].cards.append(newCard)
                            appData.saveData()
                        }
                        showAddCard = false
                    })
                }
            }
            .onAppear {
                if let id = selectedDeckId ?? appData.lastDeckId,
                   let deck = appData.decks.first(where: { $0.id == id }) {
                    selectedDeck = deck
                }
            }
        }
    }
    
    func drawCard(from deck: Deck) {
        var used = appData.usedCardsByDeck[deck.id] ?? []
        var pool = deck.cards
        if deck.includeWildCard {
            pool.append(Card(id: UUID(), text: "Wild Card"))
        }
        var available = pool.filter { !used.contains($0.id) }
        
        if available.isEmpty {
            available = pool
            used = []
        }
        
        let weights = available.compactMap { $0.weight }
        let selected: Card
        if !weights.isEmpty && weights.reduce(0, +) > 0 {
            let totalWeight = weights.reduce(0, +)
            let rand = Int.random(in: 0..<totalWeight)
            var cumulative = 0
            selected = available.enumerated().first {
                cumulative += $0.element.weight ?? 1
                return rand < cumulative
            }!.element
        } else {
            selected = available.randomElement()!
        }
        
        if deck.drawMode == .noRepeat {
            used.append(selected.id)
            appData.usedCardsByDeck[deck.id] = used
        }
        
        drawnCard = selected
        showResult = true
        appData.lastDeckId = deck.id
        if let index = appData.decks.firstIndex(where: { $0.id == deck.id }) {
            appData.decks[index].lastActivity = Date()
        }
        appData.saveData()
        
        if appData.vibrationOn {
            let generator = UINotificationFeedbackGenerator()
            generator.notificationOccurred(.success)
        }
    }
}

