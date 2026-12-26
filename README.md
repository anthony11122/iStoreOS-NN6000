## iStoreOS for Link NN6000 (v1 / v2)

基于 [iStoreOS](https://github.com/istoreos) `25.12` 分支，适配 **Link NN6000 系列（IPQ6000，eMMC）** 
内核分区 12m，带满血NSS驱动。固件支持在线更新。

## 本 fork 定制（相对上游 wzdddyy/iStoreOS-NN6000）

`master` 分支以上游为基线自动同步合并，仅保留以下个性化：

| 项目 | 说明 |
| --- | --- |
| 旁路由模式 | 首次开机默认开启：`95-nn6000-siderouter` 关闭 LAN DHCP/DHCPv6/RA/NDP、LAN IPv6 与 NSS ECM 加速；把主路由 LAN 接到 NN6000 WAN 口，热插拔脚本按 WAN 租约自动把 LAN 设为主路由同网段 `.3`（冲突则 `.254`）、网关/DNS 指向主路由、WAN 仅用于发现不再走默认路由。不写死网段；设 `luci.main.nn6000_siderouter=disabled` 可关闭 |
| 移除 Docker | 去除 `docker`、`dockerd`、`luci-app-dockerman`、`luci-lib-docker`、`kmod-veth` |
| 移除 Tailscale | 去除 `tailscale`、`luci-app-tailscale-community` 及中文翻译；WireGuard 等上游自带组件按上游保留 |
| MaoFan 默认主题 | 固定 feed 引入 `luci-theme-maofan` + `luci-app-maofan` + `maofan-data` + `maofan-stun`，移除上游 Argon 相关 seed 项与 `99-argon-theme`；`99-maofan-theme` 设默认主题，升级保留用户自选主题（上游自带的 `luci-theme-argon` 包和 `luci-theme-bootstrap` 仅作为可选主题/LuCI 依赖保留） |
| OpenClash | 预装 `luci-app-openclash 0.48.002` 及中文；默认 `files/etc/config/openclash` 开启 `bypass_gateway_compatible=1`（旁路由兼容），`enable=0`，不含任何个人订阅/密钥，刷机后在 LuCI 填订阅启用 |
| AdGuardHome | 预装上游 `luci-app-adguardhome` 及中文；默认 `files/etc/config/AdGuardHome` 使用 `dnsmasq-upstream` 重定向、Web 端口 3001、`enabled=0`，不含任何预置管理密码，启用后在 LuCI 设置上游 DNS（如 `https://223.5.5.5/dns-query` 或 OpenClash DNS `127.0.0.1:7874`） |

其余软件、NSS 驱动、Lucky、wzupdate 在线更新等全部跟随上游。仓库与固件不内嵌任何宽带账号密码、VPN 密钥或个人凭据。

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

| 软件 | 包名 | 说明 |
| --- | --- | --- |
| store | luci-app-store | store商店 |
| dockerman | luci-app-dockerman | Docker 容器管理 |
| quickstart | luci-app-quickstart | 开机向导，自动配置上网 |
| autoreboot | luci-app-autoreboot | 定时重启 |
| ttyd | luci-app-ttyd | 网页终端 |
| AdGuardHome | luci-app-adguardhome | 广告过滤 DNS 服务器 |
| lucky | luci-app-lucky | 端口转发 + 反向代理 + DDNS + Web服务 + 网络唤醒 |
| ghboost | luci-app-ghboost | GitHub 访问优化（DoH 防污染解析 + 透明重定向） |
| mini-diskmanager | luci-app-mini-diskmanager | 磁盘管理工具 |
| smartdns | luci-app-smartdns | 本地 DNS 服务器，支持分组、分流、缓存与多上游并发查询 |
| upnp | luci-app-upnp | UPnP IGD 和 PCP/NAT-PMP 服务 |
| hd-idle | luci-app-hd-idle | 硬盘休眠 |
| samba4 | luci-app-samba4 | 网络共享 |
| tailscale | luci-app-tailscale | VPN异地组网 |
| wzupdate | luci-app-wzupdate | 在线检查并更新固件，写入备份分区、重启生效，支持撤回 |

> 内核侧已经具备 dae/daed 运行所需的 eBPF/BTF 条件；
>
> 添加hook支持，以及所需安装源；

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
