
import SwiftUI

struct TemplatesView: View {
    @EnvironmentObject var appData: AppData
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        NavigationView {
            List {
                ForEach(templates) { template in
                    Button("Use \(template.name)") {
                        var newDeck = template
                        newDeck.id = UUID()
                        appData.addDeck(newDeck)
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
            .navigationTitle("Templates")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Close") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}
