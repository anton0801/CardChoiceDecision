import SwiftUI

struct ResultView: View {
    let drawnCard: Card
    let deckName: String
    @EnvironmentObject var appData: AppData
    @Environment(\.presentationMode) var presentationMode
    @State private var glowOpacity: Double = 0.5
    @State private var confettiOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            Color.darkBackground.ignoresSafeArea()
            VStack {
                Text("Your choice")
                    .font(.title)
                    .foregroundColor(.white)
                Text(drawnCard.text)
                    .font(.largeTitle)
                    .bold()
                    .padding()
                    .background(Color.gray)
                    .clipShape(RoundedRectangle(cornerRadius: 20))
                    .shadow(color: .orangeAccent.opacity(glowOpacity), radius: 20)
                    .onAppear {
                        withAnimation(.easeInOut(duration: 1).repeatForever(autoreverses: true)) {
                            glowOpacity = 1.0
                        }
                    }
                Text("from: \(deckName)")
                    .foregroundColor(.gray)
                
                Button("Draw again") {
                    presentationMode.wrappedValue.dismiss()
                }
                Button("Mark as done ✅") {
                    let entry = DrawHistory(id: UUID(), date: Date(), deckName: deckName, cardText: drawnCard.text, isDone: true)
                    appData.addHistory(entry)
                    presentationMode.wrappedValue.dismiss()
                }
                Button("Save to favorites ⭐") {
                    if !appData.favorites.contains(drawnCard.text) {
                        appData.favorites.append(drawnCard.text)
                        appData.saveData()
                    }
                    presentationMode.wrappedValue.dismiss()
                }
                Button("Back to deck") {
                    presentationMode.wrappedValue.dismiss()
                }
            }
        }
    }
}
