#!/bin/bash
# x64 设备定制（在 OpenWrt 树根执行）
set -e
sed -i "s/hostname='OpenWrt'/hostname='Router-X64'/g" package/base-files/files/bin/config_generate
grep -q "hostname='Router-X64'" package/base-files/files/bin/config_generate
