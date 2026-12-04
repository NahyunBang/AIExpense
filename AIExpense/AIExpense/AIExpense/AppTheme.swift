
import SwiftUI

enum AppTheme {
    
    // 대표 색상
    static let primary = Color.teal
    
    // 화면 배경색
    static let background = Color(
        uiColor: .systemGroupedBackground
    )
    
    // 카드 배경색
    static let cardBackground = Color(
        uiColor: .secondarySystemGroupedBackground
    )
    
    // 연한 대표 색상
    static let lightPrimary = Color.teal.opacity(0.1)
    
    // 모서리 둥글기
    static let cornerRadius: CGFloat = 20
    
    // 기본 여백
    static let spacing: CGFloat = 16
}

