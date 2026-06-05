import SwiftUI

enum FeatureType {
    case longImage
    case gridCut
    case compress
    case formatConvert
    case filter
}

struct FeatureItem: Identifiable {
    let id = UUID()
    let title: String
    let description: String
    let icon: String
    let color: Color
    let type: FeatureType
}

class HomeViewModel: ObservableObject {
    @Published var features: [FeatureItem] = [
        FeatureItem(
            title: "长图拼接",
            description: "将多张图片垂直拼接成长图",
            icon: "rectangle.stack",
            color: .blue,
            type: .longImage
        ),
        FeatureItem(
            title: "九宫格切图",
            description: "将图片切割成9张朋友圈样式",
            icon: "square.grid.2x2",
            color: .green,
            type: .gridCut
        ),
        FeatureItem(
            title: "图片压缩",
            description: "压缩图片大小，节省空间",
            icon: "arrow.down.circle",
            color: .orange,
            type: .compress
        ),
        FeatureItem(
            title: "格式转换",
            description: "PNG/JPG/HEIF 格式互转",
            icon: "arrow.2.squarepath",
            color: .purple,
            type: .formatConvert
        ),
        FeatureItem(
            title: "简单滤镜",
            description: "黑白、复古等经典滤镜",
            icon: "camera.filters",
            color: .pink,
            type: .filter
        )
    ]
}
