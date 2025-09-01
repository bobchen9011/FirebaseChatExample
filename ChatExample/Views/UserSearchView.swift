import SwiftUI
import FirebaseFirestore

struct UserSearchView: View {
    @Environment(\.presentationMode) var presentationMode
    @EnvironmentObject var authViewModel: AuthViewModel
    @EnvironmentObject var messageViewModel: MessageViewModel
    
    @State private var searchText = ""
    @State private var users: [User] = []
    @State private var isLoading = false
    @State private var navigateToChatRoom = false
    @State private var selectedChatId = ""
    
    var filteredUsers: [User] {
        if searchText.isEmpty {
            return users.filter { $0.id != authViewModel.currentUser?.id }
        } else {
            return users.filter { user in
                user.id != authViewModel.currentUser?.id &&
                (user.username.localizedCaseInsensitiveContains(searchText) ||
                 user.email.localizedCaseInsensitiveContains(searchText))
            }
        }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // 搜尋欄
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                
                if isLoading {
                    Spacer()
                    ProgressView("搜尋用戶中...")
                    Spacer()
                } else if filteredUsers.isEmpty && !searchText.isEmpty {
                    Spacer()
                    VStack(spacing: 16) {
                        Image(systemName: "person.crop.circle.badge.questionmark")
                            .font(.system(size: 60))
                            .foregroundColor(.gray)
                        
                        Text("找不到用戶")
                            .font(.headline)
                            .foregroundColor(.gray)
                        
                        Text("試試其他的搜尋關鍵字")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                } else {
                    List(filteredUsers) { user in
                        UserRowView(user: user) {
                            startChatWith(user: user)
                        }
                        .listRowSeparator(.hidden)
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle("尋找用戶")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("取消") {
                    presentationMode.wrappedValue.dismiss()
                }
            )
            .onAppear {
                loadUsers()
            }
        }
        .background(
            NavigationLink(
                destination: ChatRoomView(
                    chatId: selectedChatId,
                    otherUserId: "",
                    initialMessage: nil
                )
                .environmentObject(authViewModel),
                isActive: $navigateToChatRoom
            ) {
                EmptyView()
            }
            .hidden()
        )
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
            }
        }
    }
    
    private func startChatWith(user: User) {
        guard let currentUserId = authViewModel.currentUser?.id,
              let otherUserId = user.id else { return }
        
        messageViewModel.createOrGetChatRoom(
            userId1: currentUserId,
            userId2: otherUserId
        ) { chatId, isNew in
            DispatchQueue.main.async {
                self.selectedChatId = chatId
                self.navigateToChatRoom = true
                self.presentationMode.wrappedValue.dismiss()
            }
        }
    }
}

struct UserRowView: View {
    let user: User
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                AsyncImage(url: URL(string: user.profileImageUrl ?? "")) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    Image(systemName: "person.crop.circle.fill")
                        .font(.system(size: 40))
                        .foregroundColor(.gray)
                }
                .frame(width: 50, height: 50)
                .clipShape(Circle())
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(user.username)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(user.email)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct SearchBar: View {
    @Binding var text: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.gray)
            
            TextField("搜尋用戶名稱或電子郵件", text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: {
                    text = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.gray)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(Color.gray.opacity(0.1))
        .cornerRadius(10)
    }
}

#Preview {
    UserSearchView()
        .environmentObject(AuthViewModel())
        .environmentObject(MessageViewModel())
}