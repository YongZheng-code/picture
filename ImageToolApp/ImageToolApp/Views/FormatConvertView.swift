import SwiftUI
import PhotosUI
import UniformTypeIdentifiers

struct FormatConvertView: View {
    @StateObject private var viewModel = FormatConvertViewModel()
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
                        Text("当前格式: \(viewModel.originalFormat)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Spacer()
                    }
                }
                .padding()
            } else {
                emptyStateView
            }
            
            // 格式选择
            if viewModel.originalImage != nil {
                VStack(spacing: 16) {
                    Text("选择目标格式")
                        .font(.headline)
                    
                    // 使用列表展示更多格式
                    List {
                        ForEach(ImageFormat.allCases, id: \.self) { format in
                            Button(action: { viewModel.targetFormat = format }) {
                                HStack {
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(format.rawValue)
                                            .font(.headline)
                                        Text(format.description)
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    if viewModel.targetFormat == format {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundColor(.green)
                                    }
                                }
                            }
                            .foregroundColor(.primary)
                        }
                    }
                    .listStyle(PlainListStyle())
                    .frame(height: 280)
                    
                    HStack(spacing: 12) {
                        Button(action: { viewModel.convertImage() }) {
                            HStack {
                                Image(systemName: "arrow.2.squarepath")
                                Text("开始转换")
                            }
                            .padding()
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                        
                        Button(action: { viewModel.reset() }) {
                            HStack {
                                Image(systemName: "arrow.counterclockwise")
                                Text("重新选择")
                            }
                            .padding()
                            .background(Color.orange)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                        }
                    }
                }
            }
            
            // 转换结果
            if viewModel.isConverted {
                VStack(spacing: 10) {
                    Text("转换完成")
                        .font(.headline)
                    
                    HStack {
                        VStack(alignment: .leading) {
                            Text("格式: \(viewModel.targetFormat.rawValue)")
                            Text("大小: \(viewModel.convertedSize)")
                        }
                        .font(.caption)
                        .foregroundColor(.secondary)
                        
                        Spacer()
                    }
                    .padding(.horizontal)
                    
                    Button(action: { viewModel.saveConvertedImage() }) {
                        HStack {
                            Image(systemName: "square.and.arrow.down")
                            Text("保存到相册")
                        }
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                    
                    Button(action: { viewModel.shareConvertedImage() }) {
                        HStack {
                            Image(systemName: "square.and.arrow.up")
                            Text("分享")
                        }
                        .padding()
                        .background(Color.purple)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                    }
                }
                .padding()
            }
            
            Spacer()
        }
        .navigationTitle("格式转换")
        .sheet(isPresented: $showingImagePicker) {
            SingleImagePicker(selectedImage: $viewModel.originalImage)
        }
        .sheet(isPresented: $viewModel.showShareSheet) {
            if let data = viewModel.convertedData {
                ShareSheet(activityItems: [data])
            }
        }
        .alert("保存成功", isPresented: $viewModel.showSaveSuccess) {
            Button("确定", role: .cancel) {}
        } message: {
            Text("转换后的图片已保存到相册")
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "arrow.2.squarepath")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            Text("请选择一张图片")
                .font(.headline)
                .foregroundColor(.secondary)
            Text("支持 PNG/JPG/HEIC 格式互转")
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

class FormatConvertViewModel: ObservableObject {
    @Published var originalImage: UIImage?
    @Published var originalFormat: String = "未知"
    @Published var targetFormat: ImageFormat = .jpeg
    @Published var isConverted = false
    @Published var convertedData: Data?
    @Published var convertedSize: String = ""
    @Published var showSaveSuccess = false
    @Published var showShareSheet = false
    
    func convertImage() {
        guard let image = originalImage else { return }
        
        convertedData = ImageProcessor.shared.convertImage(image, to: targetFormat)
        
        if let data = convertedData {
            convertedSize = formatBytes(data.count)
            isConverted = true
        }
    }
    
    func saveConvertedImage() {
        guard let data = convertedData else { return }
        
        if let image = UIImage(data: data) {
            UIImageWriteToSavedPhotosAlbum(image, nil, nil, nil)
            showSaveSuccess = true
        }
    }
    
    func shareConvertedImage() {
        showShareSheet = true
    }
    
    func reset() {
        originalImage = nil
        originalFormat = "未知"
        isConverted = false
        convertedData = nil
        convertedSize = ""
    }
    
    private func formatBytes(_ bytes: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }
}

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

#Preview {
    FormatConvertView()
}
