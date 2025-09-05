# ChatExample - 完整模組化架構

## 📁 完整專案結構

專案現在採用完全模組化的 MVVM 架構，每個功能都有完整的 Models、Views、ViewModels、Components 分層。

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
│   │   │   ├── CameraControlsView.swift      # 相機控制按鈕
│   │   │   ├── CameraPreviewComponent.swift  # 相機預覽組件
│   │   │   ├── ImagePickerController.swift   # 圖片選擇器
│   │   │   └── PhotoLibraryPicker.swift      # 照片庫選擇器
│   │   ├── Managers/
│   │   │   └── CameraManager.swift           # 相機管理器
│   │   ├── Models/
│   │   │   └── CameraModels.swift            # 攝影相關資料模型
│   │   ├── ViewModels/
│   │   │   └── CameraViewModel.swift         # 攝影邏輯處理
│   │   └── Views/
│   │       ├── CustomCameraView.swift        # 自訂相機界面
│   │       ├── CustomPhotoPickerView.swift   # 自訂照片選擇器
│   │       ├── MultiPhotoPreviewView.swift   # 多張照片預覽
│   │       ├── PhotoPreviewCropView.swift    # 照片裁剪預覽
│   │       └── PhotoPreviewView.swift        # 照片預覽
│   │
│   ├── Chat/                      # 聊天功能
│   │   ├── Components/
│   │   │   └── ChatImageBubble.swift         # 聊天圖片氣泡
│   │   ├── Models/
│   │   │   └── ChatModels.swift              # 聊天相關資料模型
│   │   ├── ViewModels/
│   │   │   └── MessageViewModel.swift        # 聊天邏輯處理
│   │   └── Views/
│   │       ├── ChatRoomView.swift            # 聊天室主頁面
│   │       └── MessageListView.swift         # 訊息列表頁面
│   │
│   └── UserSearch/                # 使用者搜尋功能
│       ├── Components/
│       │   ├── SearchBar.swift               # 搜尋輸入欄
│       │   └── UserRowView.swift             # 使用者列表項目
│       ├── Models/                           # (預留擴展使用)
│       ├── ViewModels/
│       │   └── UserSearchViewModel.swift     # 搜尋邏輯處理
│       └── Views/
│           └── UserSearchView.swift          # 使用者搜尋主頁面
│
└── Shared/                        # 共用組件
    ├── Components/                # 共用 UI 組件
    │   └── MainTabView.swift      # 主要 Tab 導航
    ├── Extensions/                # 擴展功能 (預留)
    └── Utils/                     # 工具函數 (預留)
```

## 🏗️ 架構特色

### 完整的 MVVM 架構
每個功能模組都包含：
- **Models**: 資料模型和業務邏輯模型
- **Views**: UI 界面組件  
- **ViewModels**: 業務邏輯和狀態管理
- **Components**: 可重用的 UI 組件

### 模型分離策略
- **Core/Models**: 跨功能共用的模型（如 User）
- **Feature/Models**: 功能特定的模型，按業務領域分離：
  - `ChatModels.swift`: ChatRoom, Message, MessageType
  - `CameraModels.swift`: ImageSize, ImageUploadStatus
  - `OnboardingPage.swift`: 登入頁面資料結構

### 組件化設計
- **功能組件**: 每個功能都有自己的 Components 資料夾
- **共用組件**: 跨功能使用的組件放在 Shared/Components
- **可重用性**: 組件設計考慮在其他專案中的重用

## 🔄 模組複用指南

### 1. 完整聊天功能
複製以下模組到新專案：
```
Core/Models/UserModel.swift
Core/Services/FirestoreListenerManager.swift
Features/Chat/                     # 完整聊天模組
Features/Camera/                   # 圖片分享功能
Core/Services/CloudinaryService.swift # 圖片上傳
```

### 2. 純文字聊天
複製以下檔案：
```
Core/Models/UserModel.swift
Features/Chat/Models/ChatModels.swift
Features/Chat/ViewModels/MessageViewModel.swift
Features/Chat/Views/ChatRoomView.swift
Features/Chat/Views/MessageListView.swift
Core/Services/FirestoreListenerManager.swift
```

### 3. 攝影模組
複製以下模組：
```
Features/Camera/                   # 完整攝影功能
Core/Services/CloudinaryService.swift # 如需上傳功能
```

### 4. 使用者搜尋功能
複製以下模組：
```
Core/Models/UserModel.swift
Features/UserSearch/               # 完整搜尋功能
```

### 5. 身份驗證模組
複製以下模組：
```
Features/Authentication/           # 完整身份驗證
Core/Models/UserModel.swift
```

## 📋 依賴管理

### Firebase 依賴
- **Authentication**: Firebase Auth, Google Sign-In
- **Chat**: Firestore
- **Core**: Firebase 核心套件

### 第三方服務
- **Camera**: Cloudinary (圖片上傳)
- **UI**: SwiftUI 原生組件

### 系統權限
- **Camera**: 相機使用權限
- **Photos**: 照片庫存取權限

## 🛠️ 整合步驟

### 1. 基礎設定
1. 將需要的模組資料夾複製到新專案
2. 在 Xcode 中加入檔案到專案
3. 安裝相關 Swift Package Manager 依賴

### 2. 配置檔案
1. 複製 `GoogleService-Info.plist`
2. 設定 `CloudinaryConfig.swift` 參數
3. 在 `Info.plist` 中加入使用權限

### 3. 程式碼整合
1. 在 App 入口檔案中引入需要的 ViewModel
2. 設定 Navigation 和路由
3. 測試各功能模組的整合

## ✨ 架構優勢

- **完全模組化**: 每個功能都是獨立、完整的模組
- **標準 MVVM**: 清晰的架構模式，易於理解和維護
- **高度可重用**: 可以選擇性複製需要的功能
- **分離關注點**: Models、Views、ViewModels、Components 各司其職
- **可擴展性**: 新功能只需在 Features/ 下創建新模組
- **一致性**: 所有功能模組都遵循相同的結構規範

## 📈 未來擴展

### 新增功能模組
1. 在 `Features/` 下創建新資料夾
2. 建立完整的 MVVM 結構：
   ```
   Features/NewFeature/
   ├── Models/
   ├── Views/
   ├── ViewModels/
   └── Components/
   ```

### 共用組件開發
1. 在 `Shared/Components/` 中開發可重用組件
2. 在 `Shared/Utils/` 中加入工具函數
3. 在 `Shared/Extensions/` 中加入系統擴展

這個架構為您提供了一個專業、可維護、高度模組化的 iOS 聊天應用基礎，可以輕鬆適應不同專案的需求。