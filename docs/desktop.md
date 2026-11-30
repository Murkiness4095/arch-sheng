# 桌面配置

[项目首页](../README.md) · [English](desktop.en.md)

手动运行时，`profile` 提供 TTY、GNOME、KDE、Niri 和 Denial。KDE 可勾选 `plasma_mobile`，Denial 的 `denial_mobile` 默认勾选，取消即构建桌面模式。两个开关只对各自的桌面有效。

- Niri 镜像默认启动 Noctalia。Super+Space 打开 Noctalia 启动器，Super+D 打开 Fuzzel，Super+S 打开控制中心，Super+Enter 打开终端，Super+Q 关闭窗口，Super+O 打开概览。方向键用于切换窗口，按住 Shift 移动窗口，Page Up / Page Down 切换工作区。完整配置随用户模板安装到 `~/.config/niri/config.kdl`。
- `kde` 安装 Plasma Desktop。`plasma-mobile` 从同一个 Arch Linux ARM 软件源安装触屏 shell 和屏幕键盘，登录时预选 Plasma Mobile。两者各自构建镜像，共用 KWin、Plasma Workspace 和设备软件包。
- `denial` 使用 Denial 自带的 Flutter 桌面和状态栏。`denial-mobile` 使用同一个 aarch64 软件包，默认启用移动 shell、状态栏和屏幕键盘。两种模式都通过上游签名软件源更新。CI 的 `include_droidloom` 可为这两种镜像预装 Droidloom 预览版。两种布局均可勾选 `include_droidloom_gapps` 预装 Droidloom、Google Play 服务和 Play 商店。两个选项默认关闭。新版上游 Droidloom 软件源的预览包通过 HTTPS 分发，暂未签名。现有系统也可以按 [Droidloom 安装文档](https://github.com/denialwm/droidloom/blob/main/docs/INSTALL.md) 安装。
- 图形镜像预装 Firefox、Fcitx5、Rime 朙月拼音和 CJK 字体，用 Ctrl+Space 切换中英文。GNOME 继续使用原生 Wayland 文本输入，GNOME Shell 内的候选窗可能需要 Kimpanel 扩展。移动版保留会话自带的屏幕键盘。
- 主分支发布的长期软件源也包含 Niri 镜像所用的 `noctalia`。

## 更新已安装的 Denial

有正式 `[sheng]` 软件源的现有 Denial 安装可以直接更新。以下命令会保留当前登录会话，新的登录界面在重启后生效。

```sh
sudo pacman -Syu greetd greetd-agreety bluez bluez-utils upower power-profiles-daemon sheng-devauth
sudo sheng-denial-login "$(id -un)" --activate
sudo systemctl enable --now bluetooth.service power-profiles-daemon.service sheng-devauth.service
```

Denial 由 greetd 启动原生锁屏，注销后可通过文字登录返回 Denial。Niri 使用 greetd 和 Noctalia Greeter。原装键盘依赖设备固件和认证服务，若仍失灵，可用 `sudo journalctl -b -u sheng-devauth -u qteesupplicant --no-pager` 查看认证日志。
