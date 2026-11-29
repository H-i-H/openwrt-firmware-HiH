#!/bin/bash
# rpi3bp 设备定制（在 OpenWrt 树根执行）
set -e
sed -i "s/hostname='OpenWrt'/hostname='Router-RPI3BP'/g" package/base-files/files/bin/config_generate
grep -q "hostname='Router-RPI3BP'" package/base-files/files/bin/config_generate
