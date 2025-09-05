# ChatExample - 專案架構說明

## 📁 資料夾結構

本專案採用功能導向的架構設計，讓每個模組都能輕鬆複製到其他 App 專案中。

```
ChatExample/
├── Core/                          # 核心功能模組
│   ├── App/                       # App 入口點
│   │   └── ChatExampleApp.swift   # 主要 App 檔案
│   ├── Config/                    # 配置檔案
│   │   └── CloudinaryConfig.swift # Cloudinary 設定
│   ├── Models/                    # 資料模型
│   │   └── ChatModels.swift       # 聊天相關資料模型
│   └── Services/                  # 核心服務
│       ├── CloudinaryService.swift     # 圖片上傳服務
│       └── FirestoreListenerManager.swift # Firestore 監聽器管理
│
├── Features/                      # 功能模組（按功能分類）
│   ├── Authentication/            # 身份驗證功能
│   │   ├── ViewModels/
│   │   │   └── AuthViewModel.swift
│   │   └── Views/
│   │       └── LoginView.swift    # 登入頁面
│   │
│   ├── Camera/                    # 拍照攝影功能
│   │   ├── Components/            # 攝影相關組件
│   │   │   ├── CameraControlsView.swift      # 相機控制按鈕
│   │   │   ├── CameraPreviewComponent.swift  # 相機預覽組件
│   │   │   ├── ImagePickerController.swift   # 圖片選擇器
│   │   │   └── PhotoLibraryPicker.swift      # 照片庫選擇器
│   │   ├── Managers/
│   │   │   └── CameraManager.swift           # 相機管理器
│   │   ├── ViewModels/
│   │   │   └── CameraViewModel.swift         # 相機邏輯處理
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
│   │   ├── ViewModels/
│   │   │   └── MessageViewModel.swift        # 訊息邏輯處理
│   │   └── Views/
│   │       ├── ChatRoomView.swift            # 聊天室主頁面
│   │       └── MessageListView.swift         # 訊息列表頁面
│   │
│   └── UserSearch/                # 使用者搜尋功能
│       └── Views/
│           └── UserSearchView.swift          # 使用者搜尋頁面
│
└── Shared/                        # 共用組件
    ├── Components/                # 共用 UI 組件
    │   └── MainTabView.swift      # 主要 Tab 導航
    ├── Extensions/                # 擴展功能 (預留)
    └── Utils/                     # 工具函數 (預留)
```

## 🔄 複製到其他專案的方法

### 1. 完整聊天功能
複製以下資料夾到新專案：
- `Core/Models/ChatModels.swift`
- `Core/Services/` (CloudinaryService, FirestoreListenerManager)
- `Features/Chat/` (完整聊天功能)
- `Features/Camera/` (如需拍照功能)

### 2. 僅文字聊天
複製以下檔案：
- `Core/Models/ChatModels.swift` 
- `Core/Services/FirestoreListenerManager.swift`
- `Features/Chat/ViewModels/MessageViewModel.swift`
- `Features/Chat/Views/ChatRoomView.swift`
- `Features/Chat/Views/MessageListView.swift`

### 3. 僅攝影功能
複製以下資料夾：
- `Features/Camera/` (完整攝影功能模組)
- `Core/Services/CloudinaryService.swift` (如需上傳功能)

### 4. 僅身份驗證
複製以下資料夾：
- `Features/Authentication/` (完整身份驗證模組)

## 📋 依賴項目

### Firebase
- Firebase Auth (身份驗證)
- Firestore (資料庫)

### Google Sign-In
- Google 登入功能

### Cloudinary
- 圖片上傳服務

### 系統權限
- Camera (相機功能)
- Photo Library (照片庫存取)

## 🛠️ 整合說明

1. **Firebase 設定**：將 `GoogleService-Info.plist` 加入新專案
2. **Cloudinary 設定**：在 `Core/Config/CloudinaryConfig.swift` 中設定您的 Cloudinary 參數
3. **權限設定**：在 `Info.plist` 中加入相機和照片庫使用權限
4. **套件管理**：在 Swift Package Manager 中加入相關依賴

## 🎯 架構優勢

- **模組化設計**：每個功能都是獨立模組，易於維護和複用
- **功能導向**：依照實際功能分類，便於理解和修改
- **清晰命名**：檔案名稱直接反映其功能和用途
- **易於擴展**：新增功能只需在 `Features/` 下創建新資料夾
- **共用組件**：常用元件放在 `Shared/` 中，避免重複程式碼

## 📝 更新紀錄

- 重新組織專案結構，採用功能導向設計
- 重新命名檔案以更好地反映其內容
- 創建清楚的模組分離，便於複用到其他專案