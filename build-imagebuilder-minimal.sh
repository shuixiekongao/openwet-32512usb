#!/bin/bash
set -euo pipefail

# ======================================================================
# 斐讯 K2P (32MB Flash + 512MB USB extroot) OpenWrt 25.12 最小化构建脚本
# 产物：factory.bin + sysupgrade.bin（位于 bin/targets/ramips/mt7621/）
# 使用前请下载 Image Builder 并修改 IMG_TARBALL 与 PROFILE（若需要）
# ======================================================================

IMG_TARBALL="./openwrt-25.12-ramips-mt7621-ImageBuilder.Linux-x86_64.tar.xz"
PROFILE="phicomm_k2p"    # 确认实际 profile 名称（在 imagebuilder 目录运行 make info 查看）
# 最小化包（尽量保证 factory 能 fit 到 32MB）
PACKAGES="kmod-usb-storage kmod-usb-core kmod-fs-ext4 block-mount e2fsprogs fdisk dropbear"

echo "======================================================="
echo "K2P minimal build (OpenWrt 25.12)"
echo "Profile: ${PROFILE}"
echo "Packages: ${PACKAGES}"
echo "ImageBuilder: ${IMG_TARBALL}"
echo "======================================================="

if [ ! -f "${IMG_TARBALL}" ]; then
  echo "❌ 未找到 Image Builder 压缩包：${IMG_TARBALL}"
  echo "请从 https://downloads.openwrt.org 下载对应文件（openwrt-25.12 -> ramips -> mt7621 -> ImageBuilder）"
  exit 1
fi

# 清理旧目录（可按需注释）
if [ -d "imagebuilder" ]; then
  rm -rf imagebuilder
fi
mkdir -p imagebuilder

echo "📦 解压 Image Builder..."
tar -xJf "${IMG_TARBALL}" -C imagebuilder --strip-components=1

cd imagebuilder

echo
echo "📋 可用 Profiles（请确认是否包含 ${PROFILE}）："
make info 2>&1 | sed -n '/Available Profiles:/,/^$/p' || true
echo

# 如果需要中断以更改 PROFILE，可让用户取消
echo "若上面没有显示预期的 profile，请按 Ctrl+C 取消并修改脚本中的 PROFILE 变量。3 秒后继续..."
sleep 3

mkdir -p files

echo "🔨 开始构建镜像..."
make image PROFILE="${PROFILE}" \
    PACKAGES="${PACKAGES}" \
    FILES="files" \
    EXTRA_IMAGE_NAME="k2p-usb-extroot" \
    -j$(nproc) 2>&1 | tee build.log

if [ ${PIPESTATUS[0]:-0} -ne 0 ]; then
  echo
  echo "❌ 构建失败，请检查 build.log 的错误信息。"
  exit 1
fi

echo
echo "✅ 构建完成，产物列表："
ls -lh bin/targets/ramips/mt7621/ || true

echo
echo "⚠️ 请检查 factory 镜像大小：factory 镜像必须小于 32MB 才能刷入到 32MB flash。"
echo "若 factory 大于 32MB：请减少 PACKAGES（去掉 dropbear/mtd-utils 或其它可选包），或只生成 sysupgrade。"
echo
echo "构建产物位于：bin/targets/ramips/mt7621/"
echo "常见文件名示例：openwrt-*-phicomm_k2p-*-factory.bin, openwrt-*-sysupgrade.bin"
echo
echo "完成。"