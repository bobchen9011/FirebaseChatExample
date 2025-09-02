import SwiftUI
import Combine

// 鍵盤高度監聽
class KeyboardResponder: ObservableObject {
    @Published var keyboardHeight: CGFloat = 0
    @Published var isKeyboardVisible: Bool = false
    private var cancellableSet: Set<AnyCancellable> = []

    init() {
        NotificationCenter.default.publisher(for: UIResponder.keyboardWillChangeFrameNotification)
            .merge(with: NotificationCenter.default.publisher(for: UIResponder.keyboardWillHideNotification))
            .sink { notification in
                if let frame = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? CGRect {
                    let screenHeight = UIScreen.main.bounds.height
                    let safeAreaBottom = UIApplication.shared.connectedScenes
                        .compactMap { $0 as? UIWindowScene }
                        .flatMap { $0.windows }
                        .first { $0.isKeyWindow }?.safeAreaInsets.bottom ?? 0
                    self.keyboardHeight = max(0, screenHeight - frame.origin.y - safeAreaBottom)
                    self.isKeyboardVisible = self.keyboardHeight > 0
                    print("鍵盤高度: \(self.keyboardHeight), 安全區域底部: \(safeAreaBottom)")
                } else {
                    self.keyboardHeight = 0
                    self.isKeyboardVisible = false
                    print("鍵盤隱藏，高度設為 0")
                }
            }
            .store(in: &cancellableSet)
    }
}

struct ChatRoomView: View {
    let chatId: String
    let otherUserId: String
    let initialMessage: String?
    
    @StateObject private var messageVM = MessageViewModel()
    @EnvironmentObject var authViewModel: AuthViewModel
    @State private var inputText: String = ""
    @State private var hasSentInitialMessage = false
    @State private var isInitialLoad = true
    @FocusState private var isTextFieldFocused: Bool
    @StateObject private var keyboard = KeyboardResponder()
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging: Bool = false
    @State private var initialKeyboardHeight: CGFloat = 0
    @State private var dragStartLocation: CGPoint = .zero
    @State private var showTabBar = false
    
    // 圖片訊息相關狀態
    @State private var selectedImage: UIImage?
    @State private var shouldScrollToBottom = false
    @State private var showPhotoButtons = false
    @State private var showCameraInterface = false
    @State private var showPhotoLibrary = false

    var body: some View {
        VStack(spacing: 0) {
            // 訊息列表
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(messageVM.messages.indices, id: \.self) { index in
                            let msg = messageVM.messages[index]
                            let isLastInGroup = isLastMessageInGroup(at: index)
                            
                            if shouldShowDateSeparator(at: index) {
                                HStack {
                                    Spacer()
                                    Text(formatDate(msg.timestamp))
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                        .padding(.horizontal, 12)
                                        .padding(.vertical, 4)
                                        .background(Color.gray.opacity(0.2))
                                        .cornerRadius(12)
                                    Spacer()
                                }
                                .padding(.vertical, 8)
                            }
                            
                            messageBubble(msg, hasTail: isLastInGroup)
                                .id(msg.id)
                        }
                        
                        if !messageVM.messages.isEmpty {
                            Spacer()
                                .frame(height: 8)
                                .id("bottomSpacer")
                        }
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 8)
                    .flipsForRightToLeftLayoutDirection(false)
                }
                .background(Color(red: 34/255, green: 34/255, blue: 34/255))
                .ignoresSafeArea(.keyboard)
                .onTapGesture {
                    isTextFieldFocused = false
                }
                .onAppear {
                    if let initialMessage = initialMessage, !hasSentInitialMessage {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            sendInitialMessage(initialMessage)
                        }
                    }
                }
                .onChange(of: messageVM.messages.count) { _ in
                    guard !messageVM.messages.isEmpty else { return }
                    if isInitialLoad {
                        // 初始載入時立即滾動
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            proxy.scrollTo("bottomSpacer", anchor: .bottom)
                            isInitialLoad = false
                        }
                        if let userId = authViewModel.currentUser?.id {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                                messageVM.markMessagesAsRead(chatId: chatId, currentUserId: userId)
                            }
                        }
                    } else {
                        // 新訊息時延遲滾動，確保內容渲染完成
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                            withAnimation(.easeOut(duration: 0.3)) {
                                proxy.scrollTo("bottomSpacer", anchor: .bottom)
                            }
                        }
                    }
                }
                .onChange(of: keyboard.keyboardHeight) { _ in
                    DispatchQueue.main.async {
                        if !messageVM.messages.isEmpty {
                            proxy.scrollTo("bottomSpacer", anchor: .bottom)
                        }
                    }
                }
                // 監聽圖片訊息狀態變化也需要滾動
                .onChange(of: messageVM.messages.map { "\($0.id ?? "")-\($0.uploadStatus.rawValue)-\($0.imageUrl ?? "")" }) { _ in
                    // 當圖片上傳狀態變化或獲得URL時，重新滾動確保圖片可見
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                        if !messageVM.messages.isEmpty {
                            withAnimation(.easeOut(duration: 0.3)) {
                                proxy.scrollTo("bottomSpacer", anchor: .bottom)
                            }
                        }
                    }
                }
                // 監聽圖片加載完成觸發的滾動
                .onChange(of: shouldScrollToBottom) { _ in
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        if !messageVM.messages.isEmpty {
                            withAnimation(.easeOut(duration: 0.25)) {
                                proxy.scrollTo("bottomSpacer", anchor: .bottom)
                            }
                        }
                    }
                }
            }
            
            // 輸入框區域
            inputArea
                .padding(.bottom, keyboard.keyboardHeight)
                .background(Color(red: 34/255, green: 34/255, blue: 34/255))
                .offset(y: -dragOffset)
                .animation(.easeOut(duration: 0.25), value: keyboard.keyboardHeight)
                .animation(.easeOut(duration: 0.25), value: dragOffset)
        }
        .navigationTitle("聊天室")
        .navigationBarTitleDisplayMode(.inline)
        .background(Color(red: 34/255, green: 34/255, blue: 34/255))
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .toolbar(showTabBar ? .visible : .hidden, for: .tabBar)
        .onAppear {
            DispatchQueue.main.async {
                showTabBar = false
            }
            messageVM.fetchMessages(for: chatId)
            NotificationCenter.default.addObserver(
                forName: UIApplication.willEnterForegroundNotification,
                object: nil,
                queue: .main
            ) { _ in
                if let userId = authViewModel.currentUser?.id {
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        messageVM.markMessagesAsRead(chatId: chatId, currentUserId: userId)
                    }
                }
            }
        }
        .onDisappear {
            DispatchQueue.main.async {
                showTabBar = true
            }
            if let userId = authViewModel.currentUser?.id {
                messageVM.markMessagesAsRead(chatId: chatId, currentUserId: userId)
            }
        }
    }
    
    // 輸入框區域
    private var inputArea: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.gray.opacity(0.3))
            
            HStack(alignment: .bottom, spacing: 8) {
                // 左側按鈕區域
                HStack(spacing: 8) {
                    // 加號按鈕
                    Button(action: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                            showPhotoButtons.toggle()
                        }
                    }) {
                        ZStack {
                            Circle()
                                .fill(Color(.systemGray5))
                                .frame(width: 36, height: 36)
                            
                            Image(systemName: showPhotoButtons ? "xmark" : "plus")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.gray)
                                .rotationEffect(.degrees(showPhotoButtons ? 45 : 0))
                        }
                    }
                    
                    // 相機和照片按鈕 (橫向展開)
                    if showPhotoButtons {
                        HStack(spacing: 8) {
                            // 相機按鈕
                            Button(action: {
                                showCameraInterface = true
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    showPhotoButtons = false
                                }
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(Color.blue.opacity(0.1))
                                        .frame(width: 36, height: 36)
                                    
                                    Image(systemName: "camera.fill")
                                        .font(.system(size: 18, weight: .medium))
                                        .foregroundColor(.blue)
                                }
                            }
                            
                            // 照片按鈕
                            Button(action: {
                                showPhotoLibrary = true
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    showPhotoButtons = false
                                }
                            }) {
                                ZStack {
                                    Circle()
                                        .fill(Color.green.opacity(0.1))
                                        .frame(width: 36, height: 36)
                                    
                                    Image(systemName: "photo.on.rectangle.angled")
                                        .font(.system(size: 16, weight: .medium))
                                        .foregroundColor(.green)
                                }
                            }
                        }
                        .transition(.asymmetric(
                            insertion: .scale.combined(with: .opacity).combined(with: .move(edge: .leading)),
                            removal: .scale.combined(with: .opacity)
                        ))
                    }
                }
                
                // 輸入框
                TextField("輸入訊息...", text: $inputText, axis: .vertical)
                    .textFieldStyle(PlainTextFieldStyle())
                    .focused($isTextFieldFocused)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color(.systemGray6))
                    )
                    .lineLimit(1...5)
                    .onTapGesture {
                        // 點擊輸入框時隱藏照片按鈕
                        if showPhotoButtons {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                showPhotoButtons = false
                            }
                        }
                    }
                
                // 發送按鈕
                Button(action: send) {
                    ZStack {
                        Circle()
                            .fill(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 
                                  Color(.systemGray4) : Color.blue)
                            .frame(width: 32, height: 32)
                        
                        Image(systemName: "paperplane.fill")
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 8)
        }
        .frame(minHeight: 60)
        .gesture(
            DragGesture()
                .onChanged(handleDragChange)
                .onEnded(handleDragEnd)
        )
        // 自訂相機界面
        .fullScreenCover(isPresented: $showCameraInterface) {
            CustomCameraView(
                isPresented: $showCameraInterface,
                capturedImage: $selectedImage
            )
            .onDisappear {
                if let image = selectedImage {
                    sendImageMessage(image: image, caption: "")
                    selectedImage = nil
                }
            }
        }
        // 照片庫界面
        .sheet(isPresented: $showPhotoLibrary) {
            ChatImagePickerController(image: $selectedImage, sourceType: .photoLibrary)
                .onDisappear {
                    if let image = selectedImage {
                        sendImageMessage(image: image, caption: "")
                        selectedImage = nil
                    }
                }
        }
    }
    
    // 處理拖拽變化
    private func handleDragChange(_ value: DragGesture.Value) {
        // 只有在鍵盤顯示且向上滑動時才處理
        if keyboard.isKeyboardVisible && value.translation.height > 0 {
            if !isDragging {
                isDragging = true
                initialKeyboardHeight = keyboard.keyboardHeight
                dragStartLocation = value.startLocation
                print("開始拖拽，鍵盤高度: \(initialKeyboardHeight)")
            }
            
            // 限制拖拽範圍，不能超過鍵盤高度
            dragOffset = min(value.translation.height, initialKeyboardHeight)
            print("拖拽偏移: \(dragOffset)")
        }
    }
    
    // 處理拖拽結束
    private func handleDragEnd(_ value: DragGesture.Value) {
        if isDragging {
            let dragPercentage = dragOffset / initialKeyboardHeight
            let dragDistance = value.translation.height
            
            print("拖拽結束，距離: \(dragDistance), 百分比: \(dragPercentage)")
            
            // 如果拖拽超過20%或拖拽距離超過50點，則收起鍵盤
            if dragPercentage > 0.2 || dragDistance > 50 {
                print("收起鍵盤")
                withAnimation(.easeOut(duration: 0.3)) {
                    isTextFieldFocused = false
                    dragOffset = 0
                }
            } else {
                print("恢復鍵盤")
                // 否則恢復鍵盤
                withAnimation(.easeOut(duration: 0.3)) {
                    dragOffset = 0
                }
            }
            
            isDragging = false
        }
    }
    
    // 檢查是否為訊息組的最後一條
    private func isLastMessageInGroup(at index: Int) -> Bool {
        if index == messageVM.messages.count - 1 { return true }
        let currentMessage = messageVM.messages[index]
        let nextMessage = messageVM.messages[index + 1]
        
        if currentMessage.senderId != nextMessage.senderId {
            return true
        }
        
        let timeInterval = nextMessage.timestamp.timeIntervalSince(currentMessage.timestamp)
        return timeInterval > 60
    }
    
    // 格式化日期顯示
    private func formatDate(_ date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDate(date, inSameDayAs: now) {
            return "今天"
        } else if calendar.isDate(date, inSameDayAs: calendar.date(byAdding: .day, value: -1, to: now) ?? now) {
            return "昨天"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "yyyy年MM月dd日"
            return formatter.string(from: date)
        }
    }
    
    // 檢查是否需要顯示日期分隔線
    private func shouldShowDateSeparator(at index: Int) -> Bool {
        if index == 0 { return true }
        let currentMessage = messageVM.messages[index]
        let previousMessage = messageVM.messages[index - 1]
        
        let calendar = Calendar.current
        return !calendar.isDate(currentMessage.timestamp, inSameDayAs: previousMessage.timestamp)
    }
    
    // 訊息氣泡
    private func messageBubble(_ msg: Message, hasTail: Bool) -> some View {
        // 檢查是否為圖片訊息
        if msg.isImageMessage {
            return AnyView(
                HStack(alignment: .bottom) {
                    if msg.senderId == authViewModel.currentUser?.id {
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            ChatImageBubble(
                                message: msg,
                                isIncoming: false,
                                maxWidth: UIScreen.main.bounds.width * 0.75
                            ) {
                                // 圖片加載完成後觸發滾動
                                shouldScrollToBottom.toggle()
                            }
                            
                            // 時間戳和狀態顯示
                            if hasTail {
                                VStack(alignment: .trailing, spacing: 2) {
                                    Text(msg.timestamp, style: .time)
                                        .font(.caption)
                                        .foregroundColor(.gray)
                                    
                                    // 顯示已讀取狀態
                                    if msg.isRead {
                                        Text("已讀取")
                                            .font(.caption2)
                                            .foregroundColor(.green)
                                    }
                                }
                            }
                        }
                        .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: .trailing)
                    } else {
                        VStack(alignment: .leading, spacing: 4) {
                            ChatImageBubble(
                                message: msg,
                                isIncoming: true,
                                maxWidth: UIScreen.main.bounds.width * 0.75
                            ) {
                                // 圖片加載完成後觸發滾動
                                shouldScrollToBottom.toggle()
                            }
                            
                            if hasTail {
                                Text(msg.timestamp, style: .time)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                            }
                        }
                        .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: .leading)
                        Spacer()
                    }
                }
                .padding(.horizontal, 8)
            )
        }
        
        // 文字訊息
        return AnyView(
            HStack(alignment: .bottom) {
                if msg.senderId == authViewModel.currentUser?.id {
                    Spacer()
                    VStack(alignment: .trailing, spacing: 4) {
                        Text(msg.content)
                            .font(.body)
                            .foregroundColor(.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(
                                LinearGradient(
                                    gradient: Gradient(colors: [Color.blue, Color.blue.opacity(0.8)]),
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .contextMenu {
                                Button("複製") {
                                    UIPasteboard.general.string = msg.content
                                }
                            }
                        
                        if hasTail {
                            VStack(alignment: .trailing, spacing: 2) {
                                Text(msg.timestamp, style: .time)
                                    .font(.caption)
                                    .foregroundColor(.gray)
                                
                                if msg.isRead {
                                    Text("已讀取")
                                        .font(.caption2)
                                        .foregroundColor(.green)
                                }
                            }
                        }
                    }
                    .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: .trailing)
                } else {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(msg.content)
                            .font(.body)
                            .foregroundColor(.primary)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.gray.opacity(0.2))
                            .clipShape(RoundedRectangle(cornerRadius: 20))
                            .contextMenu {
                                Button("複製") {
                                    UIPasteboard.general.string = msg.content
                                }
                            }
                        
                        if hasTail {
                            Text(msg.timestamp, style: .time)
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                    .frame(maxWidth: UIScreen.main.bounds.width * 0.75, alignment: .leading)
                    Spacer()
                }
            }
            .padding(.horizontal, 8)
        )
    }
    
    private func send() {
        guard let userId = authViewModel.currentUser?.id else { return }
        let text = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        
        messageVM.sendMessage(chatId: chatId, text: text, senderId: userId)
        inputText = ""
        isTextFieldFocused = true
    }
    
    private func sendInitialMessage(_ message: String) {
        guard let userId = authViewModel.currentUser?.id else { return }
        let text = message.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { return }
        messageVM.sendMessage(chatId: chatId, text: text, senderId: userId)
        hasSentInitialMessage = true
        isTextFieldFocused = true
    }
    
    // 發送圖片訊息
    private func sendImageMessage(image: UIImage, caption: String) {
        guard let userId = authViewModel.currentUser?.id else { return }
        
        messageVM.sendImageMessage(
            chatId: chatId,
            image: image,
            caption: caption,
            senderId: userId
        )
        
        // 重置狀態
        selectedImage = nil
        // 重置狀態
        
        // 發送圖片表示用戶正在積極使用聊天室，標記所有訊息為已讀
        messageVM.markMessagesAsRead(chatId: chatId, currentUserId: userId)
    }
}

#Preview {
    NavigationView {
        ChatRoomView(chatId: "preview", otherUserId: "other", initialMessage: nil)
            .environmentObject(AuthViewModel())
    }
}
