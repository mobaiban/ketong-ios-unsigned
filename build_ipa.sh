#!/bin/bash
# ============================================================
# 科同村务 iOS 安装包（IPA）一键生成脚本
# 在 Mac 上运行（需已安装 Xcode 15+，并登录 Apple 开发者账号）
#
# 用法：
#   ./build_ipa.sh <TEAM_ID> [app-store|ad-hoc|development]
# 例：
#   ./build_ipa.sh ABCDE12345 app-store
#   ./build_ipa.sh ABCDE12345 ad-hoc
#
# 产物：dist/科同村务_iOS_v1.0.0.ipa
# ============================================================
set -euo pipefail

TEAM_ID="${1:-}"
METHOD="${2:-app-store}"
PROJECT="KetongVillage.xcodeproj"
TARGET="KetongVillage"
CONFIG="Release"
BUNDLE_ID="com.ketong.village"
VERSION="1.0.0"
ROOT="$(cd "$(dirname "$0")" && pwd)"
cd "$ROOT"

if [ -z "$TEAM_ID" ]; then
  echo "用法: ./build_ipa.sh <TEAM_ID> [app-store|ad-hoc|development]"
  echo "TEAM_ID 为 Apple Developer 账号的 Team ID（10 位字母数字），"
  echo "可在 developer.apple.com -> Membership 中查看。"
  exit 1
fi
case "$METHOD" in
  app-store)  EXPORT_METHOD="app-store" ;;
  ad-hoc)     EXPORT_METHOD="ad-hoc" ;;
  development) EXPORT_METHOD="development" ;;
  *) echo "未知的导出方式: $METHOD"; exit 1 ;;
esac

if ! command -v xcodebuild >/dev/null 2>&1; then
  echo "未找到 xcodebuild，请先从 App Store 安装 Xcode 并执行："
  echo "  sudo xcode-select -s /Applications/Xcode.app/Contents/Developer"
  exit 1
fi

BUILD="$ROOT/build"
DIST="$ROOT/dist"
ARCHIVE="$BUILD/KetongVillage.xcarchive"
rm -rf "$BUILD" "$DIST"
mkdir -p "$BUILD" "$DIST"
PLIST="$BUILD/ExportOptions.plist"

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>method</key><string>${EXPORT_METHOD}</string>
  <key>teamID</key><string>${TEAM_ID}</string>
  <key>bundleID</key><string>${BUNDLE_ID}</string>
  <key>signingStyle</key><string>automatic</string>
  <key>stripSwiftSymbols</key><true/>
  <key>uploadBitcode</key><false/>
  <key>uploadSymbols</key><true/>
  <key>destination</key><string>export</string>
  <key>compileBitcode</key><false/>
</dict>
</plist>
EOF

echo "==> [1/3] 归档 Release 构建 (Team: $TEAM_ID, 方式: $EXPORT_METHOD)"
xcodebuild -project "$PROJECT" \
  -target "$TARGET" \
  -configuration "$CONFIG" \
  -sdk iphoneos \
  -archivePath "$ARCHIVE" \
  DEVELOPMENT_TEAM="$TEAM_ID" \
  PRODUCT_BUNDLE_IDENTIFIER="$BUNDLE_ID" \
  CODE_SIGN_STYLE=Automatic \
  -allowProvisioningUpdates \
  clean archive

echo "==> [2/3] 导出签名 IPA"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE" \
  -exportPath "$DIST" \
  -exportOptionsPlist "$PLIST" \
  -allowProvisioningUpdates

IPA=$(find "$DIST" -name "*.ipa" -type f | head -1)
if [ -z "$IPA" ]; then echo "导出失败：未找到 IPA"; exit 1; fi
mv "$IPA" "$DIST/科同村务_iOS_v${VERSION}.ipa"
IPA="$DIST/科同村务_iOS_v${VERSION}.ipa"

echo "==> [3/3] 校验"
unzip -t "$IPA" | tail -3
unzip -p "$IPA" 'Payload/*.app/Info.plist' | plutil -p - | grep -E 'CFBundleDisplayName|CFBundleIdentifier|CFBundleShortVersionString' || true
echo ""
echo "✅ IPA 已生成：$IPA"
echo ""
echo "安装方式："
echo "  · app-store  → 用 Xcode / Transporter 上传到 App Store Connect"
echo "  · ad-hoc     → 用 Apple Configurator / 爱思助手 / Diawi 分发给登记过的设备"
echo "  · development→ 用 Xcode 直接安装到连接的测试机"
