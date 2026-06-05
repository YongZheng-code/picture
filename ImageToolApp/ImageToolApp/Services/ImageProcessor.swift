import UIKit
import CoreImage
import UniformTypeIdentifiers

enum StitchDirection {
    case vertical
    case horizontal
}

class ImageProcessor {
    static let shared = ImageProcessor()
    
    private init() {}
    
    // MARK: - 图片拼接
    func stitchImages(_ images: [UIImage], direction: StitchDirection = .vertical, spacing: CGFloat = 0) -> UIImage? {
        guard !images.isEmpty else { return nil }
        
        switch direction {
        case .vertical:
            return stitchImagesVertically(images, spacing: spacing)
        case .horizontal:
            return stitchImagesHorizontally(images, spacing: spacing)
        }
    }
    
    // MARK: - 纵向拼接
    private func stitchImagesVertically(_ images: [UIImage], spacing: CGFloat = 0) -> UIImage? {
        // 限制最大宽度为 1200px，避免图片过大
        let maxWidth: CGFloat = 1200
        let targetWidth = min(images[0].size.width, maxWidth)
        
        // 计算每张图片缩放后的高度
        var scaledImages: [(image: UIImage, height: CGFloat)] = []
        for image in images {
            // 先压缩图片以提高性能
            let compressedImage = compressImageForStitch(image, maxDimension: maxWidth)
            let finalImage = compressedImage ?? image
            
            let scale = targetWidth / finalImage.size.width
            let scaledHeight = finalImage.size.height * scale
            
            // 缩放图片
            let scaledImage = resizeImage(finalImage, targetWidth: targetWidth)
            scaledImages.append((scaledImage ?? finalImage, scaledHeight))
        }
        
        // 计算总高度
        let totalHeight = scaledImages.reduce(0) { $0 + $1.height } + spacing * CGFloat(images.count - 1)
        
        UIGraphicsBeginImageContextWithOptions(CGSize(width: targetWidth, height: totalHeight), false, 0)
        defer { UIGraphicsEndImageContext() }
        
        // 填充白色背景
        UIColor.white.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: targetWidth, height: totalHeight))
        
        var currentY: CGFloat = 0
        for (image, height) in scaledImages {
            image.draw(at: CGPoint(x: 0, y: currentY))
            currentY += height + spacing
        }
        
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    // MARK: - 横向拼接
    private func stitchImagesHorizontally(_ images: [UIImage], spacing: CGFloat = 0) -> UIImage? {
        // 限制最大高度为 1200px，避免图片过大
        let maxHeight: CGFloat = 1200
        let targetHeight = min(images[0].size.height, maxHeight)
        
        // 计算每张图片缩放后的宽度
        var scaledImages: [(image: UIImage, width: CGFloat)] = []
        for image in images {
            // 先压缩图片以提高性能
            let compressedImage = compressImageForStitch(image, maxDimension: maxHeight)
            let finalImage = compressedImage ?? image
            
            let scale = targetHeight / finalImage.size.height
            let scaledWidth = finalImage.size.width * scale
            
            // 缩放图片
            let scaledImage = resizeImageToHeight(finalImage, targetHeight: targetHeight)
            scaledImages.append((scaledImage ?? finalImage, scaledWidth))
        }
        
        // 计算总宽度
        let totalWidth = scaledImages.reduce(0) { $0 + $1.width } + spacing * CGFloat(images.count - 1)
        
        UIGraphicsBeginImageContextWithOptions(CGSize(width: totalWidth, height: targetHeight), false, 0)
        defer { UIGraphicsEndImageContext() }
        
        // 填充白色背景
        UIColor.white.setFill()
        UIRectFill(CGRect(x: 0, y: 0, width: totalWidth, height: targetHeight))
        
        var currentX: CGFloat = 0
        for (image, width) in scaledImages {
            image.draw(at: CGPoint(x: currentX, y: 0))
            currentX += width + spacing
        }
        
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    // 等比例缩放图片到指定宽度
    private func resizeImage(_ image: UIImage, targetWidth: CGFloat) -> UIImage? {
        let scale = targetWidth / image.size.width
        let targetHeight = image.size.height * scale
        
        UIGraphicsBeginImageContextWithOptions(CGSize(width: targetWidth, height: targetHeight), false, 0)
        defer { UIGraphicsEndImageContext() }
        
        image.draw(in: CGRect(x: 0, y: 0, width: targetWidth, height: targetHeight))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    // 等比例缩放图片到指定高度
    private func resizeImageToHeight(_ image: UIImage, targetHeight: CGFloat) -> UIImage? {
        let scale = targetHeight / image.size.height
        let targetWidth = image.size.width * scale
        
        UIGraphicsBeginImageContextWithOptions(CGSize(width: targetWidth, height: targetHeight), false, 0)
        defer { UIGraphicsEndImageContext() }
        
        image.draw(in: CGRect(x: 0, y: 0, width: targetWidth, height: targetHeight))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    // 压缩图片用于拼接，限制最大边长
    private func compressImageForStitch(_ image: UIImage, maxDimension: CGFloat) -> UIImage? {
        let maxSide = max(image.size.width, image.size.height)
        guard maxSide > maxDimension else { return nil }
        
        let scale = maxDimension / maxSide
        let newWidth = image.size.width * scale
        let newHeight = image.size.height * scale
        
        UIGraphicsBeginImageContextWithOptions(CGSize(width: newWidth, height: newHeight), false, 0)
        defer { UIGraphicsEndImageContext() }
        
        image.draw(in: CGRect(x: 0, y: 0, width: newWidth, height: newHeight))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    // MARK: - 九宫格切图
    func cutImageIntoGrid(_ image: UIImage, rows: Int = 3, columns: Int = 3) -> [UIImage]? {
        guard let cgImage = image.cgImage else { return nil }
        
        let width = cgImage.width / columns
        let height = cgImage.height / rows
        var images: [UIImage] = []
        
        for row in 0..<rows {
            for col in 0..<columns {
                let rect = CGRect(
                    x: col * width,
                    y: row * height,
                    width: width,
                    height: height
                )
                
                guard let croppedCgImage = cgImage.cropping(to: rect) else { continue }
                let croppedImage = UIImage(cgImage: croppedCgImage, scale: image.scale, orientation: image.imageOrientation)
                images.append(croppedImage)
            }
        }
        
        return images.isEmpty ? nil : images
    }
    
    // MARK: - 图片压缩
    func compressImage(_ image: UIImage, quality: CGFloat) -> UIImage? {
        guard let data = image.jpegData(compressionQuality: quality) else { return nil }
        return UIImage(data: data)
    }
    
    func compressImageToSize(_ image: UIImage, maxSizeKB: Int) -> UIImage? {
        var compression: CGFloat = 1.0
        let maxBytes = maxSizeKB * 1024
        
        guard var imageData = image.jpegData(compressionQuality: compression) else { return nil }
        
        while imageData.count > maxBytes && compression > 0.1 {
            compression -= 0.1
            if let data = image.jpegData(compressionQuality: compression) {
                imageData = data
            }
        }
        
        return UIImage(data: imageData)
    }
    
    // MARK: - 尺寸压缩
    func resizeImageToMaxDimension(_ image: UIImage, maxDimension: CGFloat) -> UIImage? {
        let maxSide = max(image.size.width, image.size.height)
        guard maxSide > maxDimension else { return image }
        
        let scale = maxDimension / maxSide
        let newWidth = image.size.width * scale
        let newHeight = image.size.height * scale
        
        UIGraphicsBeginImageContextWithOptions(CGSize(width: newWidth, height: newHeight), false, 0)
        defer { UIGraphicsEndImageContext() }
        
        image.draw(in: CGRect(x: 0, y: 0, width: newWidth, height: newHeight))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    func resizeImageToSize(_ image: UIImage, targetSize: CGSize) -> UIImage? {
        UIGraphicsBeginImageContextWithOptions(targetSize, false, 0)
        defer { UIGraphicsEndImageContext() }
        
        // 计算缩放比例，保持比例并填充
        let widthRatio = targetSize.width / image.size.width
        let heightRatio = targetSize.height / image.size.height
        let scale = max(widthRatio, heightRatio)
        
        let newWidth = image.size.width * scale
        let newHeight = image.size.height * scale
        
        // 居中裁剪
        let x = (targetSize.width - newWidth) / 2
        let y = (targetSize.height - newHeight) / 2
        
        image.draw(in: CGRect(x: x, y: y, width: newWidth, height: newHeight))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
    
    // MARK: - 格式转换
    func convertImage(_ image: UIImage, to format: ImageFormat) -> Data? {
        switch format {
        case .jpeg:
            return image.jpegData(compressionQuality: 0.9)
        case .png:
            return image.pngData()
        case .heic:
            return heicData(from: image)
        case .webp:
            return webpData(from: image)
        case .gif:
            return gifData(from: image)
        case .bmp:
            return bmpData(from: image)
        case .tiff:
            return tiffData(from: image)
        }
    }
    
    private func heicData(from image: UIImage) -> Data? {
        guard let cgImage = image.cgImage else { return nil }
        let mutableData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(mutableData, AVFileType.heic as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, cgImage, nil)
        CGImageDestinationFinalize(destination)
        return mutableData as Data
    }
    
    private func webpData(from image: UIImage) -> Data? {
        guard let cgImage = image.cgImage else { return nil }
        let mutableData = NSMutableData()
        // 使用 "public.webp" UTI 字符串
        guard let destination = CGImageDestinationCreateWithData(mutableData, "public.webp" as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, cgImage, nil)
        CGImageDestinationFinalize(destination)
        return mutableData as Data
    }
    
    private func gifData(from image: UIImage) -> Data? {
        guard let cgImage = image.cgImage else { return nil }
        let mutableData = NSMutableData()
        // 使用 "com.compuserve.gif" UTI 字符串
        guard let destination = CGImageDestinationCreateWithData(mutableData, "com.compuserve.gif" as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, cgImage, nil)
        CGImageDestinationFinalize(destination)
        return mutableData as Data
    }
    
    private func bmpData(from image: UIImage) -> Data? {
        guard let cgImage = image.cgImage else { return nil }
        let mutableData = NSMutableData()
        // 使用 "com.microsoft.bmp" UTI 字符串
        guard let destination = CGImageDestinationCreateWithData(mutableData, "com.microsoft.bmp" as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, cgImage, nil)
        CGImageDestinationFinalize(destination)
        return mutableData as Data
    }
    
    private func tiffData(from image: UIImage) -> Data? {
        guard let cgImage = image.cgImage else { return nil }
        let mutableData = NSMutableData()
        // 使用 "public.tiff" UTI 字符串
        guard let destination = CGImageDestinationCreateWithData(mutableData, "public.tiff" as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, cgImage, nil)
        CGImageDestinationFinalize(destination)
        return mutableData as Data
    }
    
    // MARK: - 简单滤镜
    func applyFilter(_ image: UIImage, filterType: FilterType) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        
        let filter: CIFilter?
        
        switch filterType {
        case .original:
            return image
        case .mono:
            filter = CIFilter(name: "CIPhotoEffectMono")
        case .sepia:
            filter = CIFilter(name: "CISepiaTone")
            filter?.setValue(0.8, forKey: kCIInputIntensityKey)
        case .noir:
            filter = CIFilter(name: "CIPhotoEffectNoir")
        case .vintage:
            filter = CIFilter(name: "CIPhotoEffectTransfer")
        case .chrome:
            filter = CIFilter(name: "CIPhotoEffectChrome")
        }
        
        filter?.setValue(ciImage, forKey: kCIInputImageKey)
        
        guard let outputImage = filter?.outputImage,
              let cgImage = CIContext().createCGImage(outputImage, from: outputImage.extent) else {
            return nil
        }
        
        return UIImage(cgImage: cgImage, scale: image.scale, orientation: image.imageOrientation)
    }
}

enum ImageFormat: String, CaseIterable {
    case jpeg = "JPEG"
    case png = "PNG"
    case heic = "HEIC"
    case webp = "WebP"
    case gif = "GIF"
    case bmp = "BMP"
    case tiff = "TIFF"
    
    var fileExtension: String {
        switch self {
        case .jpeg: return "jpg"
        case .png: return "png"
        case .heic: return "heic"
        case .webp: return "webp"
        case .gif: return "gif"
        case .bmp: return "bmp"
        case .tiff: return "tiff"
        }
    }
    
    var description: String {
        switch self {
        case .jpeg: return "JPEG - 通用压缩格式"
        case .png: return "PNG - 支持透明背景"
        case .heic: return "HEIC - 苹果高效格式"
        case .webp: return "WebP - 谷歌高效格式"
        case .gif: return "GIF - 动图格式"
        case .bmp: return "BMP - 无损位图"
        case .tiff: return "TIFF - 专业印刷格式"
        }
    }
}

enum FilterType: String, CaseIterable {
    case original = "原图"
    case mono = "黑白"
    case sepia = "复古"
    case noir = " noir"
    case vintage = "怀旧"
    case chrome = "铬黄"
}

import AVFoundation
