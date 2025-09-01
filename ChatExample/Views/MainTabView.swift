import SwiftUI
import FirebaseFirestore

struct MainTabView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var messageViewModel = MessageViewModel()
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // 首頁
            HomeView()
                .tabItem {
                    Image(systemName: selectedTab == 0 ? "house.fill" : "house")
                    Text("首頁")
                }
                .tag(0)
            
            // 訊息頁面
            MessageListView()
                .tabItem {
                    Image(systemName: selectedTab == 1 ? "message.fill" : "message")
                    Text("訊息")
                }
                .tag(1)
                .environmentObject(messageViewModel)
            
            // 個人資料
            ProfileView()
                .tabItem {
                    Image(systemName: selectedTab == 2 ? "person.fill" : "person")
                    Text("個人")
                }
                .tag(2)
        }
        .accentColor(.blue)
        .environmentObject(authViewModel)
        .onAppear {
            // 當主頁面出現時，載入聊天室列表
            if let userId = authViewModel.currentUser?.id {
                messageViewModel.fetchChatRooms(for: userId)
            }
        }
    }
}

struct HomeView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var messageViewModel = MessageViewModel()
    @State private var users: [User] = []
    @State private var isLoading = false
    
    var filteredUsers: [User] {
        users.filter { $0.id != authViewModel.currentUser?.id }
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // 歡迎訊息
                VStack(alignment: .leading, spacing: 8) {
                    Text("歡迎回來！")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                    
                    Text("選擇一個用戶開始聊天")
                        .font(.title3)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal)
                .padding(.top)
                
                if isLoading {
                    Spacer()
                    ProgressView("載入用戶中...")
                        .progressViewStyle(CircularProgressViewStyle())
                    Spacer()
                } else if filteredUsers.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "person.3")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("沒有其他用戶")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("等待其他用戶註冊")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    // 用戶列表
                    List(filteredUsers) { user in
                        UserChatRow(user: user)
                            .environmentObject(authViewModel)
                            .environmentObject(messageViewModel)
                            .listRowSeparator(.hidden)
                    }
                    .listStyle(PlainListStyle())
                    .padding(.top, 16)
                }
            }
            .navigationTitle("聊天用戶")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                loadUsers()
            }
        }
    }
    
    private func loadUsers() {
        isLoading = true
        let db = Firestore.firestore()
        
        db.collection("users").limit(to: 50).getDocuments { snapshot, error in
            DispatchQueue.main.async {
                self.isLoading = false
                
                if let error = error {
                    print("載入用戶失敗: \(error)")
                    return
                }
                
                self.users = snapshot?.documents.compactMap { document in
                    try? document.data(as: User.self)
                } ?? []
                
                print("📋 載入了 \(self.users.count) 個用戶")
            }
        }
    }
}

struct ProfileView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    
    var body: some View {
        NavigationView {
            List {
                // 用戶資料區塊
                if let user = authViewModel.currentUser {
                    Section {
                        HStack(spacing: 16) {
                            AsyncImage(url: URL(string: user.profileImageUrl ?? "")) { image in
                                image
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                            } placeholder: {
                                Image(systemName: "person.crop.circle.fill")
                                    .font(.system(size: 50))
                                    .foregroundColor(.gray)
                            }
                            .frame(width: 60, height: 60)
                            .clipShape(Circle())
                            
                            VStack(alignment: .leading, spacing: 4) {
                                Text(user.username)
                                    .font(.headline)
                                    .fontWeight(.semibold)
                                
                                Text(user.email)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }
                            
                            Spacer()
                        }
                        .padding(.vertical, 8)
                    }
                }
                
                // 設定區塊
                Section("設定") {
                    Label("通知設定", systemImage: "bell")
                    Label("隱私權", systemImage: "lock")
                    Label("關於我們", systemImage: "info.circle")
                }
                
                // 登出
                Section {
                    Button(action: {
                        authViewModel.signOut()
                    }) {
                        Label("登出", systemImage: "rectangle.portrait.and.arrow.right")
                            .foregroundColor(.red)
                    }
                }
            }
            .navigationTitle("個人資料")
            .navigationBarTitleDisplayMode(.large)
        }
    }
}

// MARK: - UserChatRow Component
struct UserChatRow: View {
    let user: User
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var messageViewModel: MessageViewModel
    @State private var chatId: String = ""
    @State private var shouldNavigate = false
    @State private var isCreatingChat = false
    
    var body: some View {
        Button(action: {
            createChatRoomAndNavigate()
        }) {
            HStack(spacing: 16) {
                // 用戶頭像
                AsyncImage(url: URL(string: user.profileImageUrl ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.gray)
                }
                .frame(width: 60, height: 60)
                .clipShape(Circle())
                
                // 用戶資訊
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.username)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(user.email)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                    
                    if isCreatingChat {
                        Text("建立聊天室中...")
                            .font(.caption)
                            .foregroundColor(.orange)
                    } else {
                        Text("點擊開始聊天")
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                }
                
                Spacer()
                
                // 聊天圖標或載入指示器
                if isCreatingChat {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(0.8)
                } else {
                    Image(systemName: "message.circle.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
        .background(
            NavigationLink(
                destination: ChatRoomView(
                    chatId: chatId,
                    otherUserId: user.id ?? "",
                    initialMessage: nil
                )
                .environmentObject(authViewModel),
                isActive: $shouldNavigate
            ) {
                EmptyView()
            }
            .hidden()
        )
    }
    
    private func createChatRoomAndNavigate() {
        guard let currentUserId = authViewModel.currentUser?.id,
              let otherUserId = user.id,
              !isCreatingChat else {
            print("❌ 無法建立聊天室 - 檢查條件失敗")
            return
        }
        
        isCreatingChat = true
        print("🚀 建立聊天室 - 當前用戶: \(authViewModel.currentUser?.username ?? ""), 目標用戶: \(user.username)")
        
        messageViewModel.createOrGetChatRoom(
            userId1: currentUserId,
            userId2: otherUserId
        ) { roomId, isNew in
            DispatchQueue.main.async {
                self.chatId = roomId
                self.isCreatingChat = false
                self.shouldNavigate = true
                print("✅ 聊天室建立完成，開始導航: \(roomId)")
            }
        }
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthViewModel())
}