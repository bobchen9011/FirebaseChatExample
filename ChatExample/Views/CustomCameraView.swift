import SwiftUI
import AVFoundation
import UIKit

// MARK: - 自訂相機界面
struct CustomCameraView: View {
    @Binding var isPresented: Bool
    @Binding var capturedImage: UIImage?
    
    @StateObject private var cameraManager = CameraManager()
    @State private var showImagePreview = false
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if showImagePreview, let image = capturedImage {
                // 跳轉到圖片預覽
                PhotoPreviewView(
                    image: image,
                    isPresented: $showImagePreview,
                    onSend: { finalImage in
                        capturedImage = finalImage
                        isPresented = false
                    },
                    onCancel: {
                        // 回到相機界面
                        showImagePreview = false
                        capturedImage = nil
                    }
                )
            } else {
                // 相機界面
                cameraPreviewView
            }
        }
        .onAppear {
            cameraManager.startSession()
        }
        .onDisappear {
            cameraManager.stopSession()
        }
    }
    
    // MARK: - 相機預覽界面
    private var cameraPreviewView: some View {
        VStack(spacing: 0) {
            // 頂部留空給動態島
            Spacer()
                .frame(height: 50)
            
            // 相機預覽區域（包含所有控制元件）
            ZStack {
                cameraPreviewArea
                
                // 所有控制按鈕都浮在預覽上方
                VStack {
                    // 頂部按鈕組
                    topFloatingButtons
                    
                    Spacer()
                    
                    // 底部按鈕組
                    bottomFloatingButtons
                }
            }
            
            // 底部留空給安全區域
            Spacer()
                .frame(height: 50)
        }
        .ignoresSafeArea(edges: .top)
    }
    
    // MARK: - 頂部浮動按鈕組
    private var topFloatingButtons: some View {
        HStack {
            // 左側 X 按鈕
            Button(action: {
                isPresented = false
            }) {
                Image(systemName: "xmark")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            // 中間切換鏡頭按鈕
            Button(action: {
                cameraManager.switchCamera()
            }) {
                Image(systemName: "arrow.triangle.2.circlepath.camera")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
            
            Spacer()
            
            // 右側閃光燈按鈕
            Button(action: {
                cameraManager.toggleFlash()
            }) {
                Image(systemName: cameraManager.isFlashOn ? "bolt.fill" : "bolt.slash.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(.white)
                    .frame(width: 44, height: 44)
                    .background(Color.black.opacity(0.5))
                    .clipShape(Circle())
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 50) // 空出空間給動態島
    }
    
    // MARK: - 相機預覽區域（中間部分，上下留空，包含所有控制元件）
    private var cameraPreviewArea: some View {
        CameraPreview(cameraManager: cameraManager)
            .clipped()
            .cornerRadius(20) // 保持圓角，所有控制元件都在這個區域內
    }
    
    // MARK: - 底部浮動按鈕組
    private var bottomFloatingButtons: some View {
        HStack {
            // 左側相簿縮圖
            Button(action: {}) {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gray.opacity(0.3))
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(.white)
                    )
            }
            
            Spacer()
            
            // 中間拍照按鈕
            Button(action: {
                cameraManager.capturePhoto { image in
                    if let image = image {
                        capturedImage = image
                        showImagePreview = true
                    }
                }
            }) {
                ZStack {
                    Circle()
                        .stroke(Color.white, lineWidth: 6)
                        .frame(width: 72, height: 72)
                    
                    Circle()
                        .fill(Color.white)
                        .frame(width: 60, height: 60)
                }
            }
            
            Spacer()
            
            // 右側效果按鈕
            Button(action: {}) {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.6))
                        .frame(width: 44, height: 44)
                    
                    Image(systemName: "face.smiling")
                        .foregroundColor(.white)
                        .font(.system(size: 20))
                }
            }
        }
        .padding(.horizontal, 30)
        .padding(.bottom, 34)
    }
}

// MARK: - 相機預覽組件
struct CameraPreview: UIViewRepresentable {
    let cameraManager: CameraManager
    
    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        
        DispatchQueue.main.async {
            let previewLayer = cameraManager.previewLayer
            previewLayer.frame = view.bounds
            previewLayer.videoGravity = .resizeAspectFill // 填滿模式，與圖片預覽一致
            view.layer.addSublayer(previewLayer)
        }
        
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        DispatchQueue.main.async {
            if let layer = uiView.layer.sublayers?.first as? AVCaptureVideoPreviewLayer {
                layer.frame = uiView.bounds
            }
        }
    }
}

// MARK: - 相機管理器
class CameraManager: NSObject, ObservableObject {
    private let captureSession = AVCaptureSession()
    private var photoOutput = AVCapturePhotoOutput()
    private var videoDeviceInput: AVCaptureDeviceInput?
    
    let previewLayer = AVCaptureVideoPreviewLayer()
    
    @Published var isFlashOn = false
    
    private var photoCaptureCompletionHandler: ((UIImage?) -> Void)?
    
    override init() {
        super.init()
        setupCamera()
    }
    
    private func setupCamera() {
        captureSession.sessionPreset = .photo
        previewLayer.session = captureSession
        
        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let input = try? AVCaptureDeviceInput(device: camera) else {
            print("❌ 無法設置相機")
            return
        }
        
        if captureSession.canAddInput(input) {
            captureSession.addInput(input)
            videoDeviceInput = input
        }
        
        if captureSession.canAddOutput(photoOutput) {
            captureSession.addOutput(photoOutput)
        }
    }
    
    func startSession() {
        if !captureSession.isRunning {
            DispatchQueue.global(qos: .userInitiated).async {
                self.captureSession.startRunning()
            }
        }
    }
    
    func stopSession() {
        if captureSession.isRunning {
            captureSession.stopRunning()
        }
    }
    
    func capturePhoto(completion: @escaping (UIImage?) -> Void) {
        photoCaptureCompletionHandler = completion
        
        let settings = AVCapturePhotoSettings()
        if isFlashOn {
            settings.flashMode = .on
        } else {
            settings.flashMode = .off
        }
        
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    func switchCamera() {
        guard let currentInput = videoDeviceInput else { return }
        
        let currentPosition = currentInput.device.position
        let newPosition: AVCaptureDevice.Position = currentPosition == .back ? .front : .back
        
        guard let newCamera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: newPosition),
              let newInput = try? AVCaptureDeviceInput(device: newCamera) else {
            return
        }
        
        captureSession.beginConfiguration()
        captureSession.removeInput(currentInput)
        
        if captureSession.canAddInput(newInput) {
            captureSession.addInput(newInput)
            videoDeviceInput = newInput
        } else {
            captureSession.addInput(currentInput)
        }
        
        captureSession.commitConfiguration()
    }
    
    func toggleFlash() {
        isFlashOn.toggle()
    }
}

// MARK: - 相機拍照代理
extension CameraManager: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let imageData = photo.fileDataRepresentation(),
              let image = UIImage(data: imageData) else {
            photoCaptureCompletionHandler?(nil)
            return
        }
        
        photoCaptureCompletionHandler?(image)
        photoCaptureCompletionHandler = nil
    }
}

// MARK: - 預覽
struct CustomCameraView_Previews: PreviewProvider {
    static var previews: some View {
        CustomCameraView(
            isPresented: .constant(true),
            capturedImage: .constant(nil)
        )
    }
}