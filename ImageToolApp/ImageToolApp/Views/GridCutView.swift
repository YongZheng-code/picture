import SwiftUI
import PhotosUI

struct GridCutView: View {
    @StateObject private var viewModel = GridCutViewModel()
    @State private var showingImagePicker = false
    
    var body: some View {
        VStack(spacing: 20) {
            // 原图预览
            if let originalImage = viewModel.originalImage {
                VStack(spacing: 10) {
                    Text("原图")
                        .font(.headline)
                    Image(uiImage: originalImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 200)
                        .cornerRadius(8)
                }
                .padding()
            } else {
                emptyStateView
            }
            
            // 控制按钮
            HStack(spacing: 20) {
                Button(action: { showingImagePicker = true }) {
                    HStack {
                        Image(systemName: "photo")
                        Text(viewModel.originalImage == nil ? "选择图片" : "更换图片")
                    }
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
                if viewModel.originalImage != nil {
                    Button(action: { viewModel.cutImage() }) {
                        HStack {
                            Image(systemName: "scissors")
                            Text("开始切割")
                        }
                        .padding()
                        .background(Color.green)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
            }
            
            // 切割结果
            if !viewModel.gridImages.isEmpty {
                VStack(spacing: 10) {
                    Text("九宫格预览")
                        .font(.headline)
                    
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 4) {
                        ForEach(0..<viewModel.gridImages.count, id: \.self) { index in
                            Image(uiImage: viewModel.gridImages[index])
                                .resizable()
                                .scaledToFill()
                                .frame(width: 100, height: 100)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                        }
                    }
                    .padding()
                    
                    Button(action: { viewModel.saveAllImages() }) {
                        HStack {
                            Image(systemName: "square.and.arrow.down.on.square")
                            Text("保存全部到相册")
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
            }
            
            Spacer()
        }
        .navigationTitle("九宫格切图")
        .sheet(isPresented: $showingImagePicker) {
            SingleImagePicker(selectedImage: $viewModel.originalImage)
        }
        .alert("保存成功", isPresented: $viewModel.showSaveSuccess) {
            Button("确定", role: .cancel) {}
        } message: {
            Text("所有图片已保存到相册")
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "square.grid.2x2")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("请选择一张图片")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("将自动切割成9张朋友圈样式")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: 200)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding()
    }
}

class GridCutViewModel: ObservableObject {
    @Published var originalImage: UIImage?
    @Published var gridImages: [UIImage] = []
    @Published var showSaveSuccess = false
    
    func cutImage() {
        guard let image = originalImage else { return }
        if let images = ImageProcessor.shared.cutImageIntoGrid(image, rows: 3, columns: 3) {
            gridImages = images
        }
    }
    
    func saveAllImages() {
        for image in gridImages {
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        }
        showSaveSuccess = true
    }
}

struct SingleImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImage: UIImage?
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.selectionLimit = 1
        config.filter = .images
        
        let picker = PHPickerViewController(configuration: config)
        picker.delegate = context.coordinator
        return picker
    }
    
    func updateUIViewController(_ uiViewController: PHPickerViewController, context: Context) {}
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PHPickerViewControllerDelegate {
        let parent: SingleImagePicker
        
        init(_ parent: SingleImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.dismiss()
            
            guard let result = results.first else { return }
            
            result.itemProvider.loadObject(ofClass: UIImage.self) { object, error in
                if let image = object as? UIImage {
                    DispatchQueue.main.async {
                        self.parent.selectedImage = image
                    }
                }
            }
        }
    }
}

#Preview {
    GridCutView()
}
