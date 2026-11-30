# 安装指南

[项目首页](../README.md) · [English](install.en.md)

## 选择镜像

| 布局 | 下载文件 | 根分区 |
| --- | --- | --- |
| Arch 单系统 | `flash-userdata-<profile>.zip` | `userdata`，刷写会覆盖原有用户数据 |
| Android / Arch 双系统 | `flash-linux-<profile>.zip` | `linux`，刷写会覆盖该分区上的旧 Linux |

正式发布覆盖 TTY、GNOME、Plasma Desktop（`kde`）、Plasma Mobile（`plasma-mobile`）、Niri、Denial Desktop（`denial`）和 Denial Mobile（`denial-mobile`），每种配置提供两个布局，共 14 份。下载时只取自己所需的布局和配置。 [GitHub Releases](https://github.com/Murkiness4095/arch-sheng/releases) · [桌面配置](desktop.md)

## 生成刷写计划

电脑需要 Python 3.11 或更新版本及 Android platform-tools（`fastboot`），平板需要解锁 bootloader。下载对应的 ZIP，或把该镜像的全部编号分片放在同一目录。平板关机后按住音量减并接入 USB，进入 bootloader fastboot。

在仓库根目录按布局运行其中一条命令。可把示例中的桌面配置换成自己下载的配置。分片镜像传入第一份 `.zip.part-000`。

```sh
# Arch 单系统
python3 scripts/prepare-flash ~/Downloads/flash-userdata-tty.zip
# Android / Arch 双系统
python3 scripts/prepare-flash ~/Downloads/flash-linux-niri.zip.part-000
```

工具会拼接分片，按包内 SHA-256 清单校验两个镜像并解压到新目录，再检查设备型号、当前槽位和目标分区大小，输出带设备序列号的命令预览。核对目标后，再手动按顺序执行。多台设备可用 `--serial SERIAL` 指定目标。`--offline` 可离线校验和解压。需要重新准备时，可用 `--output DIRECTORY` 指定另一目录。

### 单系统

先备份 `userdata`。计划会清除 `dtbo_a` 和 `dtbo_b`，将包内 U-Boot 写入两个 boot 槽，擦除并刷写 `userdata`，最后重启。这种布局会替换 Android 用户数据和两个槽位的启动镜像。

### 双系统

先确认 Android 能从 A 槽启动，并已有可覆盖的 `linux` 分区。计划会清除 `dtbo_b`，将包内 U-Boot 写到 `boot_b`，擦除并刷写 `linux`，选择 B 槽后重启。Android 使用 A 槽和 `userdata`。要切换系统，进入 bootloader fastboot，运行 `fastboot set_active a` 选 Android 或 `fastboot set_active b` 选 Arch，再运行 `fastboot reboot`。Android OTA 后重新核对槽位。 [分区与 OTA 参考](https://github.com/Murkiness4095/nixos-sheng/blob/main/docs/dual-boot.md)

两种布局都要先擦除目标根分区，再刷 sparse 镜像，以清理镜像跳过的旧盘块。

## 首次启动

根文件系统首次启动时会扩容。默认用户名和密码都是 `sheng`，登录后用 `passwd` 修改密码。图形镜像进入图形登录，TTY 可用 `nmtui` 联网。所有镜像预装 Fastfetch。 [滚动更新与内核回退](updates.md)

早期 Omarchy 安装迁移到 Arch Linux ARM 需要重新安装。 [Omarchy 归档](https://github.com/Murkiness4095/arch-sheng/tree/omarchy-archive)
