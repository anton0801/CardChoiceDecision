import SwiftUI

struct CreateDeckView: View {
    let onCreate: (Deck) -> Void
    @State private var name = ""
    @State private var iconStyle = "card"
    @State private var colorTheme = "redFire"
    @Environment(\.presentationMode) var presentationMode
    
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
            .navigationTitle("Create Deck")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Create") {
                        let newDeck = Deck(id: UUID(), name: name, iconStyle: iconStyle, colorTheme: colorTheme, cards: [], lastActivity: Date())
                        onCreate(newDeck)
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

