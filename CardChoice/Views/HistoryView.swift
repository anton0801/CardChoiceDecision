import SwiftUI

struct HistoryView: View {
    @EnvironmentObject var appData: AppData
    @State private var filterDeck = ""
    @State private var filterDate: DateFilter = .all
    @State private var filterStatus: StatusFilter = .all
    
    enum DateFilter: String, CaseIterable {
        case all = "All"
        case today = "Today"
        case week = "Week"
        case month = "Month"
    }
    
    enum StatusFilter: String, CaseIterable {
        case all = "All"
        case done = "Done"
        case notDone = "Not Done"
    }
    
    var filteredHistory: [DrawHistory] {
        var filtered = appData.history.sorted { $0.date > $1.date }
        if !filterDeck.isEmpty {
            filtered = filtered.filter { $0.deckName.lowercased().contains(filterDeck.lowercased()) }
        }
        switch filterStatus {
        case .done:
            filtered = filtered.filter { $0.isDone }
        case .notDone:
            filtered = filtered.filter { !$0.isDone }
        case .all: break
        }
        let calendar = Calendar.current
        let now = Date()
        switch filterDate {
        case .today:
            filtered = filtered.filter { calendar.isDateInToday($0.date) }
        case .week:
            if let start = calendar.date(byAdding: .day, value: -7, to: now) {
                filtered = filtered.filter { $0.date > start }
            }
        case .month:
            if let start = calendar.date(byAdding: .month, value: -1, to: now) {
                filtered = filtered.filter { $0.date > start }
            }
        case .all: break
        }
        return filtered
    }
    
    var body: some View {
        NavigationView {
            VStack {
                HStack {
                    TextField("Filter by deck", text: $filterDeck)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                }
                .padding()
                
                Picker("Date", selection: $filterDate) {
                    ForEach(DateFilter.allCases, id: \.self) { option in
                        Text(option.rawValue)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                
                Picker("Status", selection: $filterStatus) {
                    ForEach(StatusFilter.allCases, id: \.self) { option in
                        Text(option.rawValue)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                .padding(.horizontal)
                
                List {
                    ForEach(filteredHistory) { entry in
                        HistoryRowView(entry: entry)
                    }
                    .onDelete { indexSet in
                        let toDelete = indexSet.map { filteredHistory[$0] }
                        for entry in toDelete {
                            appData.deleteHistory(entry)
                        }
                    }
                }
            }
            .navigationTitle("History")
        }
    }
}

struct HistoryRowView: View {
    let entry: DrawHistory
    @State private var showDetails = false
    
    var body: some View {
        Button(action: { showDetails = true }) {
            VStack(alignment: .leading) {
                Text(entry.cardText)
                Text(entry.deckName)
                    .font(.subheadline)
                Text(entry.date, style: .date)
                    .font(.caption)
            }
            .foregroundColor(.white)
        }
        .sheet(isPresented: $showDetails) {
            HistoryDetailsView(entry: entry)
        }
    }
}
