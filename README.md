<div align="center">

# 🛜 由 H-i-H 构建的 OpenWrt 固件

[![固件构建](https://github.com/H-i-H/openwrt-firmware-HiH/actions/workflows/firmware.yml/badge.svg)](https://github.com/H-i-H/openwrt-firmware-HiH/actions/workflows/firmware.yml)
![OpenWrt](https://img.shields.io/badge/OpenWrt-25.12.x-brightgreen)
![Device](https://img.shields.io/badge/devices-R4S%20%7C%20x64%20%7C%20Pi3B%2B%20%7C%20Pi4-blue)
![Image](https://img.shields.io/badge/image-squashfs-orange)
![License](https://img.shields.io/badge/license-MIT-blue)

从源码编译到签名发布，全自动。设备开机即用——中文界面、软件源就绪、Web 终端、自动扩容、一键更新。

</div>

---

## ✨ 开箱即用

| 功能 | 说明 |
|:---:|:---|
| 🔏 **签名软件源** | `hih-repo` 首启写入公钥与正确地址，`apk update` 零 WARNING |
| 🌏 **中文界面** | LuCI 简体 / 繁体中文全量翻译 |
| 💻 **Web 终端** | ttyd + libwebsockets 5.1 兼容补丁，浏览器直开 |
| 📈 **自动扩容** | 首启扩展根分区至磁盘 80%，支持 f2fs / ext4 / NVMe |
| 🏷️ **品牌标识** | 设备信息包含构建日期，版本一目了然 |
| ⬆️ **一键更新** | `hih-update` 构建指纹比对 + SHA256 校验，确认后刷机 |
| 📦 **软件源双通道** | 主源（全版本）+ `security/`（只留最新安全修复） |
| 🖨️ **全功能内置** | 代理 / 打印 / 加速 / 文件管理 / 应用过滤，一次配齐 |

```
hih-update check    # 检查更新
hih-update          # 更新固件（保留配置）
```

---

## 📱 支持设备

| 设备 | 目标平台 | 核心特性 | 镜像格式 |
|:---:|:---:|:---|:---:|
| 📡 **router-r4s** | `rockchip/armv8` | NanoPi R4S · USB 网卡 · f2fs 自动扩容 | `squashfs-sysupgrade` |
| 🖥️ **x64** | `x86/64` | 通用 PC 与虚拟机 · 网卡驱动全家 · NVMe | `img.gz` `ISO` `VHDX` `VDI` `VMDK` |
| 🍓 **rpi3bp** | `bcm27xx/bcm2710` | 树莓派 3B+ (64 位) · LAN7515 网卡 · WiFi | `squashfs-sysupgrade` |
| 🍓 **rpi4** | `bcm27xx/bcm2711` | 树莓派 4B · WiFi | `squashfs-sysupgrade` |

> 分区配置全设备统一：`KERNEL=64MB` / `ROOTFS=2048MB`（squashfs，跳过 ext4），
> 首启自动扩容到磁盘 80%。配置集中在 [`firmware/common/config.head`](firmware/common/config.head) 一处管理。

---

## 📦 内置软件包

固件内置包来自 [openwrt-package-HiH](https://github.com/H-i-H/openwrt-package-HiH) 软件源，
覆盖代理 / 打印 / 网络加速 / 文件管理 / 过滤等场景：

| 分类 | 包 |
|:---:|:---|
| 🧭 **代理** | luci-app-passwall · xray-core · sing-box · shadow-tls · honk + luci-app-honk |
| 🖨️ **打印** | cups-full + luci-app-cups（Web 管理 + 中文界面） |
| 🚀 **加速** | tcp-bbr + luci-app-tcp-bbr（BBR / cubic / reno 一键切换） |
| 📁 **文件** | quickfile + luci-app-quickfile · samba4 · transmission |
| 🛡️ **过滤** | appfilter + kmod-oaf + luci-app-oaf |
| 🔧 **工具** | ddns-go · vlmcsd · rustdesk-server · socat · smartdns · adguardhome |

<details>
<summary>📋 <b>完整包清单</b>（点击展开，300+ 配置项）</summary>

共享包清单见 [`firmware/common/packages`](firmware/common/packages)，设备专属包见 `firmware/<设备>/packages`。

| 分类 | 配置项数 | 亮点 |
|---|:---:|---|
| 代理全家桶 | 40+ | passwall 全后端（Xray / sing-box / SSR / SS-Rust）+ chinadns-ng 分流 |
| 系统工具 | 60+ | Docker + dockerman · aria2 · samba4 · transmission · ttyd |
| 监控统计 | 15+ | collectd 全套 + nlbwmon 流量监控 |
| 网络驱动 | 30+ | x64 网卡全家（e1000 / igb / r8168 / NVMe）· R4S USB 网卡 |
| LuCI 界面 | 25+ | 中文翻译 · 3 套主题 · 菜单全配齐 |

</details>

---

## 🏗️ 项目结构

```
openwrt-firmware-HiH/
├── .github/workflows/
│   └── firmware.yml             # 固件构建流水线（全文）
│       ├── plan                 #   扫描设备 + 计算输入指纹
│       ├── build                #   4 设备并行编译（含 Rust 工具链）
│       │   ├── 查产物库          #     指纹相同 → 跳过编译（缓存命中）
│       │   ├── 配置 feed         #     公共 + 设备定制 → .config
│       │   ├── key-configs 校验  #     关键配置行落地检查（防丢配置）
│       │   ├── 编译 + 收集产物    #     squashfs 镜像 + sha256sums
│       │   └── 缓存下载源        #     dl/ 目录跨运行复用
│       └── release              #   全设备到齐 → 一次性转正式 → 保留 5 个版本
│
├── firmware/
│   ├── feeds.conf.default       # feed 版本钉定
│   ├── common/                  # 📌 全设备共享层
│   │   ├── config.head          #   统一分区配置（KERNEL=64 / ROOTFS=2048 / 只编 squashfs）
│   │   ├── packages             #   共享包清单（300+ 配置项）
│   │   ├── prepare.sh           #   共享构建修复
│   │   ├── patches/             #   共享补丁（ttyd 兼容等）
│   │   └── files/               #   共享文件（hih-update、扩容脚本）
│   │
│   ├── router-r4s/              # 📡 设备层（每台同构）
│   │   ├── config.head          #   设备专属配置（可覆盖 common）
│   │   ├── packages             #   设备专属包（USB 网卡驱动等）
│   │   ├── key-configs          #   关键配置校验清单
│   │   ├── prepare.sh           #   设备定制（主机名等）
│   │   └── image-pattern        #   更新脚本的镜像匹配模式
│   ├── x64/                     # 🖥️ 同构（网卡全家 + NVMe）
│   ├── rpi3bp/                  # 🍓 同构（LAN7515 + WiFi）
│   └── rpi4/                    # 🍓 同构（WiFi）
│
└── dist/                        # 本地构建产物输出
```

<details>
<summary>⚙️ <b>构建流水线细节</b>（点击展开）</summary>

| 阶段 | 机制 | 效果 |
|---|---|---|
| **指纹缓存** | 每设备计算输入指纹（源码 + 配置 + 流水线），产物库有同指纹产物则跳过编译 | 改 README 之类不会触发重编 |
| **配置组装** | `common/config.head` → `设备/config.head` → `common/packages` → `设备/packages` 拼接成 `.config` | 分区配置一处管理，设备可覆盖 |
| **key-configs 校验** | `make defconfig` 后逐行检查 `.config` 是否落地，缺了就报错 | 防止 defconfig 丢配置 |
| **原子发布** | 全部设备产物到齐后才转正式版，缺一个就不发布 | 不会出现半套固件 |
| **版本保留** | 自动保留最新 5 个 Release，更旧的连 tag 一起清理 | 与 packages 仓库策略一致 |
| **下载缓存** | `dl/` 目录跨运行复用（按设备 + 源码版本分键） | 加速后续编译 |

</details>

---

## 🚀 快速开始

### 📱 安装固件

| 设备 | 下载 | 刷入 |
|:---:|---|---|
| 📡 R4S | [Releases](https://github.com/H-i-H/openwrt-firmware-HiH/releases) 选 `router-r4s` | `dd` 或 BalenaEtcher 刷 SD/eMMC |
| 🖥️ x64 | 选 `x64` 对应格式 | `img.gz` 直写盘，`ISO`/`VHDX`/`VDI`/`VMDK` 虚拟机直挂 |
| 🍓 Pi 3B+ / Pi 4 | 选 `rpi3bp` / `rpi4` | `dd` 刷 SD 卡 |

> 首启自动完成：扩容 → 写入软件源 → 品牌标识 → 就绪。浏览器进 `192.168.1.1` 即可。

### ⬆️ 更新固件

```
hih-update check    # 检查更新（指纹比对 + SHA256 校验）
hih-update          # 更新固件（保留配置）
```

<details>
<summary>🔧 <b>从源码构建</b>（点击展开）</summary>

```bash
# 1. 克隆 OpenWrt 源码（版本钉定）
git clone https://github.com/openwrt/openwrt.git && cd openwrt
git checkout fb742de8e5126809fddf16fa2b5e82b016be0edb

# 2. 接入本仓库的构建配置
cp <本仓库>/firmware/feeds.conf.default feeds.conf.default
./scripts/feeds update -a && ./scripts/feeds install -a

# 3. 设备定制 + 组装配置
bash <本仓库>/firmware/common/prepare.sh
bash <本仓库>/firmware/router-r4s/prepare.sh
cat <本仓库>/firmware/common/config.head \
    <本仓库>/firmware/router-r4s/config.head \
    <本仓库>/firmware/common/packages \
    <本仓库>/firmware/router-r4s/packages > .config
make defconfig && make -j$(nproc)
```

> 想加设备？复制 `firmware/router-r4s/` 改一份，填 `config.head` / `packages` / `key-configs` / `image-pattern`，push 即自动构建。

</details>

---

## ⚠️ 版本要求

| 项目 | 要求 |
|:---:|:---|
| 💿 **固件基线** | OpenWrt **25.12.x**（源码钉定 `fb742de8`） |
| 🧩 **内核** | kmod-oaf、vmlinux-btf 锁定 **6.12.112**；换内核需重编 |
| ⚡ **honk** | 仅 64 位（x64 / R4S / Pi4）；需 BTF 支持 |
| 📦 **软件源** | 25.12.x（apk 包管理；24.10 及以前为 ipk，不适用） |

> 💡 honk 装好后，Doona 面板默认监听 `http://<路由器IP>:9527`，首次打开按提示创建用户。

---

## 🔧 维护

| 操作 | 方法 |
|:---:|:---|
| 🔄 **日常构建** | 改 `firmware/` 下任何文件 → push → 自动构建发布 |
| 📅 **定期构建** | 每月 1 日自动构建（抓取软件源更新） |
| 📦 **包的维护** | 包的增删改在 [openwrt-package-HiH](https://github.com/H-i-H/openwrt-package-HiH) |
| ➕ **加新设备** | 复制 `firmware/router-r4s/` 改一份 → push 自动构建 |
| 🐛 **排错** | 查 `key-configs` 校验日志 / 构建指纹 / NOTES.md |

---

## ⭐ 致谢

OpenWrt · [openwrt-package-HiH](https://github.com/H-i-H/openwrt-package-HiH) · itsmaiGe · chenmozhijin · sbwml · destan19 · jackadam1981 · jeessy2 · Openwrt-Passwall · XTLS · RustDesk · daeuniverse 及所有上游项目。

## 📄 License

MIT © [H-i-H](https://github.com/H-i-H)