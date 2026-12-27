# iStoreOS for Link NN6000（v1 / v2）

基于 [iStoreOS](https://github.com/istoreos/istoreos) `25.12` 分支适配 Link NN6000（IPQ6000，eMMC）的旁路由固件：内核分区 12M、完整 NSS 驱动（NSS 12.5），支持系统内在线升级。

**固件下载**：见 [Releases](https://github.com/anthony11122/iStoreOS-NN6000/releases)，所有镜像均经构建后校验。

## 镜像与分区

- **镜像**：按设备硬件版本选 `v1` / `v2`；`nowifi` 版本不带 Wi-Fi。
  - `*-factory.bin`：首次刷机或从其他系统刷入。
  - `*-sysupgrade.bin`：在本固件内升级（LuCI「系统 → 备份/升级」或命令行 `sysupgrade`）。
- **分区（首次必刷）**：先写入 `partition/NN6000_UBOOT.bin`（4 GB eMMC 及以上，v1/v2 通用），再刷固件。分区表与注意事项见 [`partition/README.md`](partition/README.md)。
  - 剩余空间自动分配：把 [`partition/userdata-autosize`](partition/userdata-autosize) 放到 `/tmp`，执行 `chmod +x /tmp/userdata-autosize && sh /tmp/userdata-autosize`（文本文件，下载时选「另存为」）。
  - 注意：分区镜像里的 ART 是示例 MAC，刷入后需自行改回机器 MAC。
- **只升级 U-Boot**：已刷过分区表时，只需把 `partition/uboot-ipq60xx-link_nn6000-261119_213729_b95b887.bin` 写入 `0:APPSBL`（支持热重启）。

## 登录与旁路由模式

- 初始地址：`http://192.168.100.1`，账号 `root`，密码空。
- **默认即旁路由**：首次开机关闭 LAN 侧 DHCP / DHCPv6 / RA / NDP、LAN IPv6 和 NSS ECM 加速。
  - 接线：**主路由 LAN 口接 NN6000 WAN 口**。
  - WAN 拿到租约后自动把 LAN 设为主路由网段的 `.3`（若 `.3` 就是主路由或与 WAN IP 冲突，改用 `.254`），网关和 DNS 指向主路由，WAN 不参与默认路由。以后访问 `http://<主路由网段>.3`。
  - 关闭旁路由（改回普通主路由模式）：
    ```sh
    uci set luci.main.nn6000_siderouter='disabled' && uci commit
    reboot
    ```

## 内置插件

| 插件 | 默认状态与说明 |
| --- | --- |
| OpenClash 0.48.002 | 默认关闭；已内置 Mihomo Meta 内核和 Geo 数据、开启旁路由兼容；不含订阅，刷机后在 LuCI 填订阅启用 |
| AdGuardHome | Web `:3001`；dnsmasq 转发到 ADG `:5553`；关闭 ADG 缓存和 OpenClash `store_fakeip` 避免缓存 fake-ip；默认关闭，LuCI 内启用并设置上游 DNS |
| Tailscale v2.0.4 | 默认开启，含中文界面；不预置密钥，LuCI 内登录 |
| Lucky / SQM / UPnP / TN NetPorts | 常用网络工具，随固件内置 |
| Package Manager / ghboost / Autoreboot | APK 软件包界面、GitHub 加速、定时重启（均从上游 GitHub 构建，不走 iStore 源） |
| MaoFan | `luci-app-maofan` 面板及主题，可选 |
| 主题 | 默认 `luci-theme-carbon 1.2.6`（跟随浅色/深色），另带 `luci-theme-maofan` |

- 软件包源默认使用 NJU ImmortalWrt `25.12-SNAPSHOT` 和 ZJU OpenWrt `25.12.6` 镜像（`99-apk-mirror` 配置），kmod 不跨内核安装。
- 已移除 iStore store、ttyd、Samba4、Docker、smartdns、quickstart、wzupdate 等其余 iStore 插件。
- 固件不含任何宽带账号、VPN 密钥或订阅信息。

## 自行编译 / CI

- GitHub Actions 手动运行 `istoreos-nn6000 build`：
  - `istoreos_ref`：默认固定 `111a9805445a88833c40d38b628fa0dfd02060c8`（内核 6.12.112；`25.12` HEAD 的 6.12.122 与 qca-nss-ecm 补丁冲突）。
  - `publish_release`：`true` 时构建成功自动发布 Release 并清理旧版本。
- 本地构建思路：`sh scripts/apply-nn6000.sh <源码目录>` 应用补丁，再执行 `cat config/nn6000.seed config/devices/*.seed > .config && make defconfig` 编译。

## 预览

![固件界面预览](Preview.png)

## 致谢与免责

- 源码与组件：[iStoreOS](https://github.com/istoreos)、[qosmio/nss-packages](https://github.com/qosmio/nss-packages)（NSS-12.5-K6.x）、OpenWrt 的 `qca-nss-dp` / `qca-ssdk` 与 `nss-eip-firmware`。
- 刷机有风险，请自行备份配置与校准数据（ART）后再操作。
