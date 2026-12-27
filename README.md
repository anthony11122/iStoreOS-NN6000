## iStoreOS for Link NN6000 (v1 / v2)

基于 [iStoreOS](https://github.com/istoreos) `25.12` 分支，适配 **Link NN6000 系列（IPQ6000，eMMC）** 
内核分区 12m，带满血NSS驱动。固件支持在线更新。

## 本 fork 定制（相对上游 wzdddyy/iStoreOS-NN6000）

`master` 分支以上游为基线，仅保留 10.23.5.235 实际在用的插件与主题，其余 iStore/iStoreOS 插件已全部清理：

| 项目 | 说明 |
| --- | --- |
| 旁路由模式 | 首次开机默认开启：`95-nn6000-siderouter` 关闭 LAN DHCP/DHCPv6/RA/NDP、LAN IPv6 与 NSS ECM 加速；把主路由 LAN 接到 NN6000 WAN 口，热插拔脚本按 WAN 租约自动把 LAN 设为主路由同网段 `.3`（冲突则 `.254`）、网关/DNS 指向主路由、WAN 仅用于发现不再走默认路由。不写死网段；设 `luci.main.nn6000_siderouter=disabled` 可关闭 |
| 插件精简 | 保留 .235 在用的 AdGuardHome、OpenClash、Tailscale(v2.0.4)、MaoFan、TN NetPorts，以及指定保留的 SQM、UPnP、Lucky、Package Manager、ghboost、Autoreboot（这 6 个全部由 setup-feeds.sh 从上游 GitHub 仓库拉取，不走 iStore 源）；移除 store、wzupdate、quickstart、ttyd、samba4、smartdns、hd-idle、mini-diskmanager、filetransfer、dockerman 等其余 iStore 插件 |
| 主题 | 内置并默认启用 `luci-theme-carbon 1.2.6`（`99-carbon-theme` 设默认，升级保留用户自选主题），同时保留 `luci-theme-maofan` + `luci-app-maofan` + `maofan-data` + `maofan-stun` |
| Tailscale | 直接内置 `whzhni1/luci-app-tailscale 2.0.4` + 中文包（`files/` 预置程序与启动脚本，含 `usr/bin/tailscale` 与 `/etc/rc.d/S95tailscale`）；默认 `enabled=1`、不预置任何节点密钥/账号，首次开机按 LuCI 引导登录；内核二进制由插件核心页在线下载 |
| OpenClash | 预装 `luci-app-openclash 0.48.002` 及中文；默认 `files/etc/config/openclash` 开启 `bypass_gateway_compatible=1`（旁路由兼容），`enable=0`，不含任何个人订阅/密钥，刷机后在 LuCI 填订阅启用 |
| AdGuardHome | 预装上游 `luci-app-adguardhome` 及中文；默认 `files/etc/config/AdGuardHome` 使用 `dnsmasq-upstream` 重定向、Web 端口 3001、`enabled=0`，不含任何预置管理密码，启用后在 LuCI 设置上游 DNS（如 `https://223.5.5.5/dns-query` 或 OpenClash DNS `127.0.0.1:7874`） |

仓库与固件不内嵌任何宽带账号密码、VPN 密钥或个人凭据。

## 推荐分区

需先刷入 GPT 分区镜像，再装固件：

- 适用于 4 GB eMMC 及以上：[`NN6000_UBOOT.bin`](https://raw.githubusercontent.com/wzdddyy/iStoreOS-NN6000/main/partition/NN6000_UBOOT.bin)
- 剩余空间自动分区（可选）：[`userdata-autosize`](https://raw.githubusercontent.com/wzdddyy/iStoreOS-NN6000/main/partition/userdata-autosize)

> `userdata-autosize` 是文本文件，GitHub 默认打开显示内容，要保存成文件请右键链接选「将链接另存为」，保存类型选「所有文件」。

原厂分区与本仓库分区镜像的对比、注意事项：**[分区说明（README.md）](partition/README.md)**

## 默认登录

| 项目 | 值 |
| --- | --- |
| 管理地址 | http://192.168.100.1（首次开机默认）；旁路由自动配置后变为主路由同网段 `.3`，如主路由 `192.168.100.1` → http://192.168.100.3 |
| 用户名 | root |
| 密码 | 空 |

## 内置软件

- OpenClash 内置 Mihomo Meta 内核（`linux-arm64`）及 `Country.mmdb` / `GeoSite.dat` / IP 路由集，首次开机无需联网下载即可使用。
- Lucky 首次开机修复 `/usr/bin/lucky` 与 `/etc/config/lucky.daji` 的 overlay 权限，避免启用或新增配置时提示“没有权限”。

| 软件 | 包名 | 说明 |
| --- | --- | --- |
| AdGuardHome | luci-app-adguardhome | 广告过滤 DNS 服务器（原生 :3001） |
| OpenClash | luci-app-openclash | 代理客户端（旁路由兼容） |
| Tailscale | luci-app-tailscale (v2.0.4) | VPN 异地组网，内置新版 LuCI 管理与核心在线更新 |
| MaoFan | luci-app-maofan / luci-theme-maofan | 猫点饭面板与主题 |
| Carbon | luci-theme-carbon (v1.2.6) | 默认主题，跟随浅色/深色模式 |
| TN NetPorts | luci-app-tn-netports | NN6000 网口状态概览 |
| SQM | luci-app-sqm | 智能队列管理（缓冲膨胀控制） |
| UPnP | luci-app-upnp | UPnP IGD / PCP 端口映射 |
| Lucky | luci-app-lucky | 端口转发 + 反向代理 + DDNS + Web 服务 + 网络唤醒 |
| Package Manager | luci-app-package-manager | APK 包管理界面 |
| ghboost | luci-app-ghboost | GitHub 访问优化 |
| Autoreboot | luci-app-autoreboot | 定时重启 |

## 目录结构

```
istoreos-nn6000/
├── .github/workflows/build-nn6000.yml   # CI 工作流
├── blocks/                              # 补丁
│   ├── ipq60xx.mk.block                 # 设备定义 (v1/v2)
│   ├── platform.block                   # sysupgrade 升级逻辑
│   ├── caldata.block                    # ART 校准数据提取
│   ├── net-02.block                     # 网卡初始化
│   ├── ubootenv.block                   # uboot-envtools eMMC 配置
│   ├── ipqwifi-boards.block             # ipq-wifi 板级注册
│   └── ipqwifi-eval.block               # ipq-wifi 评估板数据
├── config/
│   ├── nn6000.seed                      # 个性化配置
│   └── devices/                         # 设备定义 (v1 / v2，各含 wifi + no-wifi)
├── files/                               # 覆盖到源码树的文件
├── patches/                             # 源码树补丁
├── scripts/                             # 应用与校验脚本
```

## 免责声明

刷机有风险，自行承担后果；本仓库仅用于学习交流。

## 感谢

iStoreOS源码：[仓库链接](https://github.com/istoreos/)

NSS 组件的**包定义**取自 [qosmio/nss-packages](https://github.com/qosmio/nss-packages)
的 `NSS-12.5-K6.x` 分支（Qualcomm QSDK 12.5），驱动源码由这些 Makefile 从
Qualcomm CodeLinaro（`git.codelinaro.org/clo/qsdk/oss/lklm/*`）拉取；
`qca-nss-dp` 与 `qca-ssdk` 取自 [openwrt](https://github.com/openwrt) 的同名仓库
（各 pin 到一个内核 6.12 可用的提交），NSS 固件来自
[qosmio/qca-sdk-nss-fw](https://github.com/qosmio/qca-sdk-nss-fw)，
EIP-197 固件沿用 OpenWrt 的 `nss-eip-firmware`。

## 界面预览

![固件界面预览](Preview.png)
