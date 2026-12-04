
import SwiftUI
import SwiftData

struct ContentView: View {
    
    var body: some View {
        TabView {
            
            NavigationStack {
                InputView()
            }
            .tabItem {
                Image(systemName: "bubble.left.and.bubble.right")
                Text("입력")
            }
            
            NavigationStack {
                CalendarView()
            }
            .tabItem {
                Image(systemName: "calendar")
                Text("캘린더")
            }
            
            NavigationStack {
                HistoryView()
            }
            .tabItem {
                Image(systemName: "list.bullet")
                Text("내역")
            }
        }
        .tint(Color.teal)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: Expense.self, inMemory: true)
}

