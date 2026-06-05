#!/bin/bash

cd /Users/zhengyong/Documents/trae_projects/picture/ImageToolApp/ImageToolApp/Assets.xcassets/AppIcon.appiconset

# iPhone 图标
echo "生成 iPhone 图标..."
sips -Z 40 主图标.png --out iphone-20@2x.png
sips -Z 60 主图标.png --out iphone-20@3x.png
sips -Z 58 主图标.png --out iphone-29@2x.png
sips -Z 87 主图标.png --out iphone-29@3x.png
sips -Z 80 主图标.png --out iphone-40@2x.png
sips -Z 120 主图标.png --out iphone-40@3x.png
sips -Z 120 主图标.png --out iphone-60@2x.png
sips -Z 180 主图标.png --out iphone-60@3x.png

# iPad 图标
echo "生成 iPad 图标..."
sips -Z 20 主图标.png --out ipad-20@1x.png
sips -Z 40 主图标.png --out ipad-20@2x.png
sips -Z 29 主图标.png --out ipad-29@1x.png
sips -Z 58 主图标.png --out ipad-29@2x.png
sips -Z 40 主图标.png --out ipad-40@1x.png
sips -Z 80 主图标.png --out ipad-40@2x.png
sips -Z 76 主图标.png --out ipad-76@1x.png
sips -Z 152 主图标.png --out ipad-76@2x.png
sips -Z 167 主图标.png --out ipad-83@2x.png

echo "所有图标生成完成！"
