
import SwiftUI
import SwiftData

@main
struct AIExpenseApp: App {
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
        .modelContainer(for: Expense.self)
    }
}

