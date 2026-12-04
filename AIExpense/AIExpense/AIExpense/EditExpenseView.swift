
import SwiftUI
import SwiftData

struct EditExpenseView: View {
    
    @Environment(\.dismiss)
    private var dismiss
    
    @Environment(\.modelContext)
    private var modelContext
    
    let expense: Expense
    
    @State private var item: String
    @State private var amount: String
    @State private var category: String
    @State private var date: Date
    
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    private let categories = [
        "식비", "교통", "쇼핑", "문화",
        "생활", "의료", "교육", "기타"
    ]
    
    // 기존 소비 정보를 수정 화면에 불러오기
    init(expense: Expense) {
        self.expense = expense
        
        _item = State(initialValue: expense.item)
        _amount = State(initialValue: String(expense.amount))
        _category = State(initialValue: expense.category)
        _date = State(initialValue: expense.date)
    }
    
    var body: some View {
        NavigationStack {
            Form {
                
                Section("소비 항목") {
                    TextField("항목 입력", text: $item)
                }
                
                Section("금액") {
                    HStack {
                        TextField("금액 입력", text: $amount)
                            .keyboardType(.numberPad)
                        
                        Text("원")
                            .foregroundStyle(.secondary)
                    }
                }
                
                Section("카테고리") {
                    Picker("카테고리", selection: $category) {
                        ForEach(categories, id: \.self) { category in
                            Text(category)
                                .tag(category)
                        }
                    }
                }
                
                Section("소비 날짜") {
                    DatePicker(
                        "날짜",
                        selection: $date,
                        displayedComponents: .date
                    )
                }
                
                Section("최초 입력 문장") {
                    Text(expense.originalText)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("소비 내역 수정")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                
                ToolbarItem(placement: .cancellationAction) {
                    Button("취소") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .confirmationAction) {
                    Button("저장") {
                        saveChanges()
                    }
                    .fontWeight(.semibold)
                }
            }
            .alert("안내", isPresented: $showAlert) {
                Button("확인", role: .cancel) {}
            } message: {
                Text(alertMessage)
            }
        }
        .tint(.teal)
    }
    
    // 수정된 소비 정보 저장
    private func saveChanges() {
        
        let trimmedItem = item.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        // 항목 검사
        guard !trimmedItem.isEmpty else {
            alertMessage = "소비 항목을 입력해 주세요."
            showAlert = true
            return
        }
        
        // 금액 검사
        guard let newAmount = Int(amount),
              newAmount > 0 else {
            alertMessage = "올바른 금액을 입력해 주세요."
            showAlert = true
            return
        }
        
        // 기존 데이터 수정
        expense.item = trimmedItem
        expense.amount = newAmount
        expense.category = category
        expense.date = date
        
        // SwiftData에 저장
        do {
            try modelContext.save()
            dismiss()
        } catch {
            modelContext.rollback()
            alertMessage = "소비 내역 수정에 실패했습니다."
            showAlert = true
        }
    }
}

