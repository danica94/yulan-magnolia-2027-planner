# 打包 Mac 桌面版。用法：bash mac/pack.sh 输出.app [额外编译参数] ；一般通过 python3 build.py --mac 调用
set -e
B="$1"; shift; ID="${BUNDLE_ID:-local.yulan.planner}"; NAME="${APP_NAME:-玉兰手帐}"
rm -rf "$B"; mkdir -p "$B/Contents/MacOS" "$B/Contents/Resources"
# 同时支持 Apple 芯片和 Intel 芯片的 Mac
for A in arm64 x86_64; do swiftc -O "$@" -target "$A-apple-macos14" mac/main.swift mac/test.swift -o "$B/yulan-$A"; done
lipo -create "$B/yulan-arm64" "$B/yulan-x86_64" -output "$B/Contents/MacOS/yulan"; rm "$B/yulan-arm64" "$B/yulan-x86_64"
cp build/index.html mac/desk0.png mac/desk1.png "$B/Contents/Resources/"; cp mac/AppIcon.icns "$B/Contents/Resources/AppIcon.icns"
cat > "$B/Contents/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd"><plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>$ID</string><key>CFBundleName</key><string>$NAME</string><key>CFBundleDisplayName</key><string>$NAME</string><key>CFBundleExecutable</key><string>yulan</string><key>CFBundleIconFile</key><string>AppIcon</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleShortVersionString</key><string>1.0</string><key>CFBundleVersion</key><string>1</string><key>CFBundleDevelopmentRegion</key><string>$( [ "$NAME" = 玉兰手帐 ] && echo zh_CN || echo en )</string><key>LSMinimumSystemVersion</key><string>14.0</string><key>LSUIElement</key><true/><key>NSHighResolutionCapable</key><true/></dict></plist>
P
codesign --force -s - "$B"
