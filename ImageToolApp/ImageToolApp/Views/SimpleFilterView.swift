import SwiftUI
import PhotosUI

struct SimpleFilterView: View {
    @StateObject private var viewModel = SimpleFilterViewModel()
    @State private var showingImagePicker = false
    
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    var body: some View {
        VStack(spacing: 20) {
            // 图片预览
            if let filteredImage = viewModel.filteredImage {
                VStack(spacing: 10) {
                    Text("预览")
                        .font(.headline)
                    Image(uiImage: filteredImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 250)
                        .cornerRadius(8)
                }
                .padding()
            } else if viewModel.originalImage != nil {
                loadingView
            } else {
                emptyStateView
            }
            
            // 滤镜选择
            if viewModel.originalImage != nil {
                VStack(spacing: 10) {
                    Text("选择滤镜")
                        .font(.headline)
                    
                    LazyVGrid(columns: columns, spacing: 10) {
                        ForEach(FilterType.allCases, id: \.self) { filter in
                            FilterButton(
                                filter: filter,
                                isSelected: viewModel.selectedFilter == filter,
                                previewImage: viewModel.originalImage
                            ) {
                                viewModel.applyFilter(filter)
                            }
                        }
                    }
                    .padding(.horizontal)
                    
                    // 操作按钮
                    HStack(spacing: 20) {
                        Button(action: { showingImagePicker = true }) {
                            HStack {
                                Image(systemName: "photo")
                                Text("更换图片")
                            }
                            .padding()
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        
                        Button(action: { viewModel.saveFilteredImage() }) {
                            HStack {
                                Image(systemName: "square.and.arrow.down")
                                Text("保存")
                            }
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                    }
                }
            }
            
            Spacer()
        }
        .navigationTitle("简单滤镜")
        .sheet(isPresented: $showingImagePicker) {
            SingleImagePicker(selectedImage: $viewModel.originalImage)
        }
        .alert("保存成功", isPresented: $viewModel.showSaveSuccess) {
            Button("确定", role: .cancel) {}
        } message: {
            Text("滤镜图片已保存到相册")
        }
        .onChange(of: viewModel.originalImage) { newImage in
            if newImage != nil {
                viewModel.applyFilter(.original)
            }
        }
    }
    
    private var loadingView: some View {
        VStack {
            ProgressView()
                .scaleEffect(1.5)
            Text("处理中...")
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.top)
        }
        .frame(maxWidth: .infinity, maxHeight: 250)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding()
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "camera.filters")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("请选择一张图片")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("应用黑白、复古等经典滤镜")
                .font(.caption)
                .foregroundColor(.gray)
            
            Button(action: { showingImagePicker = true }) {
                HStack {
                    Image(systemName: "photo")
                    Text("选择图片")
                }
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(10)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: 300)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding()
    }
}

struct FilterButton: View {
    let filter: FilterType
    let isSelected: Bool
    let previewImage: UIImage?
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                if let image = previewImage {
                    Image(uiImage: applyPreviewFilter(to: image))
                        .resizable()
                        .scaledToFill()
                        .frame(width: 70, height: 70)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 70, height: 70)
                }
                
                Text(filter.rawValue)
                    .font(.caption)
                    .foregroundColor(isSelected ? .blue : .primary)
            }
            .padding(8)
            .background(isSelected ? Color.blue.opacity(0.1) : Color.clear)
            .cornerRadius(10)
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
    }
    
    private func applyPreviewFilter(to image: UIImage) -> UIImage {
        // 为了性能，预览时使用缩略图
        let size = CGSize(width: 100, height: 100)
        UIGraphicsBeginImageContextWithOptions(size, false, 0)
        image.draw(in: CGRect(origin: .zero, size: size))
        let thumbnail = UIGraphicsGetImageFromCurrentImageContext()
        UIGraphicsEndImageContext()
        
        guard let thumb = thumbnail,
              let filtered = ImageProcessor.shared.applyFilter(thumb, filterType: filter) else {
            return image
        }
        return filtered
    }
}

class SimpleFilterViewModel: ObservableObject {
    @Published var originalImage: UIImage?
    @Published var filteredImage: UIImage?
    @Published var selectedFilter: FilterType = .original
    @Published var showSaveSuccess = false
    
    func applyFilter(_ filter: FilterType) {
        guard let image = originalImage else { return }
        
        selectedFilter = filter
        
        // 在后台线程处理
        DispatchQueue.global(qos: .userInitiated).async {
            let result = ImageProcessor.shared.applyFilter(image, filterType: filter)
            
            DispatchQueue.main.async {
                self.filteredImage = result
            }
        }
    }
    
    func saveFilteredImage() {
        guard let image = filteredImage else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        showSaveSuccess = true
    }
}

#Preview {
    SimpleFilterView()
}
