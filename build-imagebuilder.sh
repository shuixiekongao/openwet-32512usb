#!/bin/bash
set -euo pipefail
# 用途：使用 OpenWrt 25.12 Image Builder 为 ramips/mt7621 生成 phicomm_k2p 的 factory+sysupgrade 镜像
# 使用前：请把正确的 Image Builder 压缩包下载到当前目录（文件名示例：openwrt-25.12.0-ramips-mt7621-ImageBuilder.Linux-x86_64.tar.xz）
# 若不确定 Image Builder 链接，请到 https://downloads.openwrt.org/ 查找 openwrt-25.12/ramips/mt7621/ 目录并下载 ImageBuilder 对应的 tar.xz
IMG_TARBALL="./openwrt-25.12-ramips-mt7621-ImageBuilder.Linux-x86_64.tar.xz"
PROFILE="phicomm_k2p"    # 若实际 profile 名称不同请修改
PACKAGES="kmod-usb-storage kmod-fs-ext4 block-mount e2fsprogs fdisk" # 默认尽量小。添加 luci 时请注意体积

if [ ! -f "$IMG_TARBALL" ]; then
  echo "请先下载 Image Builder 压缩包并命名为 $IMG_TARBALL"
  exit 1
fi

rm -rf imagebuilder
mkdir -p imagebuilder
tar -xJf "$IMG_TARBALL" -C imagebuilder --strip-components=1

cd imagebuilder

echo "可用的 PROFILE 列表（请确认 phicomm_k2p 是否存在）:"
make info

echo "开始构建镜像（PROFILE=${PROFILE}）..."
# 如果需要添加本地文件（例如默认配置），把文件放到 ./files/ 目录（相对 imagebuilder）
mkdir -p files

make image PROFILE="${PROFILE}" \
    PACKAGES="${PACKAGES}" \
    FILES="files" \
    -j$(nproc)

echo "构建完成，产物在 bin/targets/ramips/mt7621/ 目录下："
ls -lh bin/targets/ramips/mt7621/