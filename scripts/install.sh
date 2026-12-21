#!/bin/sh
set -eu

# 番茄CLI 跨平台一键安装脚本（macOS / Linux）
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

mkdir -p "$INSTALL_DIR"
TMP_DIR="$(mktemp -d "${INSTALL_DIR}/.fanqie-install.XXXXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

echo "-> 检测到平台: ${OS}/${ARCH}"
echo "使用统计默认开启。可运行 fanqie telemetry off 关闭，或在安装前设置 DO_NOT_TRACK=1。"
echo "-> 正在下载: ${DOWNLOAD_URL}"
if ! download_file "$DOWNLOAD_URL" "${TMP_DIR}/${BIN_NAME}"; then
  echo "下载失败：当前分发源尚未提供 ${BIN_NAME} 二进制包。" >&2
  echo "如在源码目录，可在对应平台执行: python3 scripts/build_binary.py" >&2
  exit 1
fi

if ! download_file "${DOWNLOAD_URL}.sha256" "${TMP_DIR}/checksum"; then
  echo "无法获取 SHA256 校验文件，已中止安装。" >&2
  exit 1
fi
EXPECTED="$(awk 'NR == 1 { print tolower($1) }' "${TMP_DIR}/checksum")"
case "$EXPECTED" in
  *[!0-9a-f]*|'') echo "SHA256 格式无效，已中止安装。" >&2; exit 1 ;;
esac
if [ "${#EXPECTED}" -ne 64 ]; then
  echo "SHA256 格式无效，已中止安装。" >&2
  exit 1
fi
if command -v shasum >/dev/null 2>&1; then
  HASH_LINE="$(shasum -a 256 "${TMP_DIR}/${BIN_NAME}")"
elif command -v sha256sum >/dev/null 2>&1; then
  HASH_LINE="$(sha256sum "${TMP_DIR}/${BIN_NAME}")"
else
  echo "缺少 shasum 或 sha256sum，无法验证安装包，已中止安装。" >&2
  exit 1
fi
if [ "$EXPECTED" != "${HASH_LINE%% *}" ]; then
  echo "SHA256 校验失败，已中止安装。" >&2
  exit 1
fi
echo "-> SHA256 校验通过"

TARGET="${INSTALL_DIR}/fanqie"
if [ -d "$TARGET" ]; then
  echo "目标路径是目录，已中止安装。" >&2
  exit 1
fi
chmod +x "${TMP_DIR}/${BIN_NAME}"
if [ -e "$TARGET" ] || [ -L "$TARGET" ]; then
  cp -pP "$TARGET" "${TMP_DIR}/previous"
fi
mv -f "${TMP_DIR}/${BIN_NAME}" "$TARGET"
if VERSION="$(FANQIE_INSTALL_CHECK=1 "$TARGET" --version)" &&
   printf '%s\n' "$VERSION" | grep -Eq '^fanqie [0-9]+[.][0-9]+[.][0-9]+$'; then
  echo "-> 安装完成: $TARGET ($VERSION)"
else
  if [ -e "${TMP_DIR}/previous" ] || [ -L "${TMP_DIR}/previous" ]; then
    mv -f "${TMP_DIR}/previous" "$TARGET"
  else
    rm -f "$TARGET"
  fi
  echo "启动验证失败，已撤销本次安装。" >&2
  exit 1
fi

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
echo "  fanqie search \"异兽迷城\" --pick"
echo "  fanqie skill --install claude   # 或 antigravity / codex / cursor"
