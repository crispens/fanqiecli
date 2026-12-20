#!/bin/sh
set -eu

# 番茄CLI 跨平台一键安装脚本（macOS / Linux）
# 用法：
#   sh scripts/install.sh
#   curl -fsSL https://api.fanqiecli.com/api/cli/install.sh | sh
BASE_URL="${FANQIE_BASE_URL:-https://api.fanqiecli.com/api/cli/releases}"
INSTALL_DIR="${FANQIE_INSTALL_DIR:-$HOME/.local/bin}"

detect_os() {
  case "$(uname -s)" in
    Darwin*) echo "darwin" ;;
    Linux*)  echo "linux" ;;
    *)
      echo "暂不支持的操作系统: $(uname -s)" >&2
      exit 1
      ;;
  esac
}

detect_arch() {
  case "$(uname -m)" in
    arm64|aarch64) echo "arm64" ;;
    x86_64|amd64)  echo "amd64" ;;
    *)
      echo "暂不支持的 CPU 架构: $(uname -m)" >&2
      exit 1
      ;;
  esac
}

download_file() {
  url="$1"
  out="$2"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" -o "$out"
  elif command -v wget >/dev/null 2>&1; then
    wget -qO "$out" "$url"
  else
    echo "缺少 curl 或 wget，无法下载二进制文件。" >&2
    exit 1
  fi
}

OS="$(detect_os)"
ARCH="$(detect_arch)"
BIN_NAME="fanqie-${OS}-${ARCH}"
DOWNLOAD_URL="${BASE_URL%/}/${BIN_NAME}"

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "-> 检测到平台: ${OS}/${ARCH}"
echo "使用统计默认开启。可运行 fanqie telemetry off 关闭，或在安装前设置 DO_NOT_TRACK=1。"
echo "-> 正在下载: ${DOWNLOAD_URL}"
if ! download_file "$DOWNLOAD_URL" "${TMP_DIR}/${BIN_NAME}"; then
  echo "下载失败：当前分发源尚未提供 ${BIN_NAME} 二进制包。" >&2
  echo "请前往 https://fanqiecli.com/cli 查看当前可用平台构建。" >&2
  exit 1
fi

# 若提供 SHA256 文件则校验完整性
if download_file "${DOWNLOAD_URL}.sha256" "${TMP_DIR}/${BIN_NAME}.sha256" 2>/dev/null; then
  EXPECTED="$(awk '{print $1}' "${TMP_DIR}/${BIN_NAME}.sha256")"
  if command -v shasum >/dev/null 2>&1; then
    ACTUAL="$(shasum -a 256 "${TMP_DIR}/${BIN_NAME}" | awk '{print $1}')"
  elif command -v sha256sum >/dev/null 2>&1; then
    ACTUAL="$(sha256sum "${TMP_DIR}/${BIN_NAME}" | awk '{print $1}')"
  else
    ACTUAL=""
  fi
  if [ -n "$ACTUAL" ] && [ "$EXPECTED" != "$ACTUAL" ]; then
    echo "SHA256 校验失败，已中止安装。" >&2
    exit 1
  fi
  echo "-> SHA256 校验通过"
fi

mkdir -p "$INSTALL_DIR"
mv "${TMP_DIR}/${BIN_NAME}" "${INSTALL_DIR}/fanqie"
chmod +x "${INSTALL_DIR}/fanqie"

echo "-> 安装完成: ${INSTALL_DIR}/fanqie"
FANQIE_INSTALL_CHECK=1 "${INSTALL_DIR}/fanqie" --version || true

case ":$PATH:" in
  *":$INSTALL_DIR:"*) ;;
  *)
    echo ""
    echo "提示：请将 ${INSTALL_DIR} 加入 PATH（例如写入 ~/.zshrc 或 ~/.bashrc）："
    echo "  export PATH=\"${INSTALL_DIR}:\$PATH\""
    ;;
esac

echo ""
echo "快速体验："
echo "  fanqie search \"十日终焉\" --pick"
echo "  fanqie skill --install claude   # 或 antigravity / codex / cursor"
