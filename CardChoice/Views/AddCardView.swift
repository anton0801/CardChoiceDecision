
import SwiftUI

struct AddCardView: View {
    let onAdd: (Card) -> Void
    @State private var text = ""
    @State private var tag = ""
    @State private var colorBadge = ""
    @State private var enableWeight = false
    @State private var weight = 1
    @Environment(\.presentationMode) var presentationMode
    
    private func resetFields() {
        text = ""
        tag = ""
        colorBadge = ""
        enableWeight = false
        weight = 1
    }
    
    private func saveCard() -> Card {
        return Card(id: UUID(), text: text, tag: tag.isEmpty ? nil : tag, colorBadge: colorBadge.isEmpty ? nil : colorBadge, weight: enableWeight ? weight : nil)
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
            .navigationTitle("Add Card")
            .toolbar {
                ToolbarItemGroup(placement: .navigationBarTrailing) {
                    Button("Add another") {
                        if !text.isEmpty {
                            onAdd(saveCard())
                            resetFields()
                        }
                    }
                    .disabled(text.isEmpty)
                    
                    Button("Save") {
                        if !text.isEmpty {
                            onAdd(saveCard())
                            presentationMode.wrappedValue.dismiss()
                        }
                    }
                    .disabled(text.isEmpty)
                }
            }
        }
    }
}
