# ChatExample - 完整功能聊天應用 📱

基於 SwiftUI 和 Firebase 的現代化即時聊天應用，採用完整的 MVVM 架構設計，支援文字訊息、圖片分享、Google 登入等豐富功能。

## ✨ 核心功能

### 🔐 身份認證
- **Google 登入** - 安全便捷的 Google 帳號登入
- **自動登入** - 記住登入狀態，無需重複登入
- **帳號管理** - 支援登出和刪除帳號功能

### 💬 聊天功能
- **即時訊息** - 基於 Firebase Firestore 的實時訊息同步
- **文字聊天** - 支援長文字訊息和表情符號
- **圖片分享** - 拍照或從相簿選擇圖片分享
- **圖片說明** - 圖片可附加文字說明
- **已讀回條** - 訊息已讀狀態顯示
- **未讀計數** - 聊天列表顯示未讀訊息數量
- **訊息分組** - 相近時間的訊息自動分組顯示
- **日期分隔** - 自動顯示日期分隔線

### 👥 用戶功能
- **用戶搜尋** - 搜尋其他用戶並開始對話
- **個人資料** - 顯示用戶頭像和基本資訊
- **聊天列表** - 按最新訊息時間排序的聊天列表

### 📸 攝影功能
- **自訂相機** - 內建相機拍照功能
- **照片選擇** - 從相簿選擇多張照片
- **圖片預覽** - 發送前預覽和編輯功能
- **圖片壓縮** - 自動壓縮圖片節省流量
- **雲端儲存** - 使用 Cloudinary 儲存圖片

### 🎨 界面設計
- **現代化 UI** - 基於 SwiftUI 的現代化設計
- **護眼配色** - 綠色主題護眼配色方案
- **響應式設計** - 適配不同螢幕尺寸
- **流暢動畫** - 豐富的過場動畫效果

## 🏗️ 技術架構

### 前端架構
- **SwiftUI** - 現代化的 UI 框架
- **MVVM 模式** - 清晰的架構分離
- **Combine** - 響應式程式設計
- **Swift Package Manager** - 依賴管理

### 後端服務
- **Firebase Firestore** - NoSQL 雲端資料庫
- **Firebase Authentication** - 身份認證服務
- **Google Sign-In** - Google 登入整合
- **Cloudinary** - 圖片儲存和處理服務

### 核心特性
- **實時同步** - Firestore Snapshot Listeners
- **離線支援** - Firestore 離線快取
- **安全規則** - 完整的資料安全控制
- **記憶體管理** - 自動管理監聽器生命週期

## 📁 專案結構

```
ChatExample/
├── Core/                          # 核心功能模組
│   ├── App/                       # App 入口點
│   │   └── ChatExampleApp.swift   # 主要 App 檔案
│   ├── Config/                    # 配置檔案
│   │   └── CloudinaryConfig.swift # Cloudinary 設定
│   ├── Models/                    # 核心共用模型
│   │   └── UserModel.swift        # 使用者資料模型
│   └── Services/                  # 核心服務
│       ├── CloudinaryService.swift     # 圖片上傳服務
│       └── FirestoreListenerManager.swift # Firestore 監聽器管理
│
├── Features/                      # 功能模組（完整 MVVM 架構）
│   ├── Authentication/            # 身份驗證功能
│   │   ├── Models/
│   │   │   └── OnboardingPage.swift     # 登入頁面模型
│   │   ├── ViewModels/
│   │   │   └── AuthViewModel.swift      # 身份驗證邏輯
│   │   └── Views/
│   │       ├── GoogleSignInButton.swift # Google 登入按鈕
│   │       ├── LoginView.swift          # 登入主頁面
│   │       └── OnboardingPageView.swift # 登入頁面組件
│   │
│   ├── Camera/                    # 攝影拍照功能
│   │   ├── Components/            # 攝影相關組件
│   │   ├── Managers/              # 相機管理器
│   │   ├── Models/                # 攝影相關資料模型
│   │   ├── ViewModels/            # 攝影邏輯處理
│   │   └── Views/                 # 攝影相關界面
│   │
│   ├── Chat/                      # 聊天功能
│   │   ├── Components/            # 聊天相關組件
│   │   ├── Models/                # 聊天相關資料模型
│   │   ├── ViewModels/            # 聊天邏輯處理
│   │   └── Views/                 # 聊天相關界面
│   │
│   └── UserSearch/                # 使用者搜尋功能
│       ├── Components/            # 搜尋相關組件
│       ├── ViewModels/            # 搜尋邏輯處理
│       └── Views/                 # 搜尋相關界面
│
└── Shared/                        # 共用組件
    ├── Components/                # 共用 UI 組件
    ├── Theme/                     # 主題配色系統
    ├── Extensions/                # 擴展功能
    └── Utils/                     # 工具函數
```

## 🚀 快速開始

### 1. 環境需求

- **Xcode 15.0+**
- **iOS 15.0+**
- **Swift 5.9+**
- **Firebase 專案**
- **Cloudinary 帳號** (可選，用於圖片功能)

### 2. Firebase 專案設置

#### 2.1 創建 Firebase 專案
1. 前往 [Firebase Console](https://console.firebase.google.com)
2. 點擊「建立專案」
3. 輸入專案名稱，例如：`ChatExample`
4. 選擇是否啟用 Google Analytics（建議啟用）
5. 完成專案建立

#### 2.2 新增 iOS 應用程式
1. 在 Firebase 專案中點擊「新增應用程式」
2. 選擇 iOS 圖示
3. 輸入 Bundle ID：`com.yourcompany.ChatExample`
4. 輸入應用程式暱稱：`ChatExample`
5. 下載 `GoogleService-Info.plist` 檔案

#### 2.3 啟用 Authentication
1. 在 Firebase Console 中選擇「Authentication」
2. 點擊「開始使用」
3. 選擇「Sign-in method」標籤
4. 啟用「Google」登入方式
5. 輸入專案的支援電子郵件地址

#### 2.4 設置 Firestore Database
1. 在 Firebase Console 中選擇「Firestore Database」
2. 點擊「建立資料庫」
3. 選擇「以測試模式啟動」（稍後會設置安全規則）
4. 選擇資料庫位置（建議選擇離用戶最近的地區）

### 3. Firestore 安全規則設置

在 Firebase Console 的 Firestore Database > Rules 中設置以下規則：

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // 用戶文檔 - 只能讀寫自己的資料
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      // 允許其他認證用戶讀取基本資料（用於顯示對方資訊）
      allow read: if request.auth != null;
    }

    // 聊天室 - 檢查參與者權限
    match /chats/{chatId} {
      // 讀取權限：用戶必須在 participants 陣列中
      allow read: if request.auth != null &&
        request.auth.uid in resource.data.participants;

      // 寫入權限：創建或更新時檢查參與者
      allow create: if request.auth != null &&
        request.auth.uid in request.resource.data.participants;

      allow update: if request.auth != null &&
        request.auth.uid in resource.data.participants;

      // 訊息子集合
      match /messages/{messageId} {
        allow read, write: if request.auth != null &&
          request.auth.uid in
        get(/databases/$(database)/documents/chats/$(chatId)).data.participants;
      }
    }
  }
}
```

### 4. Xcode 專案設置

#### 4.1 複製專案
```bash
git clone <your-repository-url>
cd ChatExample
```

#### 4.2 添加 GoogleService-Info.plist
1. 將下載的 `GoogleService-Info.plist` 檔案拖拽到 Xcode 專案中
2. 確保檔案被添加到 Target 中
3. 替換專案中的範本檔案

#### 4.3 安裝依賴套件
專案使用 Swift Package Manager 管理依賴，Xcode 會自動下載以下套件：

- **Firebase iOS SDK** (`https://github.com/firebase/firebase-ios-sdk`)
  - FirebaseAuth
  - FirebaseFirestore
- **Google Sign-In** (`https://github.com/google/GoogleSignIn-iOS`)
- **Kingfisher** (`https://github.com/onevcat/Kingfisher.git`) - 圖片載入

#### 4.4 設置 URL Scheme
1. 在 Xcode 中選擇專案
2. 選擇 Target > Info
3. 展開 URL Types
4. 添加新的 URL Type：
   - **URL Schemes**: 從 `GoogleService-Info.plist` 複製 `REVERSED_CLIENT_ID` 值
   - **Identifier**: `com.googleusercontent.apps.your-client-id`

#### 4.5 設置權限（Info.plist）
在 `Info.plist` 中添加以下權限：

```xml
<key>NSCameraUsageDescription</key>
<string>此應用程式需要使用相機來拍攝和分享照片</string>
<key>NSPhotoLibraryUsageDescription</key>
<string>此應用程式需要存取照片庫來選擇和分享照片</string>
```

### 5. Cloudinary 設置（可選）

如果要使用圖片分享功能，需要設置 Cloudinary：

#### 5.1 創建 Cloudinary 帳號
1. 前往 [Cloudinary](https://cloudinary.com)
2. 註冊免費帳號
3. 獲取 Cloud Name、API Key、API Secret

#### 5.2 配置 CloudinaryConfig.swift
```swift
struct CloudinaryConfig {
    static let cloudName = "your-cloud-name"
    static let apiKey = "your-api-key"
    static let apiSecret = "your-api-secret"
    static let uploadPreset = "your-upload-preset" // 在 Cloudinary 控制台中創建
}
```

### 6. 執行應用

1. 在 Xcode 中選擇目標設備或模擬器
2. 按 `⌘ + R` 執行專案
3. 首次執行會自動下載並安裝依賴套件

## 📖 使用指南

### 首次使用流程

#### 1. 啟動應用
- 開啟應用後會看到歡迎畫面
- 滑動查看功能介紹頁面
- 點擊「開始使用」進入登入頁面

#### 2. Google 登入
- 點擊「使用 Google 登入」按鈕
- 選擇 Google 帳號並完成認證
- 系統會自動創建用戶資料並進入主頁面

#### 3. 主頁面導覽
- **聊天** - 查看所有聊天對話
- **搜尋** - 搜尋其他用戶開始新對話
- **設定** - 個人資料和應用設定

### 聊天功能使用

#### 開始新對話
1. 點擊「搜尋」標籤
2. 在搜尋欄輸入用戶名稱或電子郵件
3. 點擊搜尋結果中的用戶
4. 系統會自動創建聊天室並進入對話

#### 發送文字訊息
1. 在聊天室底部輸入框輸入文字
2. 點擊發送按鈕或按 Return 鍵
3. 訊息會即時同步到對方設備

#### 發送圖片訊息
1. 點擊聊天室底部的相機圖示
2. 選擇「拍照」或「從相簿選擇」
3. 拍攝或選擇照片後可添加文字說明
4. 點擊發送，圖片會自動上傳並分享

#### 訊息狀態
- **發送中** - 訊息正在發送
- **已送達** - 訊息已送達伺服器
- **已讀** - 對方已讀取訊息（顯示在最新訊息組）

### 進階功能

#### 長按訊息選單
- **複製** - 複製訊息內容到剪貼簿
- **轉發** - 轉發訊息到其他聊天（未來功能）
- **刪除** - 刪除訊息（未來功能）

#### 聊天室管理
- **未讀計數** - 聊天列表顯示未讀訊息數量
- **自動已讀** - 進入聊天室時自動標記訊息為已讀
- **排序** - 聊天列表按最新訊息時間排序

## 🔧 自訂設定

### 主題配色

應用使用統一的主題系統，可在 `AppTheme.swift` 中修改：

```swift
struct AppTheme {
    // 主要顏色
    static let primaryGreen = Color(red: 0x32/255, green: 0xCD/255, blue: 0x32/255)
    static let backgroundGreen = Color(red: 0xCC/255, green: 0xE8/255, blue: 0xCF/255)
    
    // 文字顏色
    static let primaryText = Color(red: 0x1A/255, green: 0x1A/255, blue: 0x1A/255)
    static let secondaryText = Color(red: 0x2F/255, green: 0x4F/255, blue: 0x4F/255)
}
```

### 功能開關

可以在各個 ViewModel 中調整功能：

```swift
// MessageViewModel.swift
private let enableImageMessages = true
private let enableReadReceipts = true
private let maxImageSize = 1024 * 1024 // 1MB

// AuthViewModel.swift  
private let enableAccountDeletion = true
private let enableAutoLogin = true
```

### 界面客製化

各個 View 檔案都支援客製化：

- **字體大小** - 在各 View 中調整 `.font()` 修飾符
- **間距** - 調整 `.padding()` 和 `.spacing()` 值
- **動畫** - 修改 `.animation()` 參數
- **圓角** - 調整 `.cornerRadius()` 值

## 🔍 疑難排解

### 常見編譯錯誤

#### 1. Firebase 套件錯誤
```
錯誤：No such module 'Firebase'
```
**解決方案：**
- 確認 Swift Package Manager 中已添加 Firebase SDK
- 清理專案：Product > Clean Build Folder
- 重新建置專案

#### 2. GoogleService-Info.plist 錯誤
```
錯誤：Could not locate configuration file
```
**解決方案：**
- 確認 `GoogleService-Info.plist` 已添加到專案
- 檢查檔案是否在 Target Membership 中
- 確認檔案名稱正確無誤

#### 3. URL Scheme 錯誤
```
錯誤：Google Sign-In failed
```
**解決方案：**
- 檢查 URL Scheme 設置是否正確
- 確認使用的是 `REVERSED_CLIENT_ID` 值
- 重新安裝應用程式

### 執行時問題

#### 1. 登入失敗
**可能原因：**
- Firebase Authentication 未正確設置
- Google Sign-In 未啟用
- 網路連線問題

**解決步驟：**
1. 檢查 Firebase Console 中 Authentication 設置
2. 確認 Google 登入方式已啟用
3. 檢查設備網路連線
4. 查看 Xcode Console 錯誤訊息

#### 2. 訊息無法發送
**可能原因：**
- Firestore 安全規則設置錯誤
- 用戶認證狀態異常
- 聊天室權限問題

**解決步驟：**
1. 檢查 Firestore 安全規則
2. 確認用戶已正確登入
3. 檢查聊天室 participants 設置
4. 查看 Console 日誌輸出

#### 3. 圖片上傳失敗
**可能原因：**
- Cloudinary 配置錯誤
- 網路連線不穩定
- 圖片檔案過大

**解決步驟：**
1. 檢查 CloudinaryConfig.swift 設置
2. 確認 Cloudinary 帳號狀態
3. 檢查圖片檔案大小
4. 測試網路連線穩定性

### 效能最佳化

#### 1. 記憶體管理
- 應用會自動管理 Firestore 監聽器
- 離開聊天室時會清理相關資源
- 圖片會自動壓縮以節省記憶體

#### 2. 網路最佳化
- 使用 Firestore 離線快取
- 圖片採用漸進式載入
- 實施智慧重試機制

#### 3. 電池最佳化
- 合理使用監聽器
- 背景時暫停非必要更新
- 優化圖片處理流程

## 🚀 進階功能擴展

### 可添加的功能

#### 1. 推播通知
```swift
// 添加 Firebase Cloud Messaging
import FirebaseMessaging

// 在 AppDelegate 中設置
func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    UNUserNotificationCenter.current().delegate = self
    Messaging.messaging().delegate = self
    return true
}
```

#### 2. 語音訊息
```swift
// 添加語音錄製功能
import AVFoundation

class VoiceRecorder: ObservableObject {
    private var audioRecorder: AVAudioRecorder?
    @Published var isRecording = false
    
    func startRecording() {
        // 實作語音錄製
    }
}
```

#### 3. 群組聊天
```swift
// 擴展 ChatRoom 模型
struct ChatRoom: Identifiable, Codable {
    var isGroupChat: Bool = false
    var groupName: String?
    var groupImageUrl: String?
    var adminIds: [String] = []
}
```

#### 4. 訊息搜尋
```swift
// 在 MessageViewModel 中添加搜尋功能
func searchMessages(query: String) -> [Message] {
    return messages.filter { message in
        message.content.localizedCaseInsensitiveContains(query)
    }
}
```

### 模組化複用

此專案採用完全模組化設計，可輕鬆複用到其他專案：

#### 複用整個聊天功能
```
複製以下資料夾：
- Core/Models/
- Core/Services/
- Features/Chat/
- Features/Authentication/
- Shared/Theme/
```

#### 僅複用攝影功能
```
複製以下資料夾：
- Features/Camera/
- Core/Services/CloudinaryService.swift
```

#### 僅複用用戶搜尋
```
複製以下資料夾：
- Features/UserSearch/
- Core/Models/UserModel.swift
```

## 📊 專案統計

- **總程式碼行數**: ~3000+ 行
- **Swift 檔案數量**: 35+ 個
- **功能模組數量**: 4 個主要模組
- **支援的 iOS 版本**: iOS 15.0+
- **最低 Xcode 版本**: Xcode 15.0+

## 🤝 貢獻指南

### 提交 Issue
1. 使用清晰的標題描述問題
2. 提供詳細的重現步驟
3. 包含錯誤訊息和截圖
4. 說明預期行為和實際行為

### 提交 Pull Request
1. Fork 專案到您的 GitHub 帳號
2. 創建功能分支：`git checkout -b feature/amazing-feature`
3. 提交變更：`git commit -m 'Add amazing feature'`
4. 推送分支：`git push origin feature/amazing-feature`
5. 開啟 Pull Request

### 程式碼規範
- 使用 Swift 官方程式碼風格
- 添加適當的註解和文件
- 確保所有功能都有適當的錯誤處理
- 遵循 MVVM 架構模式

## 📝 授權條款

此專案採用 MIT 授權條款，詳見 [LICENSE](LICENSE) 檔案。

## 🙏 致謝

感謝以下開源專案和服務：

- [Firebase](https://firebase.google.com) - 後端服務
- [SwiftUI](https://developer.apple.com/xcode/swiftui/) - UI 框架  
- [Cloudinary](https://cloudinary.com) - 圖片儲存服務
- [Kingfisher](https://github.com/onevcat/Kingfisher) - 圖片載入庫

## 📞 聯絡資訊

如有任何問題或建議，歡迎聯絡：

- **GitHub Issues**: [提交問題](https://github.com/your-username/ChatExample/issues)
- **Email**: your-email@example.com
- **Discord**: 您的 Discord 伺服器連結

---

**ChatExample** - 展示現代 iOS 開發最佳實踐的完整聊天應用範例 🚀

*最後更新：2025年9月*