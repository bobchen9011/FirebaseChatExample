import SwiftUI
import UIKit
import AVFoundation

// MARK: - 聊天室圖片選擇器 (已簡化為直接拍照)
// 注意：此組件現在僅用於保持兼容性，實際功能已移至 ChatImagePickerController
struct ChatImagePicker: View {
    @Binding var isPresented: Bool
    @Binding var selectedImage: UIImage?
    @Binding var imageCaption: String
    
    let onSendImage: (UIImage, String) -> Void
    
    var body: some View {
        // 此組件現在只顯示說明信息，實際功能已移至 ChatRoomView 直接調用 ChatImagePickerController
        VStack {
            Text("請使用聊天室中的相機和照片按鈕")
                .font(.title2)
                .padding()
            
            Button("關閉") {
                isPresented = false
            }
            .padding()
        }
    }
}


// MARK: - 聊天專用的 ImagePicker
struct ChatImagePickerController: UIViewControllerRepresentable {
    @Binding var image: UIImage?
    let sourceType: UIImagePickerController.SourceType
    @Environment(\.presentationMode) var presentationMode
    
    func makeUIViewController(context: Context) -> UIViewController {
        print("🎬 創建 ImagePicker，源類型: \(sourceType == .camera ? "相機" : "照片庫")")
        
        // 檢查相機是否可用
        if sourceType == .camera {
            guard UIImagePickerController.isSourceTypeAvailable(.camera) else {
                print("❌ 相機不可用 (可能在模擬器中)")
                return createErrorViewController(message: "相機不可用\n請在真實設備上測試相機功能")
            }
            
            // 檢查相機權限
            let authStatus = AVCaptureDevice.authorizationStatus(for: .video)
            print("📹 相機權限狀態: \(authStatus.rawValue)")
        }
        
        // 檢查照片庫是否可用
        if sourceType == .photoLibrary {
            guard UIImagePickerController.isSourceTypeAvailable(.photoLibrary) else {
                print("❌ 照片庫不可用")
                return createErrorViewController(message: "照片庫不可用")
            }
        }
        
        let picker = UIImagePickerController()
        picker.sourceType = sourceType
        picker.delegate = context.coordinator
        
        // 設置相機的額外屬性
        if sourceType == .camera {
            picker.cameraCaptureMode = .photo
            picker.cameraDevice = .rear
            picker.allowsEditing = false
            picker.modalPresentationStyle = .fullScreen
            
            // 隱藏系統相機控制，使用自定義UI
            picker.showsCameraControls = false
            
            // 設置相機視圖變換，調整預覽區域
            setupCameraTransform(for: picker)
            
            // 創建完全自定義的相機覆蓋視圖
            let overlayView = createCustomCameraOverlay(for: picker, coordinator: context.coordinator)
            picker.cameraOverlayView = overlayView
        } else {
            picker.allowsEditing = false
            picker.modalPresentationStyle = .pageSheet
        }
        
        print("✅ ImagePicker 控制器已創建完成")
        return picker
    }
    
    // 設置相機視圖變換，調整預覽區域
    private func setupCameraTransform(for picker: UIImagePickerController) {
        // 獲取屏幕尺寸和安全區域
        let screenBounds = UIScreen.main.bounds
        var safeAreaInsets = UIEdgeInsets.zero
        if #available(iOS 15.0, *) {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                safeAreaInsets = windowScene.windows.first?.safeAreaInsets ?? UIEdgeInsets.zero
            }
        } else {
            safeAreaInsets = UIApplication.shared.windows.first?.safeAreaInsets ?? UIEdgeInsets.zero
        }
        
        let statusBarHeight = safeAreaInsets.top
        let bottomSafeArea = safeAreaInsets.bottom
        let topControlHeight: CGFloat = 80 + statusBarHeight  // 減小頂部高度
        let bottomControlHeight: CGFloat = 200 + bottomSafeArea  // 減小底部高度
        
        // 讓相機預覽幾乎填滿整個屏幕，並添加圓角
        let transform = CGAffineTransform(scaleX: 1.05, y: 1.05)
        picker.cameraViewTransform = transform
        
        // 延遲添加圓角和遮罩效果
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            self.applyCameraRoundedMask(to: picker, topHeight: topControlHeight, bottomHeight: bottomControlHeight)
        }
        
    }
    
    // 應用圓角遮罩效果 - 與圖片預覽保持一致的 20px 圓角
    private func applyCameraRoundedMask(to picker: UIImagePickerController, topHeight: CGFloat, bottomHeight: CGFloat) {
        guard let cameraView = picker.view else { return }
        
        let screenBounds = UIScreen.main.bounds
        
        // 創建遮罩形狀 - 使用與圖片預覽相同的 20px 圓角
        let maskLayer = CAShapeLayer()
        let cornerRadius: CGFloat = 20  // 改為與圖片預覽一致的 20px
        
        // 創建圓角矩形路徑
        let maskPath = UIBezierPath(roundedRect: screenBounds, cornerRadius: cornerRadius)
        maskLayer.path = maskPath.cgPath
        
        // 應用遮罩
        cameraView.layer.mask = maskLayer
        cameraView.layer.masksToBounds = true
        
        print("✅ 已應用圓角遮罩效果 (20px，與圖片預覽一致)")
    }
    
    // 創建簡潔的相機覆蓋視圖（使用預覽界面的樣式）
    private func createCustomCameraOverlay(for picker: UIImagePickerController, coordinator: Coordinator) -> UIView {
        let screenBounds = UIScreen.main.bounds
        let overlayView = UIView(frame: screenBounds)
        overlayView.backgroundColor = UIColor.clear
        
        // 獲取安全區域
        var safeAreaInsets = UIEdgeInsets.zero
        if #available(iOS 15.0, *) {
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene {
                safeAreaInsets = windowScene.windows.first?.safeAreaInsets ?? UIEdgeInsets.zero
            }
        } else {
            safeAreaInsets = UIApplication.shared.windows.first?.safeAreaInsets ?? UIEdgeInsets.zero
        }
        
        let statusBarHeight = safeAreaInsets.top
        let bottomSafeArea = safeAreaInsets.bottom
        
        // 頂部控制區域（透明，無背景）
        let topControlHeight: CGFloat = 120 + statusBarHeight
        
        let buttonY = statusBarHeight + 10
        
        // 左上角 X 按鈕
        let closeButton = UIButton(type: .system)
        closeButton.setImage(UIImage(systemName: "xmark"), for: .normal)
        closeButton.tintColor = .white
        closeButton.frame = CGRect(x: 12, y: buttonY, width: 44, height: 44)
        closeButton.addAction(UIAction { _ in
            coordinator.dismissPicker(picker)
        }, for: .touchUpInside)
        overlayView.addSubview(closeButton)
        
        // 中間：切換鏡頭按鈕
        let switchCameraButton = UIButton(type: .system)
        switchCameraButton.setImage(UIImage(systemName: "arrow.triangle.2.circlepath.camera"), for: .normal)
        switchCameraButton.tintColor = .white
        switchCameraButton.frame = CGRect(x: (screenBounds.width - 44) / 2, y: buttonY, width: 44, height: 44)
        overlayView.addSubview(switchCameraButton)
        
        // 右上角：閃光燈按鈕
        let flashButton = UIButton(type: .system)
        flashButton.setImage(UIImage(systemName: "bolt.slash.fill"), for: .normal)
        flashButton.tintColor = .white
        flashButton.frame = CGRect(x: screenBounds.width - 56, y: buttonY, width: 44, height: 44)
        overlayView.addSubview(flashButton)
        
        // 底部控制區域 - 改為透明背景，不遮住相機預覽的圓角
        let bottomHeight: CGFloat = 180 + bottomSafeArea
        let bottomControlArea = UIView()
        bottomControlArea.backgroundColor = UIColor.clear  // 改為透明背景
        bottomControlArea.frame = CGRect(x: 0, y: screenBounds.height - bottomHeight, width: screenBounds.width, height: bottomHeight)
        
        overlayView.addSubview(bottomControlArea)
        
        // 調整按鈕垂直位置，使其更居中
        let buttonAreaHeight: CGFloat = 100 // 按鈕區域高度
        let buttonCenterY = screenBounds.height - bottomHeight + (bottomHeight - bottomSafeArea - buttonAreaHeight) / 2 + buttonAreaHeight / 2
        
        // 左側縮圖按鈕 - 添加半透明背景
        let thumbnailButton = UIButton(type: .system)
        if let lastImage = UIImage(systemName: "photo") {
            thumbnailButton.setImage(lastImage, for: .normal)
            thumbnailButton.tintColor = .white
        }
        thumbnailButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        thumbnailButton.layer.cornerRadius = 22
        thumbnailButton.clipsToBounds = true
        thumbnailButton.frame = CGRect(x: 30, y: buttonCenterY - 22, width: 44, height: 44)
        overlayView.addSubview(thumbnailButton)
        
        // 中間大白色拍照按鈕 - 添加陰影和更好的背景
        let captureButton = UIButton(type: .system)
        captureButton.layer.borderWidth = 6
        captureButton.layer.borderColor = UIColor.white.cgColor
        captureButton.backgroundColor = UIColor.white.withAlphaComponent(0.2)
        captureButton.layer.cornerRadius = 36
        captureButton.layer.shadowColor = UIColor.black.cgColor
        captureButton.layer.shadowOpacity = 0.3
        captureButton.layer.shadowOffset = CGSize(width: 0, height: 2)
        captureButton.layer.shadowRadius = 4
        captureButton.frame = CGRect(x: (screenBounds.width - 72) / 2, y: buttonCenterY - 36, width: 72, height: 72)
        captureButton.addAction(UIAction { _ in
            picker.takePicture()
        }, for: .touchUpInside)
        overlayView.addSubview(captureButton)
        
        // 右側表情按鈕（添加背景和圓角）
        let effectButton = UIButton(type: .system)
        effectButton.setImage(UIImage(systemName: "face.smiling"), for: .normal)
        effectButton.tintColor = .white
        effectButton.backgroundColor = UIColor.black.withAlphaComponent(0.6)
        effectButton.layer.cornerRadius = 22
        effectButton.frame = CGRect(x: screenBounds.width - 74, y: buttonCenterY - 22, width: 44, height: 44)
        overlayView.addSubview(effectButton)
        
        return overlayView
    } 
    
    // 創建錯誤提示控制器
    private func createErrorViewController(message: String) -> UIViewController {
        let errorVC = UIViewController()
        errorVC.view.backgroundColor = UIColor.systemBackground
        
        let label = UILabel()
        label.text = message
        label.textAlignment = .center
        label.numberOfLines = 0
        label.textColor = UIColor.label
        label.font = UIFont.systemFont(ofSize: 16)
        label.translatesAutoresizingMaskIntoConstraints = false
        
        let closeButton = UIButton(type: .system)
        closeButton.setTitle("關閉", for: .normal)
        closeButton.titleLabel?.font = UIFont.systemFont(ofSize: 18, weight: .medium)
        closeButton.translatesAutoresizingMaskIntoConstraints = false
        closeButton.addTarget(errorVC, action: #selector(ErrorViewController.dismissSelf), for: .touchUpInside)
        
        errorVC.view.addSubview(label)
        errorVC.view.addSubview(closeButton)
        
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: errorVC.view.centerXAnchor),
            label.centerYAnchor.constraint(equalTo: errorVC.view.centerYAnchor, constant: -30),
            label.leadingAnchor.constraint(greaterThanOrEqualTo: errorVC.view.leadingAnchor, constant: 20),
            label.trailingAnchor.constraint(lessThanOrEqualTo: errorVC.view.trailingAnchor, constant: -20),
            
            closeButton.centerXAnchor.constraint(equalTo: errorVC.view.centerXAnchor),
            closeButton.topAnchor.constraint(equalTo: label.bottomAnchor, constant: 20)
        ])
        
        return ErrorViewController(baseController: errorVC)
    }
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, UIImagePickerControllerDelegate, UINavigationControllerDelegate {
        let parent: ChatImagePickerController
        
        init(_ parent: ChatImagePickerController) {
            self.parent = parent
        }
        
        func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
            print("🖼️ 用戶選擇了圖片")
            
            if let image = info[.originalImage] as? UIImage {
                print("✅ 圖片獲取成功，尺寸: \(image.size)")
                parent.image = image
                
                // 如果是相機拍攝，顯示預覽界面
                if parent.sourceType == .camera {
                    showPhotoPreview(image: image, in: picker)
                } else {
                    // 照片庫直接關閉
                    picker.dismiss(animated: true) {
                        print("✅ ImagePicker 已關閉")
                    }
                }
            } else {
                print("❌ 無法獲取選擇的圖片")
                picker.dismiss(animated: true)
            }
        }
        
        // 顯示照片預覽界面
        private func showPhotoPreview(image: UIImage, in picker: UIImagePickerController) {
            let previewView = PhotoPreviewView(
                image: image,
                isPresented: .constant(true),
                onSend: { finalImage in
                    self.parent.image = finalImage
                    picker.dismiss(animated: true) {
                        print("✅ 照片已發送，ImagePicker 已關閉")
                    }
                },
                onCancel: {
                    // 取消，回到相機界面
                    print("❌ 用戶取消發送照片")
                }
            )
            
            let hostingController = UIHostingController(rootView: previewView)
            hostingController.modalPresentationStyle = .fullScreen
            picker.present(hostingController, animated: true)
        }
        
        func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
            print("❌ 用戶取消了圖片選擇")
            picker.dismiss(animated: true) {
                print("✅ ImagePicker 已取消並關閉")
            }
        }
        
        // 自定義關閉方法，供X按鈕調用
        func dismissPicker(_ picker: UIImagePickerController) {
            print("❌ 用戶點擊X按鈕關閉相機")
            picker.dismiss(animated: true) {
                print("✅ 相機已通過X按鈕關閉")
            }
        }
    }
}

// MARK: - 錯誤處理控制器
class ErrorViewController: UIViewController {
    private let baseController: UIViewController
    
    init(baseController: UIViewController) {
        self.baseController = baseController
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        addChild(baseController)
        view.addSubview(baseController.view)
        baseController.view.frame = view.bounds
        baseController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        baseController.didMove(toParent: self)
    }
    
    @objc func dismissSelf() {
        dismiss(animated: true)
    }
}
