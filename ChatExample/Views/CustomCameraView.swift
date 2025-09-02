import SwiftUI

// MARK: - 自訂相機界面
struct CustomCameraView: View {
    @Binding var isPresented: Bool
    @Binding var capturedImage: UIImage?
    
    @StateObject private var viewModel = CameraViewModel()
    
    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            if viewModel.showImagePreview, let image = viewModel.capturedImage {
                // 跳轉到圖片預覽
                PhotoPreviewView(
                    image: image,
                    isPresented: $viewModel.showImagePreview,
                    onSend: { finalImage in
                        viewModel.sendPhoto(finalImage) { processedImage in
                            capturedImage = processedImage
                            isPresented = false
                        }
                    },
                    onCancel: {
                        viewModel.cancelPhotoPreview()
                    }
                )
            } else {
                // 相機界面
                cameraView
            }
        }
        .onAppear {
            viewModel.startCameraSession()
        }
        .onDisappear {
            viewModel.stopCameraSession()
        }
        .alert("相機錯誤", isPresented: $viewModel.showError) {
            Button("確定") {
                viewModel.dismissError()
            }
        } message: {
            Text(viewModel.errorMessage)
        }
    }
    
    // MARK: - 相機界面
    private var cameraView: some View {
        VStack(spacing: 0) {
            // 頂部留空給動態島
            Spacer()
                .frame(height: 50)
            
            // 相機預覽區域（包含所有控制元件）
            ZStack {
                // 相機預覽
                CameraPreviewComponent(viewModel: viewModel)
                    .clipped()
                    .cornerRadius(20)
                
                // 浮動控制按鈕
                CameraControlsView(viewModel: viewModel) {
                    isPresented = false
                }
            }
            
            // 底部留空給安全區域
            Spacer()
                .frame(height: 50)
        }
        .ignoresSafeArea(edges: .top)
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