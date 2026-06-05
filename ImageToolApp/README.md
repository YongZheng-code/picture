# ImageToolApp - 图片工具箱

一款纯本地运行的 iOS 图片处理应用，无需服务器，保护用户隐私。

## 功能特性

### 已实现功能

1. **长图拼接**
   - 支持多张图片垂直拼接
   - 可调整拼接间距
   - 实时预览拼接效果

2. **九宫格切图**
   - 将单张图片切割成 9 张
   - 适合朋友圈发布
   - 一键保存所有图片

3. **图片压缩**
   - 支持按质量压缩（10%-100%）
   - 支持按目标文件大小压缩
   - 显示压缩前后大小对比

4. **格式转换**
   - 支持 PNG/JPG/HEIC 格式互转
   - 显示转换后文件大小
   - 支持分享功能

5. **简单滤镜**
   - 原图、黑白、复古、怀旧、铬黄等多种滤镜
   - 实时预览效果
   - 基于 Core Image 高性能处理

## 技术栈

- **语言**: Swift 5.0
- **UI 框架**: SwiftUI
- **图片处理**: Core Image, Core Graphics
- **最低支持**: iOS 15.0

## 项目结构

```
ImageToolApp/
├── ImageToolApp/
│   ├── ImageToolApp.swift          # 应用入口
│   ├── ContentView.swift           # 主界面
│   ├── Info.plist                  # 应用配置
│   ├── Assets.xcassets/            # 资源文件
│   ├── Models/
│   │   └── FeatureItem.swift       # 数据模型
│   ├── Views/
│   │   ├── LongImageStitchView.swift   # 长图拼接
│   │   ├── GridCutView.swift           # 九宫格切图
│   │   ├── ImageCompressView.swift     # 图片压缩
│   │   ├── FormatConvertView.swift     # 格式转换
│   │   └── SimpleFilterView.swift      # 简单滤镜
│   └── Services/
│       └── ImageProcessor.swift    # 图片处理核心
└── ImageToolApp.xcodeproj/         # Xcode 项目
```

## 运行方式

### 方式一：使用 Xcode 打开

1. 双击 `ImageToolApp.xcodeproj` 文件
2. 选择目标设备（iPhone 模拟器或真机）
3. 点击运行按钮（Cmd + R）

### 方式二：使用 XcodeGen 生成项目

```bash
# 安装 XcodeGen
brew install xcodegen

# 进入项目目录
cd ImageToolApp

# 生成 Xcode 项目
xcodegen generate

# 打开项目
open ImageToolApp.xcodeproj
```

## App Store 上架准备

### 1. 配置 App 信息

在 `ImageToolApp/Info.plist` 中修改：
- Bundle Identifier
- 版本号
- 应用名称

### 2. 准备图标

在 `Assets.xcassets/AppIcon.appiconset` 中添加各尺寸图标：
- iPhone: 20pt, 29pt, 40pt, 60pt (2x, 3x)
- iPad: 20pt, 29pt, 40pt, 76pt, 83.5pt (1x, 2x)
- App Store: 1024pt (1x)

### 3. 隐私政策

虽然是纯本地应用，但仍需在 App Store Connect 中提供隐私政策链接。

### 4. 截图准备

准备以下尺寸的 App Store 截图：
- 6.7 英寸（iPhone 14 Pro Max）
- 6.5 英寸（iPhone 11 Pro Max）
- 5.5 英寸（iPhone 8 Plus）
- iPad Pro（12.9 英寸）

### 5. 构建上传

1. 在 Xcode 中选择 `Product > Archive`
2. 使用 Organizer 上传至 App Store Connect
3. 在 App Store Connect 中填写应用信息并提交审核

## 隐私说明

本应用完全在设备本地处理图片：
- ✅ 图片不上传至任何服务器
- ✅ 不需要网络连接
- ✅ 不收集用户数据
- ✅ 仅访问相册进行图片选择和保存

## 许可证

MIT License

## 开发者

由 Trae AI 辅助生成
