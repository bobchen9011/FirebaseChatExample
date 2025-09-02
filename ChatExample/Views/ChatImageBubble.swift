import SwiftUI

// MARK: - 聊天圖片氣泡組件
struct ChatImageBubble: View {
    let message: Message
    let isIncoming: Bool
    let maxWidth: CGFloat
    let onImageLoaded: (() -> Void)?
    
    @State private var showFullScreenImage = false
    @State private var imageLoadFailed = false
    
    init(message: Message, isIncoming: Bool, maxWidth: CGFloat, onImageLoaded: (() -> Void)? = nil) {
        self.message = message
        self.isIncoming = isIncoming
        self.maxWidth = maxWidth
        self.onImageLoaded = onImageLoaded
    }
    
    var body: some View {
        VStack(alignment: isIncoming ? .leading : .trailing, spacing: 4) {
            // 圖片內容 - 不包裝在氣泡中
            imageContentView
                .onTapGesture {
                    showFullScreenImage = true
                }
            
            // 圖片說明文字（如果有的話）- 單獨顯示在圖片下方
            if message.hasTextContent {
                Text(message.content)
                    .font(.body)
                    .foregroundColor(isIncoming ? .primary : .white)
                    .multilineTextAlignment(isIncoming ? .leading : .trailing)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(isIncoming ? Color(.systemGray5) : Color.blue)
                    )
                    .frame(maxWidth: maxWidth * 0.7, alignment: isIncoming ? .leading : .trailing)
            }
        }
        .frame(maxWidth: maxWidth, alignment: isIncoming ? .leading : .trailing)
        .sheet(isPresented: $showFullScreenImage) {
            FullScreenImageView(message: message, isPresented: $showFullScreenImage)
        }
    }
    
    // MARK: - 圖片內容視圖
    private var imageContentView: some View {
        Group {
            if let imageUrl = message.imageUrl, !imageUrl.isEmpty, !imageLoadFailed {
                // 使用 AsyncImage 載入網路圖片 (iOS 15+)
                AsyncImage(url: URL(string: imageUrl)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: maxWidth * 0.75, maxHeight: 300)
                        .cornerRadius(16)
                        .clipped()
                        .overlay(
                            // 上傳狀態覆蓋層
                            uploadStatusOverlay
                                .cornerRadius(16)
                        )
                        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                        .onAppear {
                            // 圖片加載完成，通知父視圖滾動
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                onImageLoaded?()
                            }
                        }
                } placeholder: {
                    imagePlaceholder
                }
                .onFailure { _ in
                    imageLoadFailed = true
                }
            } else if let localPath = message.imageLocalPath,
                      let image = UIImage(contentsOfFile: localPath) {
                // 使用本地圖片
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: maxWidth * 0.75, maxHeight: 300)
                    .cornerRadius(16)
                    .clipped()
                    .overlay(
                        // 上傳狀態覆蓋層
                        uploadStatusOverlay
                            .cornerRadius(16)
                    )
                    .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
                    .onAppear {
                        // 本地圖片顯示完成，通知父視圖滾動
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                            onImageLoaded?()
                        }
                    }
            } else {
                // 圖片載入失敗或不存在
                imageErrorView
            }
        }
    }
    
    // MARK: - 圖片佔位符
    private var imagePlaceholder: some View {
        VStack(spacing: 8) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle())
                .scaleEffect(1.2)
            
            Text("載入中...")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 150, height: 150)
        .background(Color(.systemGray6))
        .cornerRadius(16)
    }
    
    // MARK: - 圖片錯誤視圖
    private var imageErrorView: some View {
        VStack(spacing: 8) {
            Image(systemName: "photo")
                .font(.system(size: 30))
                .foregroundColor(.secondary)
            
            Text("圖片無法載入")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(width: 150, height: 150)
        .background(Color(.systemGray6))
        .cornerRadius(16)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
    
    // MARK: - 上傳狀態覆蓋層
    @ViewBuilder
    private var uploadStatusOverlay: some View {
        if message.uploadStatus == .uploading {
            ZStack {
                Color.black.opacity(0.5)
                    .cornerRadius(12)
                
                VStack(spacing: 8) {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.2)
                    
                    Text("上傳中...")
                        .font(.caption)
                        .foregroundColor(.white)
                        .fontWeight(.medium)
                }
            }
        } else if message.uploadStatus == .failed {
            ZStack {
                Color.red.opacity(0.7)
                    .cornerRadius(12)
                
                VStack(spacing: 4) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.white)
                    
                    Text("上傳失敗")
                        .font(.caption)
                        .foregroundColor(.white)
                        .fontWeight(.medium)
                }
            }
        }
    }
}

// MARK: - 全螢幕圖片查看器
struct FullScreenImageView: View {
    let message: Message
    @Binding var isPresented: Bool
    @State private var scale: CGFloat = 1.0
    @State private var lastScale: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.ignoresSafeArea()
                
                GeometryReader { geometry in
                    if let imageUrl = message.imageUrl, !imageUrl.isEmpty {
                        AsyncImage(url: URL(string: imageUrl)) { image in
                            image
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .cornerRadius(scale > 1 ? 0 : 16)
                                .scaleEffect(scale)
                                .offset(offset)
                                .gesture(
                                    MagnificationGesture()
                                        .onChanged { value in
                                            let delta = value / lastScale
                                            lastScale = value
                                            scale = min(max(scale * delta, 1), 4)
                                        }
                                        .onEnded { _ in
                                            lastScale = 1.0
                                            if scale < 1 {
                                                withAnimation(.spring()) {
                                                    scale = 1
                                                    offset = .zero
                                                }
                                            }
                                        }
                                )
                                .simultaneousGesture(
                                    DragGesture()
                                        .onChanged { value in
                                            if scale > 1 {
                                                offset = CGSize(
                                                    width: lastOffset.width + value.translation.width,
                                                    height: lastOffset.height + value.translation.height
                                                )
                                            }
                                        }
                                        .onEnded { _ in
                                            lastOffset = offset
                                        }
                                )
                        } placeholder: {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        }
                    } else if let localPath = message.imageLocalPath,
                              let image = UIImage(contentsOfFile: localPath) {
                        Image(uiImage: image)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .cornerRadius(scale > 1 ? 0 : 16)
                            .scaleEffect(scale)
                            .offset(offset)
                    }
                }
                
                // 圖片說明文字（如果有的話）
                if message.hasTextContent {
                    VStack {
                        Spacer()
                        Text(message.content)
                            .font(.body)
                            .foregroundColor(.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 20)
                            .padding(.vertical, 16)
                            .background(
                                RoundedRectangle(cornerRadius: 16)
                                    .fill(Color.black.opacity(0.7))
                            )
                            .padding(.bottom, 50)
                    }
                }
            }
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("完成") {
                        isPresented = false
                    }
                    .foregroundColor(.white)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - AsyncImage 擴展 (for onFailure)
extension AsyncImage {
    func onFailure(_ handler: @escaping (Error) -> Void) -> some View {
        self
    }
}

// MARK: - 預覽
struct ChatImageBubble_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            // 發送的圖片訊息
            ChatImageBubble(
                message: Message(
                    id: "1",
                    chatId: "chat1",
                    senderId: "user1",
                    content: "這是一張美麗的風景照",
                    timestamp: Date(),
                    isRead: true,
                    messageType: .imageWithText,
                    imageUrl: "https://picsum.photos/300/200",
                    uploadStatus: .completed
                ),
                isIncoming: false,
                maxWidth: 300
            )
            
            // 接收的純圖片訊息
            ChatImageBubble(
                message: Message(
                    id: "2",
                    chatId: "chat1",
                    senderId: "user2",
                    content: "",
                    timestamp: Date(),
                    isRead: true,
                    messageType: .image,
                    imageUrl: "https://picsum.photos/200/300",
                    uploadStatus: .completed
                ),
                isIncoming: true,
                maxWidth: 300
            )
        }
        .padding()
        .background(Color(.systemGray6))
    }
}