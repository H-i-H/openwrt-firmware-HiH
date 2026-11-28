#!/bin/bash
# 全设备共享的构建修复（在 OpenWrt 树根执行）
set -e
D=$(dirname "$0")

# Go 保险：xray/sing-box 等要求 Go 1.27+
grep -q 'GO_DEFAULT_VERSION:=1.2[78]' feeds/packages/lang/golang/golang-values.mk || \
  sed -i 's/GO_DEFAULT_VERSION:=1.26/GO_DEFAULT_VERSION:=1.27/' feeds/packages/lang/golang/golang-values.mk
grep -q 'GO_DEFAULT_VERSION:=1.2[78]' feeds/packages/lang/golang/golang-values.mk || {
  echo "Go 保险未生效" >&2; exit 1; }

# ttyd 与 libwebsockets 5.1 兼容：监听 7681 后立刻退出（上游 fddd638）
mkdir -p feeds/packages/utils/ttyd/patches
cp "$D/patches/ttyd-libuv-loop.patch" feeds/packages/utils/ttyd/patches/
test -s feeds/packages/utils/ttyd/patches/ttyd-libuv-loop.patch

# luci-theme-7dollar 兼容：ucode 预编译找不到自定义模块，声明运行时解析
sed -i 's/dynlink=uloop/dynlink=uloop,dynlink=luci.7dollar/' feeds/luci/luci.mk
grep -q 'dynlink=luci.7dollar' feeds/luci/luci.mk || {
    echo "luci.mk 兼容修复未生效" >&2; exit 1; }

# 共享设备定制：LAN 网段/时区/NTP/镜像命名/品牌显示
sed -i 's/192.168.1.1/192.168.8.1/g' package/base-files/files/bin/config_generate
sed -i "s/'UTC'/'CST-8'/g" package/base-files/files/bin/config_generate
sed -i "/'CST-8'/a \\\t\tset system.@system[-1].zonename='Asia/Shanghai'" package/base-files/files/bin/config_generate
sed -i "s/0.openwrt.pool.ntp.org/ntp.aliyun.com/" package/base-files/files/bin/config_generate
sed -i "s/1.openwrt.pool.ntp.org/time.asia.apple.com/" package/base-files/files/bin/config_generate
sed -i "s/2.openwrt.pool.ntp.org/ntp.tencent.com/" package/base-files/files/bin/config_generate
sed -i "s/3.openwrt.pool.ntp.org/cn.ntp.org.cn/" package/base-files/files/bin/config_generate
sed -i 's/IMG_PREFIX:=$(VERSION_DIST_SANITIZED)/IMG_PREFIX:=$(shell date +%Y%m%d)-HiH-$(VERSION_DIST_SANITIZED)/' include/image.mk
sed -i "s|^DISTRIB_DESCRIPTION='%D %V %C'$|DISTRIB_DESCRIPTION='%D %V %C (H-i-H build $(TZ=UTC-8 date +%Y.%m.%d))'|" package/base-files/files/etc/openwrt_release
grep -q 'H-i-H build' package/base-files/files/etc/openwrt_release || {
    echo "品牌显示修复未生效" >&2; exit 1; }
