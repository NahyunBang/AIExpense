
import SwiftUI

struct ExpenseCardView: View {
    
    let expense: Expense
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            
            // 기록 완료 제목
            HStack(spacing: 12) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 28))
                    .foregroundStyle(AppTheme.primary)
                    .frame(width: 44, height: 44)
                    .background(AppTheme.lightPrimary)
                    .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("기록 완료")
                        .font(.headline)
                    
                    Text("AI가 소비 내역을 분석했어요")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
                
                Spacer(minLength: 0)
            }
            
            // 소비 금액 강조
            VStack(alignment: .leading, spacing: 5) {
                Text("소비 금액")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text("\(expense.amount.formatted())원")
                    .font(.system(size: 30, weight: .bold))
                    .foregroundStyle(AppTheme.primary)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)
            }
            
            Divider()
            
            // 상세 소비 정보
            infoRow(
                icon: "tag",
                title: "소비 항목",
                value: expense.item
            )
            
            infoRow(
                icon: "square.grid.2x2",
                title: "카테고리",
                value: expense.category
            )
            
            infoRow(
                icon: "calendar",
                title: "소비 날짜",
                value: expense.date.formatted(
                    .dateTime.year().month().day()
                )
            )
            
            Divider()
            
            Label(
                "자동 저장됨",
                systemImage: "checkmark"
            )
            .font(.caption)
            .foregroundStyle(AppTheme.primary)
        }
        .padding(18)
        .frame(maxWidth: 320, alignment: .leading)
        .background(AppTheme.cardBackground)
        .clipShape(
            RoundedRectangle(
                cornerRadius: AppTheme.cornerRadius
            )
        )
        .overlay {
            RoundedRectangle(
                cornerRadius: AppTheme.cornerRadius
            )
            .stroke(
                AppTheme.primary.opacity(0.15),
                lineWidth: 1
            )
        }
        .shadow(
            color: .black.opacity(0.04),
            radius: 8,
            x: 0,
            y: 3
        )
    }
    
    // 상세 정보 한 줄
    private func infoRow(
        icon: String,
        title: String,
        value: String
    ) -> some View {
        HStack(spacing: 10) {
            
            Image(systemName: icon)
                .foregroundStyle(.secondary)
                .frame(width: 20)
            
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
                .multilineTextAlignment(.trailing)
        }
    }
}

