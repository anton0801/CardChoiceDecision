import SwiftUI

struct HistoryDetailsView: View {
    let entry: DrawHistory
    @EnvironmentObject var appData: AppData
    @State private var localEntry: DrawHistory
    @State private var note = ""
    
    init(entry: DrawHistory) {
        self.entry = entry
        _localEntry = State(initialValue: entry)
        _note = State(initialValue: entry.note ?? "")
    }
    
    var body: some View {
        Form {
            Text("Deck: \(localEntry.deckName)")
            Text("Option: \(localEntry.cardText)")
            Text("Date: \(localEntry.date, style: .date)")
            Toggle("Done", isOn: $localEntry.isDone)
            TextField("Note", text: $note)
        }
        .onDisappear {
            localEntry.note = note.isEmpty ? nil : note
            appData.updateHistory(localEntry)
        }
    }
}
