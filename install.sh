#!/bin/bash
#
# Shotmesh — installer cho macOS.
#
#   curl -fsSL https://raw.githubusercontent.com/khiemk31/shotmesh-releases/main/install.sh | bash
#
# Sau khi web được deploy, file này cũng có ở https://shotmesh.com/install.sh
# (Next.js serve tĩnh từ public/) — URL ngắn hơn, cùng nội dung. Bản gốc là
# public/install.sh; scripts/release-mac.sh đồng bộ nó sang repo releases.
#
# Tự nhận chip (Apple Silicon / Intel), tải đúng bản .dmg mới nhất, cài vào
# /Applications và gỡ cờ quarantine.
#
# Vì sao cần gỡ quarantine: bản dev preview chưa ký Developer ID + notarize
# (cần tài khoản Apple Developer 99 USD/năm), nên Gatekeeper sẽ báo
# "Shotmesh is damaged and can't be opened" nếu còn cờ này. Khi đã ký thật thì
# bỏ bước đó đi — xem ghi chú ở gần cuối file.

set -euo pipefail

REPO="khiemk31/shotmesh-releases"
APP_NAME="Shotmesh.app"
APP_PATH="/Applications/${APP_NAME}"

red()  { printf '\033[31m%s\033[0m\n' "$1"; }
grn()  { printf '\033[32m%s\033[0m\n' "$1"; }
info() { printf '\033[2m  %s\033[0m\n' "$1"; }

die() { red "✗ $1"; exit 1; }

# --- kiểm tra môi trường ------------------------------------------------------

[[ "$(uname -s)" == "Darwin" ]] || die "Script này chỉ dùng cho macOS."

case "$(uname -m)" in
  arm64)  ARCH_LABEL="Apple Silicon"; DMG_SUFFIX="-arm64" ;;
  x86_64) ARCH_LABEL="Intel";         DMG_SUFFIX=""       ;;
  *)      die "Chip không hỗ trợ: $(uname -m)" ;;
esac

# Rosetta: bash chạy dưới Rosetta trên máy M-series sẽ báo x86_64. Bản Intel vẫn
# chạy được nên không chặn, chỉ cảnh báo để user biết mình đang cài bản chậm hơn.
if [[ -z "$DMG_SUFFIX" ]] && [[ "$(sysctl -in sysctl.proc_translated 2>/dev/null || echo 0)" == "1" ]]; then
  info "Đang chạy qua Rosetta — sẽ cài bản Intel. Chạy lại trong Terminal native để lấy bản arm64."
fi

echo ""
grn "Shotmesh installer"
info "Chip: ${ARCH_LABEL}"

# --- lấy version mới nhất ----------------------------------------------------

info "Đang tìm bản mới nhất..."
TAG="$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest" \
        | sed -n 's/.*"tag_name": *"\([^"]*\)".*/\1/p' | head -1)"
[[ -n "$TAG" ]] || die "Không đọc được version mới nhất từ GitHub. Kiểm tra kết nối mạng."

VERSION="${TAG#v}"
DMG="Shotmesh-${VERSION}${DMG_SUFFIX}.dmg"
URL="https://github.com/${REPO}/releases/download/${TAG}/${DMG}"

info "Version: ${VERSION}"

# --- tải về ------------------------------------------------------------------

TMP="$(mktemp -d)"
MOUNT=""

cleanup() {
  [[ -n "$MOUNT" ]] && hdiutil detach "$MOUNT" -quiet 2>/dev/null || true
  rm -rf "$TMP"
}
trap cleanup EXIT

info "Đang tải ${DMG} (~120MB)..."
curl -fL# -o "${TMP}/${DMG}" "$URL" || die "Tải thất bại: ${URL}"

# --- cài đặt -----------------------------------------------------------------

info "Đang mount ảnh đĩa..."
MOUNT="$(mktemp -d)"
hdiutil attach "${TMP}/${DMG}" -mountpoint "$MOUNT" -nobrowse -quiet \
  || die "Không mount được file .dmg (file tải về có thể bị lỗi)."

[[ -d "${MOUNT}/${APP_NAME}" ]] || die "Không tìm thấy ${APP_NAME} trong .dmg."

# Đang chạy thì phải tắt, không thì copy đè lên binary đang dùng sẽ lỗi.
if pgrep -qf "${APP_PATH}/Contents/MacOS/Shotmesh"; then
  info "Shotmesh đang mở — đang tắt..."
  osascript -e 'quit app "Shotmesh"' 2>/dev/null || true
  sleep 2
fi

if [[ -d "$APP_PATH" ]]; then
  info "Đang thay bản cũ..."
  rm -rf "$APP_PATH" 2>/dev/null || die "Không xoá được ${APP_PATH}. Thử: sudo rm -rf '${APP_PATH}'"
fi

info "Đang copy vào /Applications..."
cp -R "${MOUNT}/${APP_NAME}" "$APP_PATH" || die "Không copy được vào /Applications."

# BỎ DÒNG DƯỚI khi app đã signed + notarized bằng Developer ID thật.
info "Đang gỡ cờ quarantine..."
xattr -dr com.apple.quarantine "$APP_PATH" 2>/dev/null || true

# Thay bundle tại chỗ khiến LaunchServices còn giữ bản ghi cũ — `open -a Shotmesh`
# sẽ im lặng không mở gì (exit 0). Ép đăng ký lại để lệnh open và Launchpad thấy
# đúng bản mới.
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
[[ -x "$LSREGISTER" ]] && "$LSREGISTER" -f "$APP_PATH" 2>/dev/null || true

echo ""
grn "✓ Đã cài Shotmesh ${VERSION} (${ARCH_LABEL})"
info "Mở bằng: open -a Shotmesh   — hoặc tìm trong Launchpad"
echo ""
