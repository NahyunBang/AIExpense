
import Foundation
import SwiftData

@Model
final class Expense {
    
    var id: UUID
    var originalText: String
    var item: String
    var amount: Int
    var category: String
    var date: Date
    
    init(
        originalText: String,
        item: String,
        amount: Int,
        category: String,
        date: Date = Date()
    ) {
        self.id = UUID()
        self.originalText = originalText
        self.item = item
        self.amount = amount
        self.category = category
        self.date = date
    }
}

