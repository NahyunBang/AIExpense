
import SwiftUI
import Charts

struct ExpenseChartView: View {
    
    let expenses: [Expense]
    
    // 전체 소비 금액
    private var totalAmount: Int {
        expenses.reduce(0) { $0 + $1.amount }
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
    
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            
            Text("카테고리별 소비 비율")
                .font(.headline)
            
            if expenses.isEmpty {
                
                // 소비 내역이 없을 때
                VStack(spacing: 12) {
                    Image(systemName: "chart.pie")
                        .font(.system(size: 45))
                        .foregroundStyle(.secondary)
                    
                    Text("아직 소비 내역이 없습니다.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .frame(maxWidth: .infinity)
                .frame(height: 220)
                
            } else {
                
                // 도넛형 그래프
                Chart(categoryTotals, id: \.category) { data in
                    SectorMark(
                        angle: .value("금액", data.amount),
                        innerRadius: .ratio(0.65),
                        angularInset: 2
                    )
                    .cornerRadius(5)
                    .foregroundStyle(
                        categoryColor(data.category)
                    )
                }
                .chartLegend(.hidden)
                .frame(height: 240)
                .chartBackground { proxy in
                    GeometryReader { geometry in
                        if let anchor = proxy.plotFrame {
                            let frame = geometry[anchor]
                            
                            VStack(spacing: 5) {
                                Text("전체 소비")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                
                                Text("\(totalAmount.formatted())원")
                                    .font(.title3)
                                    .fontWeight(.bold)
                                    .minimumScaleFactor(0.5)
                                    .lineLimit(1)
                            }
                            .frame(width: frame.width * 0.6)
                            .position(
                                x: frame.midX,
                                y: frame.midY
                            )
                        }
                    }
                }
                
                // 카테고리별 금액 및 비율
                ForEach(categoryTotals, id: \.category) { data in
                    HStack(spacing: 10) {
                        
                        Circle()
                            .fill(categoryColor(data.category))
                            .frame(width: 12, height: 12)
                        
                        Text(data.category)
                            .font(.subheadline)
                        
                        Spacer()
                        
                        Text("\(data.amount.formatted())원")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        Text(
                            String(
                                format: "%.1f%%",
                                percentage(data.amount)
                            )
                        )
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .frame(width: 55, alignment: .trailing)
                    }
                }
            }
        }
    
        .padding(20)
        .background(AppTheme.cardBackground)
        .cornerRadius(AppTheme.cornerRadius)
        .shadow(
            color: .black.opacity(0.04),
            radius: 8,
            x: 0,
            y: 3
        )

    }
    
    // 소비 비율 계산
    private func percentage(_ amount: Int) -> Double {
        guard totalAmount > 0 else {
            return 0
        }
        
        return Double(amount) / Double(totalAmount) * 100
    }
    
    // 카테고리별 색상
    private func categoryColor(_ category: String) -> Color {
        switch category {
        case "식비":
            return .teal
        case "교통":
            return .blue
        case "쇼핑":
            return .orange
        case "문화":
            return .purple
        case "생활":
            return .pink
        case "의료":
            return .red
        case "교육":
            return .indigo
        default:
            return .gray
        }
    }
}

