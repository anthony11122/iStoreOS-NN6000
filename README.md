# iStoreOS for Link NN6000（v1 / v2）

基于 [iStoreOS](https://github.com/istoreos/istoreos) `25.12` 分支适配 Link NN6000（IPQ6000，eMMC）的旁路由固件：内核分区 12M、完整 NSS 驱动（NSS 12.5），支持系统内在线升级。

**固件下载**：见 [Releases](https://github.com/anthony11122/iStoreOS-NN6000/releases)，所有镜像均经构建后校验。

## 刷机流程（先刷 GPT 分区，再刷固件）

> ⚠️ 覆盖分区表会清空 eMMC 全部数据；先备份原厂分区（尤其 `0:ART` 里的 MAC 和无线校准数据）。刷机有风险，变砖自负。

**第 1 步 · 进入 U-Boot Web 刷机界面**

- 断电 → 按住 **RESET**（或原厂 Reboot/WPS 键）→ 上电，LED 闪烁 5 次后松开。
- 电脑网线接任意网口（U-Boot 不分 LAN/WAN，支持 DHCP，一般无需手动固定 IP），浏览器访问 `http://192.168.1.1`。
- 注意：不要把电脑和上级路由接在一起，避免 DHCP 干扰。

**第 2 步 · 刷入 GPT 分区镜像（首次必刷）**

- 在 U-Boot Web 的「**更新 IMG**」页上传 [`partition/NN6000_UBOOT.bin`](partition/NN6000_UBOOT.bin)（含完整 GPT 分区表 + uBootKit，v1/v2 通用，需 4 GB eMMC 及以上；写入后内核分区 32M ×2、固件分区 512M ×2、overlay `rootfs_data` 2 GiB）。
- 分区镜像里的 `0:ART` 是示例 MAC，刷完需改回机器 MAC：用 [`partition/M+U修改工具 v1.0.1.exe`](partition/M%2BU%E4%BF%AE%E6%94%B9%E5%B7%A5%E5%85%B7%20v1.0.1.exe)（Windows）修改后重刷，或在系统内用 `dd` 写回备份的 ART。
- 刷完断电重启，重新按第 1 步进入 U-Boot。

**第 3 步 · 刷入固件**

- 在「**更新固件**」页上传对应硬件版本的 `*-factory.bin`（v1 / v2，`nowifi` 版不带 Wi-Fi，不要混刷）。
- 首次开机会自动把 eMMC 剩余空间建成 `UserData`（ext4，挂载 `/mnt/UserData`，见「扩容」）；启动后访问 `http://192.168.100.1`，账号 `root`，密码空。

**以后升级**：不需要再碰分区表，直接在 LuCI「系统 → 备份/升级」上传 `*-sysupgrade.bin`，或命令行 `sysupgrade /tmp/*.bin`。

**只升级 U-Boot**（已刷过分区表，只想更新 uBootKit）：把 [`partition/uboot-ipq60xx-link_nn6000-261119_213729_b95b887.bin`](partition/uboot-ipq60xx-link_nn6000-261119_213729_b95b887.bin) 上传到设备 `/tmp`，确认分区后写入 `0:APPSBL`（详见 [`partition/README.md`](partition/README.md) 的「单独更新 U-Boot」）。

## 扩容（eMMC 剩余空间）

**首次开机自动完成**（`files/etc/uci-defaults/99-userdata-autosize`）：GPT 扩到磁盘末尾 → 剩余空间建 `UserData` → 格式化 ext4 → 挂载 `/mnt/UserData` → 写入 fstab 持久化。已存在 `UserData` 或可用空间不足 64MiB 时跳过；标记 `/etc/.userdata_ready` 防重复。所需 `parted` / `e2fsprogs` / `blkid` 已内置（`config/nn6000.seed`）。

已刷旧版固件想补做，或想自定义大小：下载 [`partition/userdata-autosize`](partition/userdata-autosize)（文本文件，需右键「另存为」），上传到设备 `/tmp`：

```sh
chmod +x /tmp/userdata-autosize && sh /tmp/userdata-autosize
```

也可用 `parted` / LuCI 磁盘工具手动建分区：GPT 共 20 个条目，前 14 个已用，第 15 个之后为空槽。

完整分区表、各分区作用和注意事项见 [`partition/README.md`](partition/README.md)。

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
