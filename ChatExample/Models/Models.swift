import Foundation
import FirebaseFirestore

// MARK: - User Model
struct User: Identifiable, Codable {
    @DocumentID var id: String?
    var username: String
    var email: String
    var profileImageUrl: String?
    var createdAt: Date = Date()
}

// MARK: - ChatRoom Model
struct ChatRoom: Identifiable, Codable {
    @DocumentID var id: String?
    var participants: [String]
    var lastMessage: String?
    var lastTimestamp: Date?
    var lastMessageSenderId: String?
    var lastMessageIsRead: Bool = false
    var unreadCount: Int = 0
}

// MARK: - Message Model
struct Message: Identifiable, Codable {
    @DocumentID var id: String?
    var chatId: String
    var senderId: String
    var content: String
    var timestamp: Date
    var isRead: Bool
    var messageType: MessageType = .text
    var imageUrl: String?
    var imageLocalPath: String?
    var imageSize: ImageSize?
    var uploadStatus: ImageUploadStatus = .none
    
    var isImageMessage: Bool {
        return messageType == .image || messageType == .imageWithText
    }
    
    var hasTextContent: Bool {
        return !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }
}

// MARK: - Supporting Enums and Structs
enum MessageType: String, Codable, CaseIterable {
    case text = "text"
    case image = "image"
    case imageWithText = "image_with_text"
}

struct ImageSize: Codable {
    var width: Double
    var height: Double
    
    func scaledSize(maxWidth: Double, maxHeight: Double) -> ImageSize {
        let aspectRatio = width / height
        
        if width <= maxWidth && height <= maxHeight {
            return self
        }
        
        let scaledByWidth = ImageSize(width: maxWidth, height: maxWidth / aspectRatio)
        let scaledByHeight = ImageSize(width: maxHeight * aspectRatio, height: maxHeight)
        
        if scaledByWidth.height <= maxHeight {
            return scaledByWidth
        } else {
            return scaledByHeight
        }
    }
}

enum ImageUploadStatus: String, Codable {
    case none = "none"
    case uploading = "uploading"
    case completed = "completed"
    case failed = "failed"
}