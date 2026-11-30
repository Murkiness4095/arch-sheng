# arch-sheng

[English](README.en.md) · 简体中文

小米平板 6S Pro（`sheng`）的 Arch Linux ARM + U-Boot 移植，提供独立的单系统与 Android / Arch 双系统镜像。设备支持参考 [debian-sheng](https://github.com/ianchb/debian-sheng)，启动链复用 [nixos-sheng](https://github.com/Murkiness4095/nixos-sheng) 的 U-Boot。

[内核打包版本](packages/linux-sheng/PKGBUILD)以当前分支为准。单系统使用 `userdata`，双系统保留 Android A 槽，Arch 使用 B 槽与 `linux` 分区。官方镜像预配签名的 `[sheng]` 软件源，联网后运行 `sudo pacman -Syu` 即可滚动更新。

| 你要做什么 | 从这里开始 |
| --- | --- |
| 下载镜像、确认刷写布局 | [GitHub Releases](https://github.com/Murkiness4095/arch-sheng/releases) · [安装指南](docs/install.md) |
| 更新已装系统、回退内核 | [滚动更新与内核回退](docs/updates.md) |
| 选桌面、查看输入法和快捷键 | [桌面配置](docs/desktop.md) |
| 查看 CI 何时发布、维护自己的软件源 | [构建与发布](docs/release.md) |

周三定时任务负责构建验证和检查新内核。没有符合条件的内核更新时，本次不会发 Release。正式发布由推送到 `main` 触发，包括自动合并的内核更新 PR。
