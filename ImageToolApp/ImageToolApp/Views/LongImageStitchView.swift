import SwiftUI
import PhotosUI

struct LongImageStitchView: View {
    @StateObject private var viewModel = LongImageStitchViewModel()
    @State private var showingImagePicker = false
    @State private var showResultView = false
    @State private var draggedItem: UIImage?
    
    var body: some View {
        VStack(spacing: 20) {
            // 图片预览区域
            if !viewModel.selectedImages.isEmpty {
                ScrollView {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 10) {
                        ForEach(0..<viewModel.selectedImages.count, id: \.self) { index in
                            ImageCell(
                                image: viewModel.selectedImages[index],
                                index: index,
                                totalCount: viewModel.selectedImages.count,
                                onDelete: { viewModel.removeImage(at: index) },
                                onMoveUp: index > 0 ? { viewModel.moveImage(from: index, to: index - 1) } : nil,
                                onMoveDown: index < viewModel.selectedImages.count - 1 ? { viewModel.moveImage(from: index, to: index + 1) } : nil
                            )
                        }
                    }
                    .padding()
                }
                .frame(maxHeight: 400)
            } else {
                emptyStateView
            }
            
            // 控制区域
            VStack(spacing: 16) {
                // 拼接方向选择
                VStack(alignment: .leading, spacing: 8) {
                    Text("拼接方向")
                        .font(.subheadline)
                    Picker("拼接方向", selection: $viewModel.direction) {
                        Text("纵向").tag(StitchDirection.vertical)
                        Text("横向").tag(StitchDirection.horizontal)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                }
                .padding(.horizontal)
                
                // 间距调节
                HStack {
                    Text("间距: \(Int(viewModel.spacing))px")
                        .font(.subheadline)
                    Slider(value: $viewModel.spacing, in: 0...50, step: 1)
                }
                .padding(.horizontal)
                
                // 按钮组
                HStack(spacing: 20) {
                    Button(action: { showingImagePicker = true }) {
                        HStack {
                            Image(systemName: "plus")
                            Text("添加图片")
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    
                    if viewModel.selectedImages.count >= 2 {
                        Button(action: {
                            viewModel.stitchImages {
                                showResultView = true
                            }
                        }) {
                            HStack {
                                if viewModel.isProcessing {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.8)
                                } else {
                                    Image(systemName: "rectangle.stack")
                                }
                                Text(viewModel.isProcessing ? "处理中..." : "开始拼接")
                            }
                            .padding()
                            .background(viewModel.isProcessing ? Color.gray : Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        .disabled(viewModel.isProcessing)
                    }
                    
                    if !viewModel.selectedImages.isEmpty {
                        Button(action: { viewModel.clearAll() }) {
                            HStack {
                                Image(systemName: "trash")
                                Text("清空")
                            }
                            .padding()
                            .background(Color.red.opacity(0.8))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                    }
                }
            }
            
            Spacer()
        }
        .navigationTitle("长图拼接")
        .sheet(isPresented: $showingImagePicker) {
            MultiImagePicker(selectedImages: $viewModel.selectedImages)
        }
        .fullScreenCover(isPresented: $showResultView) {
            StitchResultView(
                image: viewModel.stitchedImage,
                isPresented: $showResultView,
                onSave: {
                    viewModel.saveResult()
                },
                showSaveSuccess: $viewModel.showSaveSuccess
            )
        }
        .alert("保存成功", isPresented: $viewModel.showSaveSuccess) {
            Button("确定", role: .cancel) {}
        } message: {
            Text("图片已保存到相册")
        }
    }
    
    private var emptyStateView: some View {
        Button(action: { showingImagePicker = true }) {
            VStack(spacing: 20) {
                Image(systemName: "rectangle.stack.badge.plus")
                    .font(.system(size: 60))
                    .foregroundColor(.gray)
                Text("请选择2张或以上图片")
                    .font(.headline)
                    .foregroundColor(.secondary)
                Text("支持垂直/水平拼接")
                    .font(.caption)
                    .foregroundColor(.gray)
                Text("点击此处选择图片")
                    .font(.caption2)
                    .foregroundColor(.blue)
                    .padding(.top, 8)
            }
            .frame(maxWidth: .infinity, maxHeight: 300)
            .background(Color(.systemGray6))
            .cornerRadius(12)
        }
        .padding()
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - 图片单元格（带排序功能）
struct ImageCell: View {
    let image: UIImage
    let index: Int
    let totalCount: Int
    let onDelete: () -> Void
    let onMoveUp: (() -> Void)?
    let onMoveDown: (() -> Void)?
    
    var body: some View {
        VStack(spacing: 4) {
            ZStack(alignment: .topTrailing) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 100, height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                
                // 序号标签
                Text("\(index + 1)")
                    .font(.caption2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(6)
                    .background(Color.blue)
                    .clipShape(Circle())
                    .offset(x: -4, y: 4)
                
                // 删除按钮
                Button(action: onDelete) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                        .background(Color.white)
                        .clipShape(Circle())
                }
                .offset(x: -4, y: 72)
            }
            
            // 排序按钮
            HStack(spacing: 16) {
                Button(action: { onMoveUp?() }) {
                    Image(systemName: "arrow.up.circle")
                        .foregroundColor(onMoveUp != nil ? .blue : .gray)
                }
                .disabled(onMoveUp == nil)
                
                Button(action: { onMoveDown?() }) {
                    Image(systemName: "arrow.down.circle")
                        .foregroundColor(onMoveDown != nil ? .blue : .gray)
                }
                .disabled(onMoveDown == nil)
            }
            .font(.title3)
        }
    }
}

// MARK: - 拼接结果展示界面
struct StitchResultView: View {
    let image: UIImage?
    @Binding var isPresented: Bool
    let onSave: () -> Void
    @Binding var showSaveSuccess: Bool
    
    var body: some View {
        NavigationView {
            VStack {
                if let image = image {
                    // 将图片完整显示在屏幕内
                    GeometryReader { geometry in
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(width: geometry.size.width, height: geometry.size.height)
                    }
                    .background(Color.black)
                } else {
                    Text("图片生成失败")
                        .foregroundColor(.secondary)
                }
            }
            .navigationTitle("拼接结果")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("关闭") {
                        isPresented = false
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        onSave()
                    }) {
                        Image(systemName: "square.and.arrow.down")
                    }
                }
            }
        }
        .alert("保存成功", isPresented: $showSaveSuccess) {
            Button("确定", role: .cancel) {}
        } message: {
            Text("图片已保存到相册")
        }
    }
}

class LongImageStitchViewModel: ObservableObject {
    @Published var selectedImages: [UIImage] = []
    @Published var spacing: CGFloat = 0
    @Published var direction: StitchDirection = .vertical
    @Published var stitchedImage: UIImage?
    @Published var showSaveSuccess = false
    @Published var isProcessing = false
    
    func removeImage(at index: Int) {
        guard index < selectedImages.count else { return }
        selectedImages.remove(at: index)
        stitchedImage = nil
    }
    
    func moveImage(from sourceIndex: Int, to destinationIndex: Int) {
        guard sourceIndex >= 0, sourceIndex < selectedImages.count,
              destinationIndex >= 0, destinationIndex < selectedImages.count else { return }
        
        let image = selectedImages.remove(at: sourceIndex)
        selectedImages.insert(image, at: destinationIndex)
        stitchedImage = nil
    }
    
    func clearAll() {
        selectedImages.removeAll()
        stitchedImage = nil
    }
    
    func stitchImages(completion: @escaping () -> Void) {
        guard selectedImages.count >= 2 else { return }
        
        isProcessing = true
        let images = selectedImages
        let dir = direction
        let space = spacing
        
        // 在后台线程执行拼接操作
        DispatchQueue.global(qos: .userInitiated).async {
            let result = ImageProcessor.shared.stitchImages(images, direction: dir, spacing: space)
            
            // 回到主线程更新 UI
            DispatchQueue.main.async {
                self.stitchedImage = result
                self.isProcessing = false
                completion()
            }
        }
    }
    
    func saveResult() {
        guard let image = stitchedImage else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        showSaveSuccess = true
    }
}

struct MultiImagePicker: UIViewControllerRepresentable {
    @Binding var selectedImages: [UIImage]
    @Environment(\.dismiss) private var dismiss
    
    func makeUIViewController(context: Context) -> PHPickerViewController {
        var config = PHPickerConfiguration(photoLibrary: .shared())
        config.selectionLimit = 0 // 无限制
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
        let parent: MultiImagePicker
        
        init(_ parent: MultiImagePicker) {
            self.parent = parent
        }
        
        func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
            parent.dismiss()
            
            let group = DispatchGroup()
            var images: [UIImage] = []
            
            for result in results {
                group.enter()
                result.itemProvider.loadObject(ofClass: UIImage.self) { object, error in
                    if let image = object as? UIImage {
                        images.append(image)
                    }
                    group.leave()
                }
            }
            
            group.notify(queue: .main) {
                self.parent.selectedImages.append(contentsOf: images)
            }
        }
    }
}

#Preview {
    LongImageStitchView()
}
