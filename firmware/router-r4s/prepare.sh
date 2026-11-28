#!/bin/bash
# router-r4s 设备定制（在 OpenWrt 树根执行）
set -e
sed -i "s/hostname='OpenWrt'/hostname='Router-R4S'/g" package/base-files/files/bin/config_generate
grep -q "hostname='Router-R4S'" package/base-files/files/bin/config_generate
