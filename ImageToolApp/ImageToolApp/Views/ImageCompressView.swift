import SwiftUI
import PhotosUI

struct ImageCompressView: View {
    @StateObject private var viewModel = ImageCompressViewModel()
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
                        .frame(maxHeight: 150)
                        .cornerRadius(8)
                    
                    HStack {
                        Text("原始大小: \(viewModel.originalSize)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                }
                .padding()
            } else {
                emptyStateView
            }
            
            // 控制区域
            if viewModel.originalImage != nil {
                VStack(spacing: 16) {
                    // 压缩模式选择
                    Picker("压缩模式", selection: $viewModel.compressMode) {
                        ForEach(CompressMode.allCases, id: \.self) { mode in
                            Text(mode.rawValue).tag(mode)
                        }
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal)
                    
                    // 根据模式显示不同控制
                    switch viewModel.compressMode {
                    case .quality:
                        // 压缩质量滑块
                        VStack(alignment: .leading, spacing: 8) {
                            Text("压缩质量: \(Int(viewModel.quality * 100))%")
                                .font(.subheadline)
                            Slider(value: $viewModel.quality, in: 0.1...1.0, step: 0.05)
                        }
                        .padding(.horizontal)
                        
                    case .size:
                        // 目标大小输入
                        HStack {
                            Text("目标大小 (KB):")
                                .font(.subheadline)
                            TextField("不限制", value: $viewModel.targetSizeKB, format: .number)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .keyboardType(.numberPad)
                                .frame(width: 100)
                        }
                        .padding(.horizontal)
                        
                    case .dimension:
                        // 尺寸压缩
                        VStack(alignment: .leading, spacing: 12) {
                            Text("最大边长: \(Int(viewModel.maxDimension))px")
                                .font(.subheadline)
                            Slider(value: $viewModel.maxDimension, in: 100...4000, step: 100)
                            
                            // 常用尺寸快捷按钮
                            HStack(spacing: 8) {
                                ForEach([512, 1024, 2048], id: \.self) { size in
                                    Button(action: { viewModel.maxDimension = Double(size) }) {
                                        Text("\(size)")
                                            .font(.caption)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 6)
                                            .background(viewModel.maxDimension == Double(size) ? Color.blue : Color.gray.opacity(0.3))
                                            .foregroundColor(viewModel.maxDimension == Double(size) ? .white : .primary)
                                            .cornerRadius(6)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                        
                    case .appStore:
                        // 应用商店专用尺寸
                        VStack(alignment: .leading, spacing: 12) {
                            Text("应用商店截图尺寸")
                                .font(.subheadline)
                            
                            // iOS App Store
                            VStack(alignment: .leading, spacing: 8) {
                                Text("App Store (iOS)")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                    ForEach(AppStoreSize.iOSSizes, id: \.name) { size in
                                        Button(action: { viewModel.selectedAppStoreSize = size }) {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(size.name)
                                                    .font(.caption)
                                                    .fontWeight(.medium)
                                                Text("\(Int(size.width))×\(Int(size.height))")
                                                    .font(.caption2)
                                                    .foregroundColor(.secondary)
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(8)
                                            .background(viewModel.selectedAppStoreSize?.name == size.name ? Color.blue.opacity(0.2) : Color.gray.opacity(0.1))
                                            .cornerRadius(8)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(viewModel.selectedAppStoreSize?.name == size.name ? Color.blue : Color.clear, lineWidth: 1)
                                            )
                                        }
                                        .foregroundColor(.primary)
                                    }
                                }
                            }
                            
                            // Google Play
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Google Play")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                                    ForEach(AppStoreSize.androidSizes, id: \.name) { size in
                                        Button(action: { viewModel.selectedAppStoreSize = size }) {
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(size.name)
                                                    .font(.caption)
                                                    .fontWeight(.medium)
                                                Text("\(Int(size.width))×\(Int(size.height))")
                                                    .font(.caption2)
                                                    .foregroundColor(.secondary)
                                            }
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                            .padding(8)
                                            .background(viewModel.selectedAppStoreSize?.name == size.name ? Color.green.opacity(0.2) : Color.gray.opacity(0.1))
                                            .cornerRadius(8)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 8)
                                                    .stroke(viewModel.selectedAppStoreSize?.name == size.name ? Color.green : Color.clear, lineWidth: 1)
                                            )
                                        }
                                        .foregroundColor(.primary)
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    // 按钮
                    HStack(spacing: 20) {
                        Button(action: { viewModel.compressImage() }) {
                            HStack {
                                Image(systemName: "arrow.down.circle")
                                Text("开始压缩")
                            }
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        
                        Button(action: { viewModel.reset() }) {
                            HStack {
                                Image(systemName: "arrow.counterclockwise")
                                Text("重置")
                            }
                            .padding()
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                    }
                }
            }
            
            // 压缩结果
            if let compressedImage = viewModel.compressedImage {
                VStack(spacing: 10) {
                    Text("压缩后")
                        .font(.headline)
                    
                    Image(uiImage: compressedImage)
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 150)
                        .cornerRadius(8)
                    
                    HStack {
                        Text("压缩后大小: \(viewModel.compressedSize)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                        if let ratio = viewModel.compressionRatio {
                            Text("压缩率: \(ratio)")
                                .font(.caption)
                                .foregroundColor(.green)
                        }
                    }
                    
                    Button(action: { viewModel.saveCompressedImage() }) {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                            Text("保存到相册")
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding()
            }
            
            Spacer()
        }
        .navigationTitle("图片压缩")
        .sheet(isPresented: $showingImagePicker) {
            SingleImagePicker(selectedImage: $viewModel.originalImage)
        }
        .alert("保存成功", isPresented: $viewModel.showSaveSuccess) {
            Button("确定", role: .cancel) {}
        } message: {
            Text("压缩后的图片已保存到相册")
        }
        .onChange(of: viewModel.originalImage) { _ in
            viewModel.calculateOriginalSize()
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "arrow.down.circle")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("请选择一张图片")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("支持按质量或目标大小压缩")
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
        .frame(maxWidth: .infinity, maxHeight: 250)
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding()
    }
}

// MARK: - 压缩模式
enum CompressMode: String, CaseIterable {
    case quality = "质量"
    case size = "大小"
    case dimension = "尺寸"
    case appStore = "商店"
}

// MARK: - 应用商店尺寸
struct AppStoreSize: Identifiable {
    let id = UUID()
    let name: String
    let width: CGFloat
    let height: CGFloat
    let platform: Platform
    
    enum Platform {
        case iOS
        case android
    }
    
    // iOS App Store 截图尺寸
    static let iOSSizes: [AppStoreSize] = [
        AppStoreSize(name: "6.7\" iPhone", width: 1290, height: 2796, platform: .iOS),    // iPhone 15 Pro Max
        AppStoreSize(name: "6.5\" iPhone", width: 1284, height: 2778, platform: .iOS),    // iPhone 14 Pro Max
        AppStoreSize(name: "6.5\" iPhone (旧)", width: 1242, height: 2688, platform: .iOS), // iPhone 14 Pro Max / XS Max
        AppStoreSize(name: "6.1\" iPhone", width: 1179, height: 2556, platform: .iOS),    // iPhone 15 Pro
        AppStoreSize(name: "5.5\" iPhone", width: 1242, height: 2208, platform: .iOS),    // iPhone 8 Plus
        AppStoreSize(name: "iPad Pro 12.9\"", width: 2048, height: 2732, platform: .iOS), // iPad Pro
        AppStoreSize(name: "iPad Pro 11\"", width: 1668, height: 2388, platform: .iOS),   // iPad Pro 11
    ]
    
    // Google Play 截图尺寸
    static let androidSizes: [AppStoreSize] = [
        AppStoreSize(name: "手机", width: 1080, height: 1920, platform: .android),
        AppStoreSize(name: "平板", width: 2048, height: 1536, platform: .android),
        AppStoreSize(name: "16:9 宽屏", width: 1920, height: 1080, platform: .android),
        AppStoreSize(name: "18:9 全面屏", width: 2160, height: 1080, platform: .android),
    ]
}

class ImageCompressViewModel: ObservableObject {
    @Published var originalImage: UIImage?
    @Published var compressedImage: UIImage?
    @Published var quality: Double = 0.8
    @Published var targetSizeKB: Int?
    @Published var originalSize: String = ""
    @Published var compressedSize: String = ""
    @Published var compressionRatio: String?
    @Published var showSaveSuccess = false
    
    // 新模式相关属性
    @Published var compressMode: CompressMode = .quality
    @Published var maxDimension: Double = 1024
    @Published var selectedAppStoreSize: AppStoreSize?
    
    func calculateOriginalSize() {
        guard let image = originalImage else {
            originalSize = ""
            return
        }
        
        if let data = image.jpegData(compressionQuality: 1.0) {
            originalSize = formatBytes(data.count)
        }
    }
    
    func compressImage() {
        guard let image = originalImage else { return }
        
        switch compressMode {
        case .quality:
            compressedImage = ImageProcessor.shared.compressImage(image, quality: CGFloat(quality))
            
        case .size:
            if let targetKB = targetSizeKB, targetKB > 0 {
                compressedImage = ImageProcessor.shared.compressImageToSize(image, maxSizeKB: targetKB)
            } else {
                compressedImage = ImageProcessor.shared.compressImage(image, quality: CGFloat(quality))
            }
            
        case .dimension:
            compressedImage = ImageProcessor.shared.resizeImageToMaxDimension(image, maxDimension: CGFloat(maxDimension))
            
        case .appStore:
            if let storeSize = selectedAppStoreSize {
                compressedImage = ImageProcessor.shared.resizeImageToSize(image, targetSize: CGSize(width: storeSize.width, height: storeSize.height))
            } else {
                compressedImage = image
            }
        }
        
        calculateCompressedSize()
    }
    
    func calculateCompressedSize() {
        guard let image = compressedImage else {
            compressedSize = ""
            compressionRatio = nil
            return
        }
        
        if let data = image.jpegData(compressionQuality: 1.0) {
            compressedSize = formatBytes(data.count)
            
            if let originalData = originalImage?.jpegData(compressionQuality: 1.0) {
                let ratio = Double(data.count) / Double(originalData.count)
                compressionRatio = String(format: "%.1f%%", (1 - ratio) * 100)
            }
        }
    }
    
    func saveCompressedImage() {
        guard let image = compressedImage else { return }
        UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
        showSaveSuccess = true
    }
    
    func reset() {
        compressedImage = nil
        quality = 0.8
        targetSizeKB = nil
        compressedSize = ""
        compressionRatio = nil
        compressMode = .quality
        maxDimension = 1024
        selectedAppStoreSize = nil
    }
    
    private func formatBytes(_ bytes: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }
}

#Preview {
    ImageCompressView()
}
