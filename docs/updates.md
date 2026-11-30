# 滚动更新与内核回退

[项目首页](../README.md) · [English](updates.en.md)

Arch Linux ARM 软件包和设备内核使用同一个 `sudo pacman -Syu` 更新。安装新版 `linux-sheng` 后，pacman 钩子部署 Image、DTB 和模块，构建 initramfs，并写入 extlinux 启动项。U-Boot 平板按键菜单提供旧内核入口。确认新内核可用后执行 `sudo sheng-boot confirm`，启动项生成失败可用 `sudo sheng-boot install` 重试。

从 U-Boot 启动旧内核后，执行 `sudo sheng-boot rollback` 将其设为默认。重装同一版内核会保留这个选择。安装不同版本会默认尝试新版本，并保留旧内核作为回退项。想重新测试当前候选时，执行 `sudo sheng-boot retry` 后重启，验证通过再执行 `sudo sheng-boot confirm`。

主分支构建使用长期密钥签名，并把 `sheng-pacman-repository` 发布到 [Arch Sheng 软件源](https://murkiness4095.github.io/arch-sheng/sheng.db)。新镜像预装公钥和软件源地址。公钥指纹为 `A65F04B9A574102C80A6419C2514325F46504FB2`。内核有变更时递增 `pkgver` 或 `pkgrel`，平板即可通过 `sudo pacman -Syu` 收到新版。

内核回退后，用户态软件包和固件仍使用已安装的版本。CI 何时发新镜像见[发布触发条件](release.md#什么时候发布-release)。
