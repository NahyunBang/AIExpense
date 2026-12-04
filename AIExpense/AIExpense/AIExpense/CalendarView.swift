
import SwiftUI
import SwiftData

struct CalendarView: View {
    
    @Query(sort: \Expense.date, order: .reverse)
    private var expenses: [Expense]
    
    @State private var currentMonth = Date()
    @State private var selectedDate = Date()
    
    private let calendar = Calendar.current
    
    private let weekdays = [
        "일", "월", "화", "수", "목", "금", "토"
    ]
    
    private let columns = Array(
        repeating: GridItem(.flexible(), spacing: 4),
        count: 7
    )
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                
                // 월 이동 버튼
                HStack {
                    Button {
                        changeMonth(-1)
                    } label: {
                        Image(systemName: "chevron.left")
                    }
                    
                    Spacer()
                    
                    Text(
                        currentMonth.formatted(
                            .dateTime.year().month(.wide)
                                .locale(Locale(identifier: "ko_KR"))
                        )
                    )
                    .font(.headline)
                    
                    Spacer()
                    
                    Button {
                        changeMonth(1)
                    } label: {
                        Image(systemName: "chevron.right")
                    }
                }
                .foregroundStyle(.teal)
                
                // 월간 총 지출
                VStack(alignment: .leading, spacing: 8) {
                    Text("이번 달 총 지출")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    
                    Text("\(monthlyTotal.formatted())원")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .foregroundStyle(.teal)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                
                .background(AppTheme.cardBackground)
                .cornerRadius(AppTheme.cornerRadius)
                .shadow(
                    color: .black.opacity(0.04),
                    radius: 8,
                    x: 0,
                    y: 3
                )

                
                // 요일 표시
                LazyVGrid(columns: columns) {
                    ForEach(weekdays.indices, id: \.self) { index in
                        Text(weekdays[index])
                            .font(.caption)
                            .foregroundStyle(
                                index == 0 ? Color.red :
                                index == 6 ? Color.blue :
                                Color.secondary
                            )
                    }
                }
                
                // 달력 날짜 표시
                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(days.indices, id: \.self) { index in
                        
                        if let date = days[index] {
                            dayCell(date)
                        } else {
                            Color.clear
                                .frame(height: 55)
                        }
                    }
                }
                
                Divider()
                
                // 선택한 날짜의 소비 내역
                VStack(alignment: .leading, spacing: 12) {
                    
                    Text(
                        selectedDate.formatted(
                            .dateTime.month().day()
                                .locale(Locale(identifier: "ko_KR"))
                        ) + " 소비 내역"
                    )
                    .font(.headline)
                    
                    if selectedExpenses.isEmpty {
                        Text("소비 내역이 없습니다.")
                            .foregroundStyle(.secondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 30)
                        
                    } else {
                        
                        ForEach(selectedExpenses) { expense in
                            HStack {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text(expense.item)
                                        .fontWeight(.medium)
                                    
                                    Text(expense.category)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                
                                Spacer()
                                
                                Text("\(expense.amount.formatted())원")
                                    .fontWeight(.semibold)
                            }
                            .padding(.vertical, 8)
                            
                            Divider()
                        }
                        
                        HStack {
                            Text("일일 총 지출")
                                .fontWeight(.semibold)
                            
                            Spacer()
                            
                            Text("\(dailyTotal(selectedDate).formatted())원")
                                .fontWeight(.bold)
                                .foregroundStyle(.teal)
                        }
                    }
                }
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationTitle("소비 캘린더")
    }
    
    // 날짜별 셀 생성
    private func dayCell(_ date: Date) -> some View {
        
        let isSelected = calendar.isDate(
            date,
            inSameDayAs: selectedDate
        )
        
        let total = dailyTotal(date)
        
        return Button {
            selectedDate = date
        } label: {
            VStack(spacing: 5) {
                
                Text("\(calendar.component(.day, from: date))")
                    .font(.subheadline)
                
                if total > 0 {
                    Text(total.formatted())
                        .font(.system(size: 9))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 55)
            .foregroundStyle(
                isSelected ? Color.white : Color.primary
            )
            .background(
                isSelected ? Color.teal : Color.clear
            )
            .cornerRadius(10)
        }
        .buttonStyle(.plain)
    }
    
    // 현재 월의 날짜 배열 생성
    private var days: [Date?] {
        
        guard let monthInterval = calendar.dateInterval(
            of: .month,
            for: currentMonth
        ),
        let range = calendar.range(
            of: .day,
            in: .month,
            for: currentMonth
        ) else {
            return []
        }
        
        let firstDay = monthInterval.start
        
        let weekday = calendar.component(
            .weekday,
            from: firstDay
        )
        
        var result = Array<Date?>(
            repeating: nil,
            count: weekday - 1
        )
        
        for day in range {
            let date = calendar.date(
                byAdding: .day,
                value: day - 1,
                to: firstDay
            )
            
            result.append(date)
        }
        
        return result
    }
    
    // 월 이동
    private func changeMonth(_ value: Int) {
        
        if let newMonth = calendar.date(
            byAdding: .month,
            value: value,
            to: currentMonth
        ) {
            currentMonth = newMonth
            
            selectedDate = calendar.dateInterval(
                of: .month,
                for: newMonth
            )?.start ?? newMonth
        }
    }
    
    // 선택한 날짜의 소비 내역
    private var selectedExpenses: [Expense] {
        expenses.filter {
            calendar.isDate(
                $0.date,
                inSameDayAs: selectedDate
            )
        }
    }
    
    // 날짜별 총 지출
    private func dailyTotal(_ date: Date) -> Int {
        expenses.filter {
            calendar.isDate(
                $0.date,
                inSameDayAs: date
            )
        }
        .reduce(0) {
            $0 + $1.amount
        }
    }
    
    // 월별 총 지출
    private var monthlyTotal: Int {
        expenses.filter {
            calendar.isDate(
                $0.date,
                equalTo: currentMonth,
                toGranularity: .month
            )
        }
        .reduce(0) {
            $0 + $1.amount
        }
    }
}

#Preview {
    NavigationStack {
        CalendarView()
    }
    .modelContainer(for: Expense.self, inMemory: true)
}

