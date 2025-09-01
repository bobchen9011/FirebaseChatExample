# ChatExample - 簡潔聊天應用

基於 SwiftUI 和 Firebase 的即時聊天應用，支援 Google 登入功能。

## 🎯 功能特點

- **Google 登入認證** - 快速安全的 Google 帳號登入
- **即時聊天** - 基於 Firebase Firestore 的實時訊息同步
- **用戶搜尋** - 搜尋並開始與其他用戶的對話
- **已讀回條** - 訊息已讀狀態顯示
- **未讀計數** - 聊天列表顯示未讀訊息數量
- **優雅UI** - 現代化的 SwiftUI 設計

## 📱 應用結構

### Core Models
- `User` - 用戶資料模型
- `ChatRoom` - 聊天室模型
- `Message` - 訊息模型

### ViewModels
- `AuthViewModel` - 認證管理
- `MessageViewModel` - 聊天功能管理

### Views
- `OnBoardingView` - 引導頁面和登入
- `MainTabView` - 主頁面 Tab 導覽
- `MessageListView` - 聊天列表
- `ChatRoomView` - 聊天室界面
- `UserSearchView` - 用戶搜尋

## 🛠 技術架構

- **前端**: SwiftUI + MVVM 架構
- **後端**: Firebase Firestore
- **認證**: Firebase Authentication + Google Sign-In
- **即時更新**: Firestore Snapshot Listeners

## 🚀 設置指南

### 1. Firebase 專案設置

1. 到 [Firebase Console](https://console.firebase.google.com) 創建新專案
2. 啟用 **Authentication** 服務，選擇 Google 登入方式
3. 啟用 **Firestore Database** 服務
4. 下載 `GoogleService-Info.plist` 檔案並替換專案中的範本檔案

### 2. Firestore 安全規則

在 Firebase Console 的 Firestore Database > Rules 中設置：

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // 用戶文檔 - 只能讀取和更新自己的資料
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null; // 允許其他用戶讀取基本資料
    }
    
    // 聊天室 - 只有參與者可以讀寫
    match /chats/{chatId} {
      allow read, write: if request.auth != null && 
        request.auth.uid in resource.data.participants;
      
      // 訊息子集合
      match /messages/{messageId} {
        allow read, write: if request.auth != null && 
          request.auth.uid in get(/databases/$(database)/documents/chats/$(chatId)).data.participants;
      }
    }
  }
}
```

### 3. Xcode 專案設置

1. 在 Xcode 中開啟專案
2. 添加 Firebase SDK 套件：
   - File > Add Package Dependencies
   - 輸入：`https://github.com/firebase/firebase-ios-sdk`
   - 選擇需要的套件：
     - FirebaseAuth
     - FirebaseFirestore
     - GoogleSignIn

3. 在 **Project Settings > Info** 中添加 URL Scheme：
   - 複製 `GoogleService-Info.plist` 中的 `REVERSED_CLIENT_ID`
   - 添加到 **URL Types > URL Schemes**

### 4. 執行應用

1. 確保 `GoogleService-Info.plist` 檔案正確配置
2. 執行專案：`⌘ + R`

## 📋 使用說明

### 首次使用
1. 開啟應用，查看引導頁面
2. 點擊「使用 Google 登入」
3. 完成 Google 認證

### 開始聊天
1. 在首頁點擊「開始新對話」
2. 搜尋想要聊天的用戶
3. 點擊用戶名稱開始對話

### 聊天功能
- 輸入文字並點擊發送按鈕
- 長按訊息可複製內容
- 離開聊天室時自動標記已讀

## 🔧 自定義配置

### 修改應用外觀
在各個 View 檔案中可以調整：
- 顏色主題
- 字體大小
- 界面佈局

### 擴展功能
可以添加的功能：
- 圖片訊息
- 語音訊息  
- 群組聊天
- 訊息搜尋
- 推播通知

## 🐛 疑難排解

### 編譯錯誤
- 確保所有 Firebase 套件正確安裝
- 檢查 `GoogleService-Info.plist` 檔案是否正確添加到專案

### 登入問題
- 確認 Google Sign-In 在 Firebase Console 中已啟用
- 檢查 URL Scheme 設置是否正確

### 聊天問題  
- 確認 Firestore 安全規則設置正確
- 檢查網路連接

## 📝 授權

此專案僅供學習和開發參考使用。

## 🤝 貢獻

歡迎提交 Issues 和 Pull Requests 來改進此專案。

---

*這是一個基於 Firebase 的簡潔聊天應用範例，展示了現代 iOS 開發的最佳實踐。*