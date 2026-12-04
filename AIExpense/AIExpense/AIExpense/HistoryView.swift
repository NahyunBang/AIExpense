
import SwiftUI
import SwiftData

struct HistoryView: View {
    
    @Environment(\.modelContext)
    private var modelContext
    
    @Query(sort: \Expense.date, order: .reverse)
    private var expenses: [Expense]
    
    @State private var selectedExpense: Expense?
    @State private var showDeleteAlert = false
    @State private var showErrorAlert = false
    @State private var editingExpense: Expense?
    @State private var selectedMonth = Date()
    
    
    // 선택한 월의 소비 내역
    private var monthlyExpenses: [Expense] {
        expenses.filter { expense in
            Calendar.current.isDate(
                expense.date,
                equalTo: selectedMonth,
                toGranularity: .month
            )
        }
    }
    
  
    // 선택한 월의 소비 금액
    private var totalAmount: Int {
        monthlyExpenses.reduce(0) { $0 + $1.amount }
    }

    
    // 카테고리별 소비 금액
    private var categoryTotals: [(category: String, amount: Int)] {
        Dictionary(grouping: expenses, by: { $0.category })
            .map {
                (
                    category: $0.key,
                    amount: $0.value.reduce(0) {
                        $0 + $1.amount
                    }
                )
            }
            .sorted { $0.amount > $1.amount }
    }
    
    // 날짜별 소비 내역
    private var groupedExpenses: [Date: [Expense]] {
        Dictionary(grouping: monthlyExpenses) {
            Calendar.current.startOfDay(for: $0.date)
        }
    }

    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                // 월 선택 영역
                HStack {
                    Button {
                        changeMonth(by: -1)
                    } label: {
                        Image(systemName: "chevron.left")
                            .font(.title3)
                            .foregroundStyle(.teal)
                            .padding(10)
                    }
                    
                    Spacer()
                    
                    Text(
                        selectedMonth.formatted(
                            .dateTime.year().month()
                                .locale(Locale(identifier: "ko_KR"))
                        )
                    )
                    .font(.title3)
                    .fontWeight(.semibold)
                    
                    Spacer()
                    
                    Button {
                        changeMonth(by: 1)
                    } label: {
                        Image(systemName: "chevron.right")
                            .font(.title3)
                            .foregroundStyle(.teal)
                            .padding(10)
                    }
                }
                .padding(.horizontal, 5)

                
                // 월별 소비 금액
                VStack(alignment: .leading, spacing: 10) {
                    Text("월별 소비 금액")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("\(totalAmount.formatted())원")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.teal)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(20)
                .background(AppTheme.cardBackground)
                .cornerRadius(AppTheme.cornerRadius)
                .shadow(
                    color: .black.opacity(0.04),
                    radius: 8,
                    x: 0,
                    y: 3
                )

                
                // 카테고리별 도넛형 그래프
                ExpenseChartView(expenses: monthlyExpenses)
                
                // 날짜별 소비 기록
                VStack(alignment: .leading, spacing: 16) {
                    Text("상세 소비 내역")
                        .font(.headline)
                    
                    if monthlyExpenses.isEmpty {
                        VStack(spacing: 12) {
                            Image(systemName: "tray")
                                .font(.system(size: 40))
                            
                            Text("저장된 소비 내역이 없습니다.")
                                .font(.subheadline)
                        }
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity)
                        .padding(30)
                    }
                    
                    ForEach(
                        groupedExpenses.keys.sorted(by: >),
                        id: \.self
                    ) { date in
                        
                        VStack(alignment: .leading, spacing: 12) {
                            
                            Text(
                                date.formatted(
                                    .dateTime.year().month().day()
                                )
                            )
                            .font(.subheadline)
                            .fontWeight(.semibold)
                            .foregroundStyle(.secondary)
                            
                            ForEach(groupedExpenses[date] ?? []) { expense in
                                expenseRow(expense)
                            }
                        }
                    }
                }
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationTitle("소비 내역")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(item: $editingExpense) { expense in
            EditExpenseView(expense: expense)
        }

        
        // 삭제 확인 창
        .alert(
            "소비 내역 삭제",
            isPresented: $showDeleteAlert
        ) {
            Button("취소", role: .cancel) {
                selectedExpense = nil
            }
            
            Button("삭제", role: .destructive) {
                deleteExpense()
            }
        } message: {
            Text(
                "\(selectedExpense?.item ?? "") 기록을 삭제하시겠습니까?"
            )
        }
        
        // 삭제 실패 안내
        .alert(
            "오류",
            isPresented: $showErrorAlert
        ) {
            Button("확인", role: .cancel) {}
        } message: {
            Text("소비 내역 삭제에 실패했습니다.")
        }
    }
    
    // 개별 소비 기록 화면
    private func expenseRow(_ expense: Expense) -> some View {
        HStack(spacing: 12) {
            
            Image(systemName: categoryIcon(expense.category))
                .font(.system(size: 20))
                .foregroundStyle(.teal)
                .frame(width: 44, height: 44)
                .background(Color.teal.opacity(0.1))
                .cornerRadius(12)
            
            VStack(alignment: .leading, spacing: 5) {
                Text(expense.item)
                    .fontWeight(.medium)
                
                Text(expense.category)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            
            Spacer()
            
            Text("\(expense.amount.formatted())원")
                .fontWeight(.semibold)
            
            // 수정 버튼
            Button {
                editingExpense = expense
            } label: {
                Image(systemName: "pencil")
                    .font(.system(size: 18))
                    .foregroundStyle(.teal)
                    .padding(8)
            }
            .accessibilityLabel("소비 내역 수정")

            // 삭제 버튼
            Button {
                selectedExpense = expense
                showDeleteAlert = true
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 18))
                    .foregroundStyle(.red)
                    .padding(8)
            }
            .accessibilityLabel("소비 내역 삭제")
        }
        
        .padding(14)
        .background(AppTheme.cardBackground)
        .cornerRadius(16)
        .shadow(
            color: .black.opacity(0.03),
            radius: 5,
            x: 0,
            y: 2
        )

    }
    
    // 소비 내역 삭제
    private func deleteExpense() {
        guard let expense = selectedExpense else {
            return
        }
        
        modelContext.delete(expense)
        
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            showErrorAlert = true
        }
        
        selectedExpense = nil
    }
    
    
    // 조회할 월 변경
    private func changeMonth(by value: Int) {
        if let newMonth = Calendar.current.date(
            byAdding: .month,
            value: value,
            to: selectedMonth
        ) {
            selectedMonth = newMonth
        }
    }

    
    // 카테고리별 아이콘
    private func categoryIcon(_ category: String) -> String {
        switch category {
        case "식비":
            return "fork.knife"
        case "교통":
            return "car.fill"
        case "쇼핑":
            return "bag.fill"
        case "문화":
            return "film.fill"
        case "생활":
            return "house.fill"
        case "의료":
            return "cross.case.fill"
        case "교육":
            return "book.fill"
        default:
            return "ellipsis.circle.fill"
        }
    }
}

#Preview {
    NavigationStack {
        HistoryView()
    }
    .modelContainer(for: Expense.self, inMemory: true)
}

