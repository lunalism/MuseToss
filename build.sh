#!/bin/zsh
set -euo pipefail

cd "$(dirname "$0")"

APP_NAME='Muse&Toss'
EXECUTABLE_NAME="MuseToss"
APP_DIR="${APP_NAME}.app"
CONTENTS_DIR="${APP_DIR}/Contents"
MACOS_DIR="${CONTENTS_DIR}/MacOS"
RESOURCES_DIR="${CONTENTS_DIR}/Resources"
BUILD_DIR=".build"
ICONSET_DIR="${BUILD_DIR}/AppIcon.iconset"

rm -rf "${APP_DIR}" "${BUILD_DIR}"
mkdir -p "${MACOS_DIR}" "${RESOURCES_DIR}" "${ICONSET_DIR}"

cp Info.plist "${CONTENTS_DIR}/Info.plist"

echo "앱 아이콘 만드는 중..."
if [[ ! -f Resources/AppIcon.png && -f Resources/AppIcon.png.base64 ]]; then
  base64 -D -i Resources/AppIcon.png.base64 -o Resources/AppIcon.png
fi
for size in 16 32 128 256 512; do
  sips -z "${size}" "${size}" Resources/AppIcon.png \
    --out "${ICONSET_DIR}/icon_${size}x${size}.png" >/dev/null
  double_size=$((size * 2))
  sips -z "${double_size}" "${double_size}" Resources/AppIcon.png \
    --out "${ICONSET_DIR}/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "${ICONSET_DIR}" -o "${RESOURCES_DIR}/AppIcon.icns"

echo "Apple Silicon용으로 빌드 중..."
swiftc -O \
  -target arm64-apple-macos13.0 \
  -framework AppKit \
  -framework WebKit \
  Sources/main.swift \
  -o "${BUILD_DIR}/${EXECUTABLE_NAME}-arm64"

echo "Intel Mac용으로 빌드 중..."
swiftc -O \
  -target x86_64-apple-macos13.0 \
  -framework AppKit \
  -framework WebKit \
  Sources/main.swift \
  -o "${BUILD_DIR}/${EXECUTABLE_NAME}-x86_64"

lipo -create \
  "${BUILD_DIR}/${EXECUTABLE_NAME}-arm64" \
  "${BUILD_DIR}/${EXECUTABLE_NAME}-x86_64" \
  -output "${MACOS_DIR}/${EXECUTABLE_NAME}"

chmod +x "${MACOS_DIR}/${EXECUTABLE_NAME}"
codesign --force --deep --sign - "${APP_DIR}"

echo ""
echo "완료: ${APP_DIR}"
echo "실행하려면: open '${APP_DIR}'"
