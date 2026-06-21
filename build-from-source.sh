#!/bin/bash
set -euo pipefail
# 用途：从源码编译 OpenWrt 25.12（适合需要补丁/自定义内核模块的场景）
# 使用前请确保装有 build-essential, git, subversion, libncurses-dev, zlib1g-dev, gawk, gcc, g++, patch 等依赖

# 可按需修改
GIT_TAG="openwrt-25.12"    # 若实际 tag 名称不同请修改
CORES=$(nproc)

git clone https://github.com/openwrt/openwrt.git openwrt-25.12
cd openwrt-25.12
git checkout ${GIT_TAG} || echo "警告：无法切换到 ${GIT_TAG}，请确认 tag/branch 名称"

./scripts/feeds update -a
./scripts/feeds install -a

echo "请在 menuconfig 中选择 Target System=ramips, Subtarget=mt7621, Target Profile=Phicomm K2P（或对应的 profile 名称），并确保 image types 包含 sysupgrade 与 factory。"
make menuconfig

# 完整编译（耗时较长）
make -j${CORES} || (echo "编译失败，查看顶部错误信息" && exit 1)

echo "构建完成，产物在 bin/targets/ramips/mt7621/ 目录下："
ls -lh bin/targets/ramips/mt7621/