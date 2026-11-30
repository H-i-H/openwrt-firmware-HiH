<div align="center">

# HiH 固件构建

**多设备 OpenWrt 固件自动产线**

从源码编译到签名发布，全自动。设备开机即用——中文界面、软件源就绪、Web 终端、自动扩容、一键更新。

[![固件构建](https://github.com/H-i-H/openwrt-firmware-HiH/actions/workflows/firmware.yml/badge.svg)](https://github.com/H-i-H/openwrt-firmware-HiH/actions/workflows/firmware.yml)
[![License](https://img.shields.io/badge/license-MIT-blue)](LICENSE)

</div>

---

## 支持设备

| 设备 | 目标平台 | 核心特性 | 镜像格式 |
|:-----|:---------|:---------|:---------|
| **router-r4s** | rockchip / armv8 | NanoPi R4S · USB 网卡 · f2fs 自动扩容 | `squashfs-sysupgrade` |
| **x64** | x86 / 64 | 通用 PC 与虚拟机 · 网卡驱动全家 · NVMe | `img.gz` `ISO` `VHDX` `VDI` `VMDK` |
| **rpi3bp** | bcm27xx / bcm2710 | 树莓派 3B+ (64 位) · LAN7515 网卡 · WiFi | `squashfs-sysupgrade` |
| **rpi4** | bcm27xx / bcm2711 | 树莓派 4B · WiFi | `squashfs-sysupgrade` |

---

## 开箱即用

| 功能 | 说明 |
|:-----|:-----|
| **签名软件源** | `hih-repo` 首启写入公钥与正确地址，`apk update` 零 WARNING |
| **中文界面** | LuCI 简体 / 繁体中文全量翻译 |
| **Web 终端** | ttyd + libwebsockets 5.1 兼容补丁，浏览器直开 |
| **自动扩容** | 首启扩展根分区至磁盘 80%，支持 f2fs / ext4 / NVMe |
| **品牌标识** | 设备信息包含构建日期，版本一目了然 |
| **一键更新** | `hih-update` 构建指纹比对 + SHA256 校验，确认后刷机 |

~~~
hih-update check    # 检查更新
hih-update          # 更新固件（保留配置）
~~~

---

## 项目结构

~~~
firmware/
├── feeds.conf.default          # feed 版本钉定
├── common/                     # 全设备共享层
│   ├── packages                #   共享包清单
│   ├── prepare.sh              #   共享构建修复
│   ├── patches/                #   共享补丁（ttyd 兼容等）
│   └── files/                  #   共享文件（hih-update、扩容脚本）
├── router-r4s/                 # 设备层（每台同构）
│   ├── config.head             #   非包配置（目标 / 内核 / 分区 / 语言）
│   ├── packages                #   设备专属包
│   ├── key-configs             #   关键配置校验清单
│   ├── prepare.sh              #   设备定制（主机名等）
│   └── image-pattern           #   更新脚本的镜像匹配模式
├── x64/
├── rpi3bp/
└── rpi4/
~~~

> **设计原则**：共享层与设备层分离。加包只改一处，加设备只建目录，关键配置逐行校验防静默丢失。

---

## 核心机制

| 机制 | 说明 |
|:-----|:-----|
| **输入哈希** | 相同输入不重复编译——产物库自动复用已成功的产物 |
| **发布闸门** | 全部设备就绪才统一发布；缺一台拒发，修好后只重编缺失设备 |
| **配置校验** | 关键配置 + 全部配置行逐行验证，不静默丢失 |
| **构建指纹** | fp 作为版本身份，比日期精确，同日重编也能区分 |
| **日期标签** | 标签认时间（`2026.11.29`），文件认设备（`HiH-router-r4s-…`） |
| **自动清理** | 保留最近 3 个版本；产物库保留当前指纹 |

---

## 镜像格式（x64）

| 格式 | 用途 |
|:-----|:-----|
| `*.img.gz` | 直接写盘（U 盘 / SSD / SD 卡） |
| `*.iso` | 光盘 / 虚拟机 ISO 启动 |
| `*.vhdx` | Hyper-V / Windows 虚拟机 |
| `*.vdi` | VirtualBox |
| `*.vmdk` | VMware |

---

## 开发指南

- **加设备**：建 `firmware/<设备>/` → config.head + packages + key-configs + prepare.sh + image-pattern → 本地验证
- **加包**：全设备改 `common/packages`，单设备改 `packages`，关键包进 `key-configs`
- **构建修复**：共享放 `common/prepare.sh`，设备专属放 `<设备>/prepare.sh`，带验收守卫

---

## 构建触发

| 方式 | 说明 |
|:-----|:-----|
| **推送** | `firmware/` 下的变更自动触发 |
| **定时** | 每月 1 日 |
| **手动** | 可指定设备、指定发布标签（补发用） |

---

<div align="center">

工程实践与踩坑记录见 [NOTES.md](NOTES.md) · MIT License

</div>
