
import SwiftUI
import SwiftData

struct InputView: View {
    
    @Environment(\.modelContext) private var modelContext
    
    @Query(sort: \Expense.date, order: .forward)
    private var expenses: [Expense]
    
    @State private var inputText = ""
    @State private var isLoading = false
    @State private var pendingMessage = ""
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    var body: some View {
        VStack(spacing: 0) {
            
            // 채팅 영역
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 16) {
                        
                        // 초기 안내 화면
                        if expenses.isEmpty && !isLoading {
                            VStack(spacing: 12) {
                                Image(systemName: "bubble.left.and.bubble.right.fill")
                                    .font(.system(size: 45))
                                    .foregroundStyle(.teal)
                                
                                Text("오늘은 어디에 돈을 쓰셨나요?")
                                    .font(.headline)
                                
                                Text("친구에게 메시지를 보내듯\n편하게 입력해 보세요.")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                    .multilineTextAlignment(.center)
                                
                                Text("예: 택시 사천오백원")
                                    .font(.footnote)
                                    .padding(10)
                                    .background(Color.teal.opacity(0.1))
                                    .cornerRadius(10)
                            }
                            .padding(.top, 60)
                        }
                        
                        // 저장된 소비 기록
                        ForEach(expenses) { expense in
                            
                            messageBubble(expense.originalText)
                            
                            HStack {
                                ExpenseCardView(expense: expense)
                                
                                Spacer(minLength: 30)
                            }
                        }
                        
                        // AI 분석 중 표시
                        if isLoading {
                            messageBubble(pendingMessage)
                            
                            HStack(spacing: 12) {
                                ProgressView()
                                    .tint(.teal)
                                
                                Text("AI가 소비 내역을 분석하고 있어요...")
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                                
                                Spacer()
                            }
                            .padding()
                            .background(Color.gray.opacity(0.08))
                            .cornerRadius(12)
                        }
                        
                        // 자동 스크롤 위치
                        Color.clear
                            .frame(height: 1)
                            .id("BOTTOM")
                    }
                    .padding()
                }
                .onChange(of: expenses.count) { _, _ in
                    withAnimation {
                        proxy.scrollTo("BOTTOM", anchor: .bottom)
                    }
                }
                .onChange(of: isLoading) { _, _ in
                    withAnimation {
                        proxy.scrollTo("BOTTOM", anchor: .bottom)
                    }
                }
                .onAppear {
                    proxy.scrollTo("BOTTOM", anchor: .bottom)
                }
            }
            
            Divider()
            
            // 하단 입력창
            HStack(spacing: 12) {
                TextField("어디에 돈을 쓰셨나요?", text: $inputText)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(AppTheme.cardBackground)
                    .clipShape(Capsule())
                    .overlay {
                        Capsule()
                            .stroke(
                                AppTheme.primary.opacity(0.2),
                                lineWidth: 1
                            )
                    }
                    .disabled(isLoading)
                    .onSubmit {
                        sendMessage()
                    }

                
                Button {
                    sendMessage()
                } label: {
                    if isLoading {
                        ProgressView()
                            .frame(width: 36, height: 36)
                    } else {
                        Image(systemName: "arrow.up.circle.fill")
                            .font(.system(size: 36))
                            .foregroundStyle(
                                canSend ? Color.teal : Color.gray
                            )
                    }
                }
                .disabled(!canSend)
            }
            .padding()
        }
        .background(AppTheme.background)
        .navigationTitle("AI 가계부")
        .navigationBarTitleDisplayMode(.inline)
        .alert("안내", isPresented: $showAlert) {
            Button("확인", role: .cancel) {}
        } message: {
            Text(alertMessage)
        }
    }
    
    // 전송 가능 여부
    private var canSend: Bool {
        !isLoading &&
        !inputText.trimmingCharacters(
            in: .whitespacesAndNewlines
        ).isEmpty
    }
    
    // 사용자 메시지 말풍선
    private func messageBubble(_ message: String) -> some View {
        HStack {
            Spacer(minLength: 40)
            
            Text(message)
                .font(.body)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .foregroundStyle(.white)
                .background(
                    LinearGradient(
                        colors: [
                            AppTheme.primary,
                            AppTheme.primary.opacity(0.85)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(
                    RoundedRectangle(cornerRadius: 20)
                )
        }
    }

    
    // 메시지 전송
    @MainActor
    private func sendMessage() {
        
        guard canSend else {
            return
        }
        
        let message = inputText.trimmingCharacters(
            in: .whitespacesAndNewlines
        )
        
        
        pendingMessage = message
        isLoading = true
        
        Task { @MainActor in
            
            defer {
                isLoading = false
                pendingMessage = ""
            }
            
            do {
                // Gemini API로 문장 분석
                let result = try await GeminiService.analyze(message)
                
                // 분석 결과로 소비 데이터 생성
                guard let expenseDate = GeminiService.makeDateFormatter()
                    .date(from: result.date) else {
                    throw GeminiError.invalidDate
                }

                let expense = Expense(
                    originalText: message,
                    item: result.item,
                    amount: result.amount,
                    category: result.category,
                    date: expenseDate
                )
                
                // SwiftData 저장
                modelContext.insert(expense)
                
                do {
                    try modelContext.save()
                } catch {
                    modelContext.rollback()
                    alertMessage = "소비 내역 저장에 실패했습니다."
                    showAlert = true
                    return
                }
                
                // 저장 성공 후 입력창 초기화
                inputText = ""
                
            } catch {
                
                // 오류 발생 시 입력 문장 유지
                alertMessage = error.localizedDescription
                showAlert = true
            }
        }
    }
}

#Preview {
    NavigationStack {
        InputView()
    }
    .modelContainer(for: Expense.self, inMemory: true)
}

